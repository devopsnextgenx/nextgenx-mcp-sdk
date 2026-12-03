# Cache client results

Use the client cache when repeated reads or stable tool results would
otherwise create unnecessary requests. `Client::cache()` exposes a bounded
cache with expiration. Choose keys that include the server identity, protocol
resource URI or tool arguments, authenticated principal, and any version
dimension that changes the result. Never reuse a private result across users.

```cpp {compile}
#include <cppmcp/client.hpp>
#include <chrono>

int main() {
    cppmcp::ClientCache cache;
    cache.put("public:catalog:v1", nlohmann::json{{"ready", true}},
              std::chrono::seconds(30));
    const auto value = cache.get("public:catalog:v1");
    if (!value) {
        throw std::runtime_error("cache entry expired or missing");
    }
}
```

The cache is process-local and bounded; it is not shared with other client
instances and does not persist to disk. Expiration controls freshness but does
not prove server authorization is unchanged. For subscriptions, invalidate
entries on relevant notifications and re-read canonical server state.
Otherwise choose a short TTL based on the data's sensitivity and update
frequency. Avoid caching credentials, OAuth challenges, task state, or
responses that contain user-specific private data under a global key.

Test expiration, eviction under the configured entry maximum, and cache
isolation between principals. The protocol may include resource cache hints;
interpret their scope and lifetime conservatively. See the API reference and
[resource guidance](../server/resources.md).
