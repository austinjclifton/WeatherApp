// Cloudflare Worker — weather proxy for the iOS app.
//
// Behavior:
//  1. Validate query parameters (latitude, longitude, timesteps, units, fields).
//  2. Per-IP rate limit (KV) to prevent one client from spamming.
//  3. KV weather response cache lookup. On hit, return the cached body with
//     X-Weather-Cache: HIT, X-Provider-Call: 0.
//  4. On miss, check global Tomorrow.io provider limits (500/day, 25/hour).
//     429 if exceeded. A per-second burst limit is intentionally not implemented:
//     Cloudflare KV requires expirationTtl >= 60s, so sub-minute counters would
//     need a Durable Object. The 25/hour cap still limits the worst case.
//  5. Forward to Tomorrow.io. Increment global provider counters exactly once
//     per upstream call.
//  6. On a 200 response, store the body in KV with expirationTtl: 300 (5 min).
//     Return with X-Weather-Cache: MISS, X-Provider-Call: 1.
//
// Any unhandled exception is caught at the top level and returned as a JSON 500
// with code "worker_exception". The full stack is logged server-side; the client
// gets a sanitized message. No secrets are ever echoed back.
//
// Cache-Control on the response is "private" so Cloudflare's edge cache does not
// stash a stale copy in front of the Worker. The KV cache (env.WEATHER_COUNTERS)
// is unaffected by HTTP cache headers — it stores the raw response body for
// 5 minutes keyed by a deterministic, version-prefixed key.
//
// Secrets are read from `env.TOMORROW_IO_API_KEY` only (set via `wrangler secret put`).
// The TOMORROW_IO_API_KEY never appears in the URL, the response, or the logs.
// No OpenAI / AI key is touched here. Phase 1 is the weather proxy only.
//
// Storage bindings required:
//   - `env.WEATHER_COUNTERS` — a Workers KV namespace used for both rate-limit
//     counters and the weather response cache. Key prefixes are disjoint:
//       `weather:v1:...`           → cached response body
//       `provider:day:YYYY-MM-DD`  → provider daily counter
//       `provider:hour:YYYY-MM-DD-HH` → provider hourly counter
//       `ip:<ip>:minute:...`       → per-IP minute counter
//       `ip:<ip>:hour:...`         → per-IP hour counter

const TOMORROW_IO_BASE = "https://api.tomorrow.io/v4/timelines";
const CACHE_TTL_SECONDS = 300; // 5 minutes for hourly/daily forecast data

// Allowed enums (mirrors the iOS app's allowed fields).
const ALLOWED_TIMESTEPS = new Set(["1m", "5m", "15m", "30m", "1h", "1d"]);
const ALLOWED_UNITS = new Set(["metric", "imperial"]);
const ALLOWED_FIELDS = new Set([
  "temperature", "temperatureApparent", "temperatureMax", "temperatureMin",
  "dewPoint", "humidity", "windSpeed", "windDirection", "windGust",
  "pressureSeaLevel", "pressureSurfaceLevel",
  "precipitationIntensity", "precipitationProbability", "precipitationType",
  "precipitationAccumulation", "rainIntensity", "freezingRainIntensity",
  "sleetIntensity", "snowIntensity", "snowAccumulation", "snowAccumulationLwe",
  "iceAccumulation", "iceAccumulationLwe", "sleetAccumulation", "sleetAccumulationLwe",
  "cloudBase", "cloudCeiling", "cloudCover", "visibility",
  "uvIndex", "uvHealthConcern", "thunderstormProbability", "moonPhase",
  "weatherCodeFullDay", "sunriseTime", "sunsetTime",
  "evapotranspiration", "ezHeatStressIndex",
]);

const PROVIDER_LIMITS = { day: 500, hour: 25 };
const IP_LIMITS = { minute: 20, hour: 100 };

const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type",
  "Access-Control-Max-Age": "86400",
};

// --- HTTP helpers --------------------------------------------------------

function jsonResponse(body, init = {}) {
  // All client-facing responses get the same safe defaults:
  //   - Cache-Control: private — prevents Cloudflare's edge cache from
  //     stashing a stale response in front of the Worker. The browser
  //     can still cache per its own rules.
  //   - CORS headers — so the iOS app (and any browser-based debug tools)
  //     can read the response.
  //   - Content-Type: application/json.
  // Per-call headers (status, X-Provider-Call, X-Weather-Cache) are layered
  // on top by the caller.
  const headers = {
    "Content-Type": "application/json; charset=utf-8",
    "Cache-Control": `private, max-age=${CACHE_TTL_SECONDS}`,
    ...CORS_HEADERS,
    ...(init.headers || {}),
  };
  return new Response(JSON.stringify(body), { ...init, headers });
}

function errorResponse(status, code, message, extraHeaders = {}) {
  // Error responses get the same safe defaults plus X-Weather-Cache: BYPASS
  // (the request did not consult the weather cache) and X-Provider-Call: 0
  // (no Tomorrow.io call was made for the error path; callers can override
  // to "1" if the error happened after a provider call, e.g. upstream_error).
  return jsonResponse(
    { error: { code, message } },
    {
      status,
      headers: {
        "X-Weather-Cache": "BYPASS",
        "X-Provider-Call": "0",
        ...extraHeaders,
      },
    },
  );
}

function isFiniteNumber(n) {
  return typeof n === "number" && Number.isFinite(n);
}

function validateLatitude(raw) {
  const n = Number(raw);
  return isFiniteNumber(n) && n >= -90 && n <= 90 ? n : null;
}

function validateLongitude(raw) {
  const n = Number(raw);
  return isFiniteNumber(n) && n >= -180 && n <= 180 ? n : null;
}

function validateFields(raw) {
  if (!raw) return [];
  const requested = String(raw).split(",").map((f) => f.trim()).filter(Boolean);
  return requested.filter((f) => ALLOWED_FIELDS.has(f));
}

function roundCoord(n) {
  return Number(n.toFixed(2));
}

function clientIp(request) {
  return request.headers.get("CF-Connecting-IP") || "unknown";
}

function utcDay(d = new Date()) {
  return `${d.getUTCFullYear()}-${String(d.getUTCMonth() + 1).padStart(2, "0")}-${String(d.getUTCDate()).padStart(2, "0")}`;
}

function utcHour(d = new Date()) {
  return `${utcDay(d)}-${String(d.getUTCHours()).padStart(2, "0")}`;
}

function utcMinute(d = new Date()) {
  return `${utcHour(d)}-${String(d.getUTCMinutes()).padStart(2, "0")}`;
}

// --- KV counter helpers -------------------------------------------------

async function readCounter(kv, key) {
  const raw = await kv.get(key);
  return raw ? Number(raw) : 0;
}

async function checkAndIncrementProviderLimits(kv) {
  const now = new Date();
  const day = utcDay(now);
  const hour = utcHour(now);

  const dayCount = await readCounter(kv, `provider:day:${day}`);
  if (dayCount >= PROVIDER_LIMITS.day) {
    return { ok: false, scope: "provider-day", limit: PROVIDER_LIMITS.day, current: dayCount };
  }
  const hourCount = await readCounter(kv, `provider:hour:${hour}`);
  if (hourCount >= PROVIDER_LIMITS.hour) {
    return { ok: false, scope: "provider-hour", limit: PROVIDER_LIMITS.hour, current: hourCount };
  }

  // All remaining expirationTtl values are >= 60 (Cloudflare KV minimum).
  await kv.put(`provider:day:${day}`, String(dayCount + 1), { expirationTtl: 90000 });   // 25h
  await kv.put(`provider:hour:${hour}`, String(hourCount + 1), { expirationTtl: 3700 });  // ~1h

  return { ok: true };
}

async function checkAndIncrementIpLimits(kv, ip) {
  const now = new Date();
  const minute = utcMinute(now);
  const hour = utcHour(now);

  const minCount = await readCounter(kv, `ip:${ip}:minute:${minute}`);
  if (minCount >= IP_LIMITS.minute) {
    return { ok: false, scope: "ip-minute", limit: IP_LIMITS.minute, current: minCount };
  }
  const hourCount = await readCounter(kv, `ip:${ip}:hour:${hour}`);
  if (hourCount >= IP_LIMITS.hour) {
    return { ok: false, scope: "ip-hour", limit: IP_LIMITS.hour, current: hourCount };
  }

  await kv.put(`ip:${ip}:minute:${minute}`, String(minCount + 1), { expirationTtl: 120 });
  await kv.put(`ip:${ip}:hour:${hour}`, String(hourCount + 1), { expirationTtl: 3700 });

  return { ok: true };
}

// --- Main handler -------------------------------------------------------

async function handleRequest(request, env, ctx) {
  const url = new URL(request.url);

  // CORS preflight.
  if (request.method === "OPTIONS") {
    return new Response(null, { status: 204, headers: CORS_HEADERS });
  }
  if (request.method !== "GET") {
    return errorResponse(405, "method_not_allowed", "Use GET.");
  }
  if (url.pathname !== "/weather") {
    return errorResponse(404, "not_found", "Unknown endpoint. Use /weather.");
  }

  // --- Validate -------------------------------------------------------
  const lat = validateLatitude(url.searchParams.get("latitude"));
  const lon = validateLongitude(url.searchParams.get("longitude"));
  if (lat === null || lon === null) {
    return errorResponse(400, "invalid_location", "latitude and longitude are required and must be within valid ranges.");
  }
  const timestep = url.searchParams.get("timesteps") || "1h";
  if (!ALLOWED_TIMESTEPS.has(timestep)) {
    return errorResponse(400, "invalid_timesteps", `timesteps must be one of: ${[...ALLOWED_TIMESTEPS].join(", ")}`);
  }
  const units = url.searchParams.get("units") || "imperial";
  if (!ALLOWED_UNITS.has(units)) {
    return errorResponse(400, "invalid_units", `units must be one of: ${[...ALLOWED_UNITS].join(", ")}`);
  }
  const fields = validateFields(url.searchParams.get("fields"));
  if (fields.length === 0) {
    return errorResponse(400, "invalid_fields", "fields must include at least one allowed Tomorrow.io field.");
  }

  // --- Per-IP rate limit (before cache) -------------------------------
  const ip = clientIp(request);
  const ipCheck = await checkAndIncrementIpLimits(env.WEATHER_COUNTERS, ip);
  if (!ipCheck.ok) {
    return errorResponse(
      429,
      "rate_limited",
      `Per-IP rate limit exceeded (${ipCheck.scope}: ${ipCheck.current}/${ipCheck.limit}).`,
      { "Retry-After": "60" },
    );
  }

  // --- Build cache key -----------------------------------------------
  // Round coords to 2 decimals so GPS jitter doesn't bust the cache.
  // Sort fields so the order the client sends them in doesn't matter.
  // The "v1" prefix is a schema version — bump it if the cache value
  // format ever changes in a way that old entries would be invalid.
  const normLat = roundCoord(lat);
  const normLon = roundCoord(lon);
  if (!isFiniteNumber(normLat) || !isFiniteNumber(normLon)) {
    return errorResponse(500, "internal_error", "Coordinate normalization failed.");
  }
  const sortedFields = [...fields].sort().join(",");

  // KV cache key. Reuses the same `WEATHER_COUNTERS` KV namespace that
  // holds the rate-limit counters. No collision because the prefixes
  // (`weather:v1:` vs `provider:day:` / `ip:`) are disjoint.
  const kvCacheKey = `weather:v1:${normLat}:${normLon}:${timestep}:${units}:${sortedFields}`;
  console.log("WeatherProxy kvCacheKey:", kvCacheKey);

  // --- KV weather cache lookup ---------------------------------------
  // KV .get returns the raw stored string (or null if absent).
  // Using KV (not the Worker's programmatic Response cache) so we get
  // explicit control over the key, the value format, and the TTL — and
  // so we can log hits/misses with confidence.
  const cachedBody = await env.WEATHER_COUNTERS.get(kvCacheKey);
  console.log("WeatherProxy kvCacheLookup:", cachedBody ? "HIT" : "MISS");

  if (cachedBody) {
    return new Response(cachedBody, {
      status: 200,
      headers: {
        "Content-Type": "application/json; charset=utf-8",
        "Cache-Control": `private, max-age=${CACHE_TTL_SECONDS}`,
        "X-Weather-Cache": "HIT",
        "X-Provider-Call": "0",
        ...CORS_HEADERS,
      },
    });
  }

  // --- Cache miss. Check global Tomorrow.io provider limits. ---------
  const providerCheck = await checkAndIncrementProviderLimits(env.WEATHER_COUNTERS);
  if (!providerCheck.ok) {
    return errorResponse(
      429,
      "rate_limited",
      `Provider rate limit exceeded (${providerCheck.scope}: ${providerCheck.current}/${providerCheck.limit}).`,
      { "Retry-After": "60" },
    );
  }

  // --- Read API key --------------------------------------------------
  const apiKey = env.TOMORROW_IO_API_KEY;
  if (!apiKey) {
    return errorResponse(500, "misconfigured", "Server is missing API configuration.");
  }

  // --- Build upstream URL (with the API key) -------------------------
  const upstream = new URL(TOMORROW_IO_BASE);
  upstream.searchParams.set("apikey", apiKey);
  upstream.searchParams.set("location", `${normLat},${normLon}`);
  upstream.searchParams.set("fields", sortedFields);
  upstream.searchParams.set("timesteps", timestep);
  upstream.searchParams.set("units", units);

  // --- Call Tomorrow.io ----------------------------------------------
  let upstreamResponse;
  try {
    upstreamResponse = await fetch(upstream.toString(), {
      method: "GET",
      headers: { Accept: "application/json" },
    });
  } catch {
    return errorResponse(502, "upstream_unreachable", "Could not reach the weather provider.");
  }

  if (!upstreamResponse.ok) {
    return errorResponse(
      upstreamResponse.status >= 500 ? 502 : 400,
      "upstream_error",
      `Weather provider returned status ${upstreamResponse.status}.`,
      { "X-Provider-Call": "1" },
    );
  }

  // --- Cache the 200 response body in KV and return ------------------
  const body = await upstreamResponse.text();

  // Await the put. KV .put returns a promise; we want to know if it
  // succeeded before returning. If the put fails for any reason, the
  // response is still returned to the client (cache failure is not
  // fatal) — we just log the failure.
  try {
    await env.WEATHER_COUNTERS.put(kvCacheKey, body, { expirationTtl: CACHE_TTL_SECONDS });
    console.log("WeatherProxy kvCachePut: SUCCESS key=", kvCacheKey);
  } catch (err) {
    console.log(
      "WeatherProxy kvCachePut: FAILED key=",
      kvCacheKey,
      "err=",
      err && err.message ? err.message : err,
    );
  }

  return new Response(body, {
    status: 200,
    headers: {
      "Content-Type": "application/json; charset=utf-8",
      "Cache-Control": `private, max-age=${CACHE_TTL_SECONDS}`,
      "X-Weather-Cache": "MISS",
      "X-Provider-Call": "1",
      ...CORS_HEADERS,
    },
  });
}

// Top-level wrapper: catch any unhandled exception and return a sanitized JSON 500
// so the client never gets a 1101 with no information.
export default {
  async fetch(request, env, ctx) {
    try {
      return await handleRequest(request, env, ctx);
    } catch (err) {
      // Log the full error server-side (visible in `wrangler tail`).
      console.error(
        "Worker exception:",
        err && err.stack ? err.stack : String(err),
      );
      // Return a sanitized error to the client. Never include the TOMORROW_IO_API_KEY
      // (it's not in scope here, but be explicit in case future code adds it).
      const safeMessage =
        err && err.message && !/apikey|api[_-]?key|secret|token/i.test(err.message)
          ? err.message
          : "Unhandled worker exception. See server logs.";
      return jsonResponse(
        { error: { code: "worker_exception", message: safeMessage } },
        { status: 500, headers: { "X-Provider-Call": "0" } },
      );
    }
  },
};
