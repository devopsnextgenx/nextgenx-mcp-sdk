# Put a reverse proxy in front

Use a reverse proxy when TLS, routing, or centralized access logging should be
handled outside the cppmcp process. Keep the backend on loopback or a private
network, configure the SDK's externally visible resource URI, and preserve
the HTTP response stream for SSE. Disable proxy buffering on the MCP route
and set an idle timeout long enough for an active event stream. The proxy
must remove client-supplied forwarding headers and set its own trusted
forwarded scheme and address values.

Nginx example for a backend bound to `127.0.0.1:8080`:

```nginx
location /mcp {
    proxy_pass http://127.0.0.1:8080/mcp;
    proxy_http_version 1.1;
    proxy_buffering off;
    proxy_read_timeout 1h;
    proxy_set_header Host $host;
    proxy_set_header X-Forwarded-Proto https;
    proxy_set_header X-Forwarded-For $remote_addr;
}
```

Caddy can terminate TLS automatically for a configured public hostname:

```caddy
mcp.example.test {
    reverse_proxy 127.0.0.1:8080
}
```

For Envoy, configure a TLS listener and route `/mcp` to a private upstream
cluster; disable response buffering for the route and set an explicit stream
idle timeout. Exact Envoy fields depend on the pinned Envoy release, so render
and validate the config with that release's `envoy --mode validate` before
deployment rather than copying an unverified version-specific snippet.

Test ordinary JSON responses, long-lived SSE, disconnects, auth challenges,
forwarded HTTPS metadata, and the negative path with an untrusted forwarded
header. See [Streamable HTTP](../transports/streamable-http.md) and
[TLS](../transports/tls.md).
