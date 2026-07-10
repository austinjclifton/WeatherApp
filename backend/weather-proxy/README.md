# weather-proxy — Phase 1

Cloudflare Worker that proxies iOS weather requests to Tomorrow.io, with the API key held server-side only.

The iOS app calls:

```
GET $(BACKEND_BASE_URL)/weather?latitude=…&longitude=…&fields=…&timesteps=…&units=…
```

The worker validates input, injects the API key from its secret store, forwards to `https://api.tomorrow.io/v4/timelines`, and returns the JSON body unchanged.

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
curl "http://127.0.0.1:8787/weather?latitude=40.7128&longitude=-74.0060&fields=temperature&timesteps=1h&units=imperial"
```

You should see the same JSON shape the iOS app used to receive directly from Tomorrow.io.

## Production deploy

```sh
cd backend/weather-proxy
wrangler login
wrangler secret put TOMORROW_IO_API_KEY    # paste your real key when prompted
wrangler deploy
```

`wrangler deploy` prints a URL like `https://weather-proxy.<your-subdomain>.workers.dev`. Put that into `Config.xcconfig` for the Release configuration:

```
BACKEND_BASE_URL = https://weather-proxy.<your-subdomain>.workers.dev
```

## Key rotation (important)

The previous Tomorrow.io key was hardcoded in the iOS bundle (`Utilities/Constants.swift`, removed in Phase 1). Treat that key as compromised.

1. Sign in to https://app.tomorrow.io.
2. Revoke the old key and issue a new one.
3. `wrangler secret put TOMORROW_IO_API_KEY` with the new value.
4. (Optional) `wrangler deploy` to roll the change.
5. Verify by `curl` against the deployed URL.

## What this worker does NOT do (Phase 1 scope)

- No AI summary endpoint. Phase 1 is the weather proxy only.
- No authentication on incoming requests. Add Cloudflare Access or a signed-JWT scheme when abuse appears.
- No persistent storage. The 5-minute cache is Cloudflare's edge cache only.
- No modification of the upstream JSON. The iOS decoder still consumes Tomorrow.io's response shape directly.

## What lives where

- `src/index.js` — the worker.
- `wrangler.toml` — Cloudflare project config. No secrets here.
- `.dev.vars` — local-only secrets for `wrangler dev`. Add to `.gitignore`.
