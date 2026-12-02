// SPDX-License-Identifier: MIT
#pragma once

#include <cstddef>
#include <functional>
#include <optional>
#include <string>
#include <vector>

#include <nlohmann/json.hpp>

namespace cppmcp {

struct SamplingRequest {
    nlohmann::json params = nlohmann::json::object();
};

struct SamplingResult {
    nlohmann::json value = nlohmann::json::object();

    static SamplingResult text(std::string text, std::string model,
                               std::string stop_reason = "endTurn");
};

struct Root {
    std::string uri;
    std::optional<std::string> name;
};

struct SamplingLimits {
    std::size_t max_tokens = 4096;
    std::size_t max_messages = 64;
    std::size_t max_message_bytes = 1024 * 1024;
    std::size_t requests_per_minute = 30;
};

class ISamplingApprover {
public:
    virtual ~ISamplingApprover() = default;
    virtual bool approve(const SamplingRequest& request) = 0;
};

using SamplingHandler = std::function<SamplingResult(const SamplingRequest&)>;
using RootsProvider = std::function<std::vector<Root>()>;

[[nodiscard]] SamplingResult validate_sampling_result(
    const nlohmann::json& value, std::size_t max_bytes = 1024 * 1024);
[[nodiscard]] std::vector<Root> validate_roots_result(
    const nlohmann::json& value, std::size_t max_roots = 64,
    std::size_t max_uri_bytes = 4096);
[[nodiscard]] nlohmann::json roots_to_json(const std::vector<Root>& roots);

}  // namespace cppmcp
