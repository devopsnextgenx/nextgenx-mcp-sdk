// SPDX-License-Identifier: MIT
#include "cppmcp/sampling.hpp"

#include <algorithm>
#include <cctype>
#include <stdexcept>

namespace cppmcp {
namespace {

bool valid_uri(std::string_view uri) {
    if (!uri.starts_with("file://") || uri.size() <= 7 ||
        uri.find_first_of("?#") != std::string_view::npos) {
        return false;
    }
    for (std::size_t i = 0; i < uri.size(); ++i) {
        const auto ch = static_cast<unsigned char>(uri[i]);
        if (ch <= 0x20 || ch == 0x7f) return false;
        if (uri[i] == '%' &&
            (i + 2 >= uri.size() ||
             !std::isxdigit(static_cast<unsigned char>(uri[i + 1])) ||
             !std::isxdigit(static_cast<unsigned char>(uri[i + 2])))) {
            return false;
        }
    }
    const auto path_start = uri.find('/', 7);
    if (path_start == std::string_view::npos) return false;
    auto encoded_path = uri.substr(path_start);
    std::string decoded_path;
    decoded_path.reserve(encoded_path.size());
    const auto hex_value = [](char ch) {
        if (ch >= '0' && ch <= '9') return ch - '0';
        if (ch >= 'a' && ch <= 'f') return ch - 'a' + 10;
        if (ch >= 'A' && ch <= 'F') return ch - 'A' + 10;
        return 0;
    };
    for (std::size_t i = 0; i < encoded_path.size(); ++i) {
        if (encoded_path[i] == '%') {
            decoded_path.push_back(static_cast<char>(
                (hex_value(encoded_path[i + 1]) << 4) |
                 hex_value(encoded_path[i + 2])));
            i += 2;
        } else {
            decoded_path.push_back(encoded_path[i]);
        }
    }
    const std::string_view path(decoded_path);
    std::size_t start = 0;
    while (start <= path.size()) {
        const auto end = path.find('/', start);
        const auto segment = path.substr(start, end == std::string_view::npos
                                                  ? path.size() - start
                                                  : end - start);
        if (segment == "..") return false;
        if (end == std::string_view::npos) break;
        start = end + 1;
    }
    return true;
}

bool valid_content_block(const nlohmann::json& block) {
    if (!block.is_object() || !block.contains("type") ||
        !block["type"].is_string()) {
        return false;
    }
    const auto type = block["type"].get<std::string>();
    if (type == "text") return block.contains("text") && block["text"].is_string();
    if (type == "image") return block.contains("data") && block["data"].is_string() &&
        block.contains("mimeType") && block["mimeType"].is_string();
    if (type == "audio") return block.contains("data") && block["data"].is_string() &&
        block.contains("mimeType") && block["mimeType"].is_string();
    if (type == "tool_use") return block.contains("id") && block["id"].is_string() &&
        block.contains("name") && block["name"].is_string() &&
        block.contains("input") && block["input"].is_object();
    return false;
}

}  // namespace

SamplingResult SamplingResult::text(std::string text, std::string model,
                                    std::string stop_reason) {
    return SamplingResult{{
        {"role", "assistant"},
        {"content", {{"type", "text"}, {"text", std::move(text)}}},
        {"model", std::move(model)},
        {"stopReason", std::move(stop_reason)},
    }};
}

SamplingResult validate_sampling_result(const nlohmann::json& value,
                                        std::size_t max_bytes) {
    if (!value.is_object() || value.value("role", std::string{}) != "assistant" ||
        !value.contains("model") || !value["model"].is_string() ||
        value["model"].get_ref<const std::string&>().empty() ||
        value["model"].get_ref<const std::string&>().size() > 256 ||
        !value.contains("stopReason") || !value["stopReason"].is_string() ||
        !value.contains("content")) {
        throw std::invalid_argument("Invalid sampling result");
    }
    const auto stop = value["stopReason"].get<std::string>();
    if (stop != "endTurn" && stop != "stopSequence" &&
        stop != "maxTokens" && stop != "toolUse") {
        throw std::invalid_argument("Invalid sampling stopReason");
    }
    const auto& content = value["content"];
    if (content.is_array()) {
        if (content.empty() ||
            !std::all_of(content.begin(), content.end(), valid_content_block)) {
            throw std::invalid_argument("Invalid sampling content");
        }
    } else if (!valid_content_block(content)) {
        throw std::invalid_argument("Invalid sampling content");
    }
    if (value.dump().size() > max_bytes) {
        throw std::length_error("Sampling result exceeds configured size limit");
    }
    return SamplingResult{value};
}

std::vector<Root> validate_roots_result(const nlohmann::json& value,
                                        std::size_t max_roots,
                                        std::size_t max_uri_bytes) {
    if (!value.is_object() || !value.contains("roots") ||
        !value["roots"].is_array() || value["roots"].size() > max_roots) {
        throw std::invalid_argument("Invalid roots result");
    }
    std::vector<Root> roots;
    roots.reserve(value["roots"].size());
    for (const auto& item : value["roots"]) {
        if (!item.is_object() || !item.contains("uri") ||
            !item["uri"].is_string()) {
            throw std::invalid_argument("Invalid root URI");
        }
        Root root;
        root.uri = item["uri"].get<std::string>();
        if (root.uri.size() > max_uri_bytes || !valid_uri(root.uri)) {
            throw std::invalid_argument("Root URI violates the file URI policy");
        }
        if (item.contains("name")) {
            if (!item["name"].is_string() ||
                item["name"].get_ref<const std::string&>().size() > 256) {
                throw std::invalid_argument("Invalid root name");
            }
            root.name = item["name"].get<std::string>();
        }
        roots.push_back(std::move(root));
    }
    return roots;
}

nlohmann::json roots_to_json(const std::vector<Root>& roots) {
    nlohmann::json result = nlohmann::json::array();
    for (const auto& root : roots) {
        nlohmann::json item{{"uri", root.uri}};
        if (root.name) item["name"] = *root.name;
        result.push_back(std::move(item));
    }
    return result;
}

}  // namespace cppmcp
