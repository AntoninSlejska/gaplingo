# Optional ephemeral CORS proxy (Cloudflare Worker)

GapLingo Web works client-side by default using direct fetches, the Web Share Target API, and the URL-hash Bookmarklet. No proxy is deployed or enabled unless you explicitly opt in.

If you want one-click Web fetching for public sites that do not send CORS headers, you can deploy `worker.js` as a self-hosted Cloudflare Worker and build GapLingo Web with `--dart-define=CORS_PROXY_URL=https://your-worker.example.workers.dev`.

## Guarantees

- Accepts only `GET` and `OPTIONS` requests from an explicit `Origin` allowlist (`ALLOWED_ORIGINS`, defaulting to `https://www.slejska.eu`).
- Emits no logs of URLs, content, headers, or client IP addresses.
- Disables edge and client caching (`Cache-Control: no-store`, `cf.cacheTtl: 0`).
- Strips cookies and authorization headers on outbound requests and strips `Set-Cookie` on responses.
- Validates the target URL and every manual redirect hop (max 3) against localhost, private, link-local, metadata, CGNAT, and reserved IPv4/IPv6 ranges (including obfuscated numeric/hex/octal IPv4 and IPv4-mapped IPv6).
- Restricts upstream responses to `text/html`, `application/xhtml+xml`, and `text/plain` with a 10 MB streaming limit and a 10-second timeout.
- Propagates HTTP `401`, `402`, `403`, `407`, and `451` without attempting to bypass paywalls or logins.
- Exposes `X-GapLingo-Final-Url` on successful responses and `X-GapLingo-Error-Kind` (`origin_denied`, `private_url`, `paywall`) on errors so GapLingo Web can distinguish upstream paywall `403`s from proxy rejections and detect post-redirect login pages.

## Deploy with Wrangler

```bash
cd tools/cors-proxy
npx wrangler deploy
```

Copy the deployed Worker URL (for example `https://gaplingo-cors-proxy.<subdomain>.workers.dev`) and set it as the GitHub repository Actions variable `CORS_PROXY_URL` under **Settings -> Secrets and variables -> Actions -> Variables**. The `build-web` job in `.github/workflows/release.yml` passes it automatically when present.

## Configuration

Set the optional Worker environment variable:

- `ALLOWED_ORIGINS`: comma-separated list of allowed web origins (for example `https://www.slejska.eu,http://localhost:8913`).

Build GapLingo Web with the proxy enabled:

```bash
flutter build web --release --no-wasm-dry-run --base-href="/gaplingo/" \
  --dart-define=CORS_PROXY_URL=https://your-worker.example.workers.dev
```
