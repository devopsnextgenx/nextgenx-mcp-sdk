// SPDX-License-Identifier: MIT
#pragma once

#include <cstdint>
#include <map>
#include <memory>
#include <string>
#include <string_view>

namespace cppmcp {

class ILogger {
public:
    enum class Level { trace, debug, info, warn, error };
    virtual ~ILogger() = default;
    virtual void log(Level level, std::string_view message,
                     const std::map<std::string, std::string>& fields = {}) = 0;
};

class IMetricsSink {
public:
    virtual ~IMetricsSink() = default;
    virtual void counter(std::string_view name, std::uint64_t value,
                         const std::map<std::string, std::string>& labels = {}) = 0;
    virtual void histogram(std::string_view name, double value,
                           const std::map<std::string, std::string>& labels = {}) = 0;
};

struct TraceContext {
    std::string traceparent;
    std::string tracestate;
    std::string baggage;
};

class ITracer {
public:
    virtual ~ITracer() = default;
    virtual TraceContext extract(std::string_view traceparent,
                                 std::string_view tracestate,
                                 std::string_view baggage) = 0;
    virtual TraceContext current() const = 0;
};

[[nodiscard]] std::string redact_secrets(std::string_view text);

class RedactingLogger final : public ILogger {
public:
    explicit RedactingLogger(std::shared_ptr<ILogger> delegate);
    void log(Level level, std::string_view message,
             const std::map<std::string, std::string>& fields = {}) override;
private:
    std::shared_ptr<ILogger> delegate_;
};

}  // namespace cppmcp
