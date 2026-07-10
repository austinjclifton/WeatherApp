# weather-proxy — Phase 1

Cloudflare Worker that proxies iOS weather requests to Tomorrow.io, with the API key held server-side only.

The iOS app calls:

```
GET $(BACKEND_BASE_URL)/weather?latitude=…&longitude=…&fields=…&timesteps=…&units=…
```

The Worker:

1. Validates query parameters (latitude, longitude, timesteps, units, fields).
2. Applies a **per-IP rate limit** (KV): 20 requests / minute, 100 / hour, per client IP.
3. Looks up the request in the **KV weather cache** (key: `weather:v1:<lat>:<lon>:<timesteps>:<units>:<sortedFields>`). On hit, returns the cached body with `X-Weather-Cache: HIT` and `X-Provider-Call: 0`.
4. On miss, checks **global Tomorrow.io provider rate limits** (KV): 500 / UTC day, 25 / UTC hour. Returns `429` with `Retry-After` if any would be exceeded.
5. Forwards to `https://api.tomorrow.io/v4/timelines` with the API key as a server-side query parameter.
6. On a 200 response, stores the body in KV with `expirationTtl: 300` (5 min). Returns it with `X-Weather-Cache: MISS` and `X-Provider-Call: 1`.

Cache hits **never** consume Tomorrow.io quota. Provider counters are only incremented on cache miss + actual upstream call.

All client-facing responses share the same safe default headers:

- `Cache-Control: private, max-age=300` (prevents Cloudflare's edge from caching; browser can still cache)
- `Content-Type: application/json; charset=utf-8`
- CORS headers (`Access-Control-Allow-Origin: *` etc.)

Successful responses additionally carry `X-Weather-Cache: HIT` or `MISS` and `X-Provider-Call: 0` or `1`. Error responses carry `X-Weather-Cache: BYPASS` and `X-Provider-Call: 0` (or `1` for upstream errors that happened after a provider call).

## Bindings required

- **`WEATHER_COUNTERS`** — a Workers KV namespace. Used for **both** rate-limit counters and the weather response cache. Key prefixes are disjoint (see below).

Create the KV namespace once, before the first deploy:

```sh
cd backend/weather-proxy
wrangler kv:namespace create WEATHER_COUNTERS
wrangler kv:namespace create WEATHER_COUNTERS --preview
```

Each command prints an `id` and a `preview_id`. Paste them into the matching fields in `wrangler.toml`:

```toml
[[kv_namespaces]]
binding = "WEATHER_COUNTERS"
id = "..."             # from the first command (production)
preview_id = "..."     # from the second command (wrangler dev)
```

## Local development

```sh
cd backend/weather-proxy
npm install -g wrangler          # if you don't already have it
wrangler dev                      # starts a local server on http://127.0.0.1:8787
```

`wrangler dev` reads `TOMORROW_IO_API_KEY` from `.dev.vars` in this folder (gitignored).

Create `.dev.vars`:

```
TOMORROW_IO_API_KEY=your_real_tomorrow_io_key
```

Quick smoke test from another terminal:

```sh
# First request: MISS, X-Provider-Call: 1
curl -i "http://127.0.0.1:8787/weather?latitude=40.7128&longitude=-74.0060&fields=temperature&timesteps=1h&units=imperial"

# Second request (within 5 min): HIT, X-Provider-Call: 0
curl -i "http://127.0.0.1:8787/weather?latitude=40.71&longitude=-74.01&fields=temperature&timesteps=1h&units=imperial"
```

## Production deploy

```sh
cd backend/weather-proxy
wrangler login
wrangler secret put TOMORROW_IO_API_KEY    # paste your real key when prompted
wrangler deploy
```

`wrangler deploy` prints a URL like `https://weather-proxy.<your-subdomain>.workers.dev`. Put that into `Config.xcconfig` and `WeatherApp/Info.plist`:

```
BACKEND_BASE_URL = https://weather-proxy.<your-subdomain>.workers.dev
```

## Verifying cache + rate limits in production

```sh
# 1. First request — cache MISS, provider call
curl -i "https://weather-proxy.<your-subdomain>.workers.dev/weather?latitude=40.71&longitude=-74.01&fields=temperature&timesteps=1h&units=imperial" | head -20
# Expect: HTTP/2 200, X-Weather-Cache: MISS, X-Provider-Call: 1

# 2. Same request again — cache HIT, no provider call
curl -i "https://weather-proxy.<your-subdomain>.workers.dev/weather?latitude=40.71&longitude=-74.01&fields=temperature&timesteps=1h&units=imperial" | head -20
# Expect: HTTP/2 200, X-Weather-Cache: HIT, X-Provider-Call: 0

# 3. Coords rounded to 2 decimals — should also HIT (same cache key)
curl -i "https://weather-proxy.<your-subdomain>.workers.dev/weather?latitude=40.7128&longitude=-74.0060&fields=temperature&timesteps=1h&units=imperial" | head -20
# Expect: HTTP/2 200, X-Weather-Cache: HIT, X-Provider-Call: 0

# 4. Invalid request
curl -i "https://weather-proxy.<your-subdomain>.workers.dev/weather?latitude=999&longitude=-74.01&fields=temperature&timesteps=1h&units=imperial"
# Expect: HTTP/2 400, {"error":{"code":"invalid_location",...}}

# 5. Burst past the per-IP minute limit (21 requests rapid-fire)
for i in $(seq 1 21); do
  curl -s -o /dev/null -w "req $i: %{http_code}\n" "https://weather-proxy.<your-subdomain>.workers.dev/weather?latitude=40.71&longitude=-74.01&fields=temperature&timesteps=1h&units=imperial"
done
# Expect: requests 1-20 → 200, request 21 → 429
```

## Important: purging the edge cache after a Worker change

Cloudflare's edge may cache the Worker's response (especially if the old `Cache-Control: public` was used, or if a previous deploy populated the edge). The current Worker uses `Cache-Control: private` so the edge **will not** cache new responses, but **existing edge-cached responses will still be served** until their TTL expires (up to 5 minutes from when they were cached, given the old `max-age=300`).

If you redeploy and the debug headers don't show up on a request, purge the edge cache:

```sh
# Option A: Single-URL purge via the Cloudflare dashboard.
#   Workers & Pages → weather-proxy → Settings → Caching → Purge Cache → Custom Purge.
#   Paste: https://weather-proxy.<your-subdomain>.workers.dev/weather?latitude=40.71&longitude=-74.01&fields=temperature&timesteps=1h&units=imperial

# Option B: API purge by host. Get your zone_id and an API token from the
# Cloudflare dashboard first.
curl -X POST "https://api.cloudflare.com/client/v4/zones/<ZONE_ID>/purge_cache" \
  -H "Authorization: Bearer <API_TOKEN>" \
  -H "Content-Type: application/json" \
  -d '{"hosts":["weather-proxy.<your-subdomain>.workers.dev"]}'
```

After purging, re-run the verification curls above.

## Key rotation (important)

The previous Tomorrow.io key was hardcoded in the iOS bundle (`Utilities/Constants.swift`, removed in Phase 1). Treat that key as compromised.

1. Sign in to https://app.tomorrow.io.
2. Revoke the old key and issue a new one.
3. `wrangler secret put TOMORROW_IO_API_KEY` with the new value.
4. `wrangler deploy` to roll the change.
5. Verify by `curl` against the deployed URL.

## What this worker does NOT do (Phase 1 scope)

- No AI summary endpoint. Phase 1 is the weather proxy only.
- No authentication on incoming requests beyond the per-IP rate limit. Add Cloudflare Access or a signed-JWT scheme when abuse appears.
- No persistent storage beyond the Workers KV namespace. The 5-minute response cache is stored in Workers KV (the same `WEATHER_COUNTERS` namespace that holds the rate-limit counters; the key prefixes are disjoint).
- No modification of the upstream JSON. The iOS decoder still consumes Tomorrow.io's response shape directly.

## Limits reference

| Scope | Window | Limit | Counter key |
|---|---|---|---|
| Provider | UTC day | 500 | `provider:day:YYYY-MM-DD` |
| Provider | UTC hour | 25 | `provider:hour:YYYY-MM-DD-HH` |
| Per IP | UTC minute | 20 | `ip:<ip>:minute:YYYY-MM-DD-HH-MM` |
| Per IP | UTC hour | 100 | `ip:<ip>:hour:YYYY-MM-DD-HH` |

> **Why no per-second provider limit?** Cloudflare KV requires `expirationTtl >= 60` seconds, so sub-minute counters can't be implemented with KV alone. The hour/day limits still cap the worst case at ~25 calls/hour, which is well within the Tomorrow.io free tier. A per-second burst limit would require a Durable Object (intentionally deferred per the Phase 1 scope).

Adjust in `src/index.js` (`PROVIDER_LIMITS` and `IP_LIMITS` constants) if you need different thresholds.

## What lives where

- `src/index.js` — the worker.
- `wrangler.toml` — Cloudflare project config. KV binding goes here. No secrets here.
- `.dev.vars` — local-only secrets for `wrangler dev`. Gitignored.
