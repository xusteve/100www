# MCP server

100www exposes 12 read-only network diagnostics through the Model Context
Protocol. Agents can query DNS, certificates, headers, IP and ASN data; they
cannot change infrastructure.

Endpoint: `POST https://100www.dev/api/mcp` (JSON-RPC over HTTP).

## Authentication

`initialize` and `tools/list` work without credentials. `tools/call` requires an
API key from <https://100www.dev/dashboard/keys>; MCP access is included in the
Plus, Pro and Business plans.

```http
Authorization: Bearer 100w_live_xxx
```

## Client configuration

For clients that support streamable HTTP transports:

```json
{
  "mcpServers": {
    "100www": {
      "type": "http",
      "url": "https://100www.dev/api/mcp",
      "headers": {
        "Authorization": "Bearer 100w_live_xxx"
      }
    }
  }
}
```

## Tools

| Tool | What it returns |
|---|---|
| `dns_lookup` | A, AAAA, CNAME, MX, TXT, NS, SOA, CAA and HTTPS records over DoH |
| `ssl_inspect` | Certificate chain, issuer, validity and TLS protocol |
| `whois_lookup` | Raw WHOIS fields (registrar, status, abuse contact) |
| `rdap_lookup` | Structured RDAP registration data |
| `spf_check` | SPF record, include chain and lookup count |
| `dmarc_check` | DMARC policy, alignment and reporting addresses |
| `mx_lookup` | MX hosts with priority and resolution status |
| `security_headers_check` | CSP, HSTS, COOP/COEP, frame and content-type headers |
| `ip_info` | Geo, ASN, organisation and reverse DNS for an IP |
| `asn_whois` | RIR registration data for an ASN |
| `ip_prefix_lookup` | Prefix, route object and RIR owner |
| `directory_search` | Search the 100www directory of network tools |

## Examples

Initialize:

```bash
curl -X POST https://100www.dev/api/mcp \
  -H "content-type: application/json" \
  -H "accept: application/json, text/event-stream" \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "initialize",
    "params": {
      "protocolVersion": "2025-06-18",
      "capabilities": {},
      "clientInfo": { "name": "curl", "version": "1.0.0" }
    }
  }'
```

List tools:

```bash
curl -X POST https://100www.dev/api/mcp \
  -H "content-type: application/json" \
  -H "accept: application/json, text/event-stream" \
  -d '{"jsonrpc":"2.0","id":2,"method":"tools/list"}'
```

Call a tool:

```bash
curl -X POST https://100www.dev/api/mcp \
  -H "Authorization: Bearer 100w_live_xxx" \
  -H "content-type: application/json" \
  -H "accept: application/json, text/event-stream" \
  -d '{
    "jsonrpc": "2.0",
    "id": 3,
    "method": "tools/call",
    "params": {
      "name": "dns_lookup",
      "arguments": { "d": "example.com" }
    }
  }'
```

## Notes

- Results are read-only and cached briefly where the underlying source allows it.
- Targets are sent to public resolvers, RDAP servers and certificate authorities.
  Do not send secrets, internal hostnames or personal data.
- Private, loopback and metadata targets are rejected.
- Rate limits follow the API key's plan.
