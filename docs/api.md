# REST API

Base URL: `https://100www.dev/api/v1`

The API exposes the server-side half of 100www: 175 of the 244 tools have a
REST handler. Browser-only tools intentionally return `501`.

## Authentication

API keys are optional for light use and recommended for automation:

```http
Authorization: Bearer 100w_live_xxx
```

Create a key at <https://100www.dev/dashboard/keys>. Keys are shown once, scoped
to `tools:read`, and inherit the plan's monthly units and per-minute limit.

Anonymous requests are rate-limited per IP. High-risk tools (active probes,
WHOIS, SMTP, paid data providers) may require a browser Turnstile challenge for
anonymous callers; API keys skip that challenge.

## Response envelope

Every handler returns the same shape:

```json
{
  "tool": "dns-lookup",
  "target": "example.com",
  "status": "ok",
  "location": "browser-api",
  "privacy": { "logs": false, "stores_query": false, "local_only": false, "history": "off" },
  "cache": { "hit": false, "ttl": 60 },
  "data": {},
  "errors": [],
  "meta": {
    "request_id": "req_01J8Z3",
    "elapsed_ms": 142,
    "units": 1,
    "share_url": "https://100www.dev/tools/dns-lookup/?d=example.com",
    "docs": "https://100www.dev/api",
    "rate_limit": { "limit": 20, "remaining": 19, "reset": 1730000000, "tier": "free" }
  }
}
```

`status` is `ok`, `error` or `timeout`. `errors` carries non-fatal upstream
messages; a fatal error uses the HTTP status plus an `error` object.

## Endpoints

| Method | Path | Purpose |
|---|---|---|
| `GET` | `/tools` | List tools with `api_ready` and `mcp_ready` flags |
| `GET` | `/tools/{slug}` | Run a tool with query parameters |
| `POST` | `/tools/{slug}` | Run a tool with a JSON body or complex options |
| `GET` | `/directory/listings` | Search the public directory |
| `GET` | `/directory/rankings` | Weekly and all-time rankings |
| `GET` | `/health` | Service health |

### Examples

```bash
# DNS
curl "https://100www.dev/api/v1/tools/dns-lookup?d=example.com&rec=A,MX"

# TLS certificate
curl "https://100www.dev/api/v1/tools/ssl-certificate-checker?host=example.com"

# WHOIS
curl "https://100www.dev/api/v1/tools/whois-lookup?d=example.com"

# Email authentication
curl "https://100www.dev/api/v1/tools/dmarc-checker?d=example.com"

# IP and ASN
curl "https://100www.dev/api/v1/tools/ip-location?ip=8.8.8.8"

# Directory search
curl "https://100www.dev/api/v1/directory/listings?q=dns&limit=10"
```

With a key:

```bash
curl -H "Authorization: Bearer 100w_live_xxx" \
  "https://100www.dev/api/v1/tools/whois-lookup?d=example.com"
```

POST is useful when the tool takes structured input:

```bash
curl -X POST "https://100www.dev/api/v1/tools/dns-lookup" \
  -H "Authorization: Bearer 100w_live_xxx" \
  -H "content-type: application/json" \
  -d '{"d":"example.com","rec":["A","AAAA","MX"]}'
```

## Errors

| HTTP | Code | Meaning |
|---|---|---|
| 400 | `invalid_params` | Missing or invalid parameter |
| 401 | `invalid_key` | Missing, revoked or malformed API key |
| 403 | `target_not_allowed` | Private, loopback or unverified scan target |
| 403 | `captcha_required` | Anonymous browser verification needed |
| 404 | `tool_not_found` | Unknown slug or unreleased tool |
| 429 | `rate_limited` | Per-minute limit exceeded |
| 429 | `quota_exceeded` | Monthly unit allowance exhausted |
| 502 | `upstream_error` | Resolver or target failed; retry is safe |

`429` and `503` responses include `Retry-After`. Always read
`meta.rate_limit` instead of hard-coding limits; they depend on the plan and the
tool.

## Targets and SSRF

The API only scans public targets. Private, loopback, link-local, CGNAT and
metadata addresses are rejected before a connection is made, and the production
service also filters outbound traffic at the network layer.
