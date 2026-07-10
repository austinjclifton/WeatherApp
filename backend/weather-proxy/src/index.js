// Cloudflare Worker — weather proxy for the iOS app.
//
// The iOS app calls:
//   GET $(BACKEND_BASE_URL)/weather?latitude=…&longitude=…&fields=…&timesteps=…&units=…
//
// The worker:
//   1. Validates query parameters (latitude, longitude, timesteps, units, fields).
//   2. Reads TOMORROW_IO_API_KEY from the worker's environment / secret store.
//   3. Forwards the request to https://api.tomorrow.io/v4/timelines server-side.
//   4. Returns the upstream JSON body unchanged (the iOS decoder already understands
//      Tomorrow.io's response shape — we are not changing the wire format in Phase 1).
//
// The TOMORROW_IO_API_KEY never appears in the URL, the response, or the logs.
// It is read from `env.TOMORROW_IO_API_KEY` only, set via `wrangler secret put`.
//
// No OpenAI / AI key is touched here. Phase 1 is the weather proxy only.

const TOMORROW_IO_BASE = "https://api.tomorrow.io/v4/timelines";

const ALLOWED_TIMESTEPS = new Set(["1m", "5m", "15m", "30m", "1h", "1d"]);
const ALLOWED_UNITS = new Set(["metric", "imperial"]);

// The full Tomorrow.io field catalogue the iOS app currently requests.
// Kept narrow on purpose: the iOS app never sends a field outside this list,
// and the worker drops anything else.
const ALLOWED_FIELDS = new Set([
  "temperature",
  "temperatureApparent",
  "temperatureMax",
  "temperatureMin",
  "dewPoint",
  "humidity",
  "windSpeed",
  "windDirection",
  "windGust",
  "pressureSeaLevel",
  "pressureSurfaceLevel",
  "precipitationIntensity",
  "precipitationProbability",
  "precipitationType",
  "precipitationAccumulation",
  "rainIntensity",
  "freezingRainIntensity",
  "sleetIntensity",
  "snowIntensity",
  "snowAccumulation",
  "snowAccumulationLwe",
  "iceAccumulation",
  "iceAccumulationLwe",
  "sleetAccumulation",
  "sleetAccumulationLwe",
  "cloudBase",
  "cloudCeiling",
  "cloudCover",
  "visibility",
  "uvIndex",
  "uvHealthConcern",
  "thunderstormProbability",
  "moonPhase",
  "weatherCodeFullDay",
  "sunriseTime",
  "sunsetTime",
  "evapotranspiration",
  "ezHeatStressIndex",
]);

const CACHE_TTL_SECONDS = 300; // 5 minutes — Tomorrow.io data is hourly-granular; 5 min is safe.
const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type",
  "Access-Control-Max-Age": "86400",
};

function jsonResponse(body, init = {}) {
  const headers = {
    "Content-Type": "application/json; charset=utf-8",
    ...CORS_HEADERS,
    ...(init.headers || {}),
  };
  return new Response(JSON.stringify(body), { ...init, headers });
}

function errorResponse(status, code, message) {
  // Never echo the upstream key, request URL, or any internal state.
  return jsonResponse({ error: { code, message } }, { status });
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
  const requested = String(raw)
    .split(",")
    .map((f) => f.trim())
    .filter(Boolean);
  return requested.filter((f) => ALLOWED_FIELDS.has(f));
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    // CORS preflight. The iOS app uses simple GETs, but the worker is also
    // callable from a browser during local development.
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }

    if (request.method !== "GET") {
      return errorResponse(405, "method_not_allowed", "Use GET.");
    }

    if (url.pathname !== "/weather") {
      return errorResponse(404, "not_found", "Unknown endpoint. Use /weather.");
    }

    const lat = validateLatitude(url.searchParams.get("latitude"));
    const lon = validateLongitude(url.searchParams.get("longitude"));
    if (lat === null || lon === null) {
      return errorResponse(
        400,
        "invalid_location",
        "latitude and longitude are required and must be within valid ranges.",
      );
    }

    const timestep = url.searchParams.get("timesteps") || "1h";
    if (!ALLOWED_TIMESTEPS.has(timestep)) {
      return errorResponse(
        400,
        "invalid_timesteps",
        `timesteps must be one of: ${[...ALLOWED_TIMESTEPS].join(", ")}`,
      );
    }

    const units = url.searchParams.get("units") || "imperial";
    if (!ALLOWED_UNITS.has(units)) {
      return errorResponse(
        400,
        "invalid_units",
        `units must be one of: ${[...ALLOWED_UNITS].join(", ")}`,
      );
    }

    const fields = validateFields(url.searchParams.get("fields"));
    if (fields.length === 0) {
      return errorResponse(
        400,
        "invalid_fields",
        "fields must include at least one allowed Tomorrow.io field.",
      );
    }

    // The key is read from the worker's environment / secret store.
    // It is NEVER read from the incoming request, NEVER logged, and NEVER returned.
    const apiKey = env.TOMORROW_IO_API_KEY;
    if (!apiKey) {
      // Server-side misconfiguration. Generic message; do not leak details.
      return errorResponse(500, "misconfigured", "Server is missing API configuration.");
    }

    // Build the upstream URL. The key is appended here only, server-side.
    const upstream = new URL(TOMORROW_IO_BASE);
    upstream.searchParams.set("apikey", apiKey);
    upstream.searchParams.set("location", `${lat},${lon}`);
    upstream.searchParams.set("fields", fields.join(","));
    upstream.searchParams.set("timesteps", timestep);
    upstream.searchParams.set("units", units);

    let upstreamResponse;
    try {
      upstreamResponse = await fetch(upstream.toString(), {
        method: "GET",
        headers: { Accept: "application/json" },
        // Cloudflare's edge cache. Safe because the URL is keyed by lat/lon + query.
        cf: { cacheTtl: CACHE_TTL_SECONDS, cacheEverything: true },
      });
    } catch (err) {
      return errorResponse(502, "upstream_unreachable", "Could not reach the weather provider.");
    }

    if (!upstreamResponse.ok) {
      // Surface a useful status without leaking the upstream body verbatim.
      const mappedStatus = upstreamResponse.status >= 500 ? 502 : 400;
      return errorResponse(
        mappedStatus,
        "upstream_error",
        `Weather provider returned status ${upstreamResponse.status}.`,
      );
    }

    const body = await upstreamResponse.text();
    return new Response(body, {
      status: 200,
      headers: {
        "Content-Type": "application/json; charset=utf-8",
        "Cache-Control": `public, max-age=${CACHE_TTL_SECONDS}`,
        ...CORS_HEADERS,
      },
    });
  },
};
