# 100www

**244 network diagnostics in one place** — DNS, SSL/TLS, WHOIS/RDAP, IP/ASN, email authentication, HTTP, SEO and uptime monitoring. Built for people who debug the internet every day.

[Website](https://100www.dev) · [REST API](https://100www.dev/api) · [MCP](https://100www.dev/mcp) · [Pricing](https://100www.dev/pricing) · [Status](https://status.100www.dev)

![100www home](assets/home.png)

## What it does

- **244 tools** across 12 categories: DNS, domain, WHOIS, IP, email, SSL/TLS, HTTP, security, host, encoding, SEO and image.
- **175 tools expose a REST handler** with one JSON envelope, consistent errors and plan-aware quotas. Browser-only tools return `501` by design.
- **MCP server** exposes 12 read-only diagnostics to Claude, Cursor and other agents.
- **Monitoring** for SSL expiry, domain expiry, DNS records and HTTP availability, with email and Slack alerts.
- **7 languages**: English, Simplified Chinese, Traditional Chinese, Japanese, German, French and Vietnamese.

![DNS lookup with live results](assets/tool-dns.png)

## Quick start

Anonymous calls work with per-IP rate limits:

```bash
curl "https://100www.dev/api/v1/tools/dns-lookup?d=example.com"
curl "https://100www.dev/api/v1/tools/ssl-certificate-checker?host=example.com"
curl "https://100www.dev/api/v1/tools/whois-lookup?d=example.com"
```

For automation, create an API key at <https://100www.dev/dashboard/keys> and send it as a Bearer token:

```bash
curl -H "Authorization: Bearer 100w_live_xxx" \
  "https://100www.dev/api/v1/tools/dmarc-checker?d=example.com"
```

API keys also skip the browser verification challenge that applies to anonymous callers on high-risk tools.

## MCP

The hosted MCP endpoint speaks JSON-RPC over HTTP:

```bash
curl -X POST https://100www.dev/api/mcp \
  -H "Authorization: Bearer 100w_live_xxx" \
  -H "content-type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
```

Read-only tools: `dns_lookup`, `ssl_inspect`, `whois_lookup`, `rdap_lookup`, `spf_check`, `dmarc_check`, `mx_lookup`, `security_headers_check`, `ip_info`, `asn_whois`, `ip_prefix_lookup`, `directory_search`.

See [docs/mcp.md](docs/mcp.md) for client configuration and examples.

## API docs

- [REST API reference](docs/api.md) — authentication, response envelope, errors, rate limits, endpoint examples.
- [MCP setup](docs/mcp.md) — JSON-RPC calls and client configuration.

![REST API reference](assets/api.png)

## Plans

All 244 tools are free to use in the browser. Paid plans add API units, more keys, MCP access, longer history and more monitors: <https://100www.dev/pricing>.

## Repository scope

This repository contains documentation, examples and marketing screenshots for the hosted 100www service. The service itself is proprietary; the docs and examples here are MIT licensed.

## Security

Report vulnerabilities to `hello@100www.dev`. Please do not open a public issue for an unpatched vulnerability.
