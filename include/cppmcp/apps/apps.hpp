// SPDX-License-Identifier: MIT
#pragma once

#include <cstddef>
#include <optional>
#include <string>
#include <vector>

#include <nlohmann/json.hpp>

namespace cppmcp::apps {

inline constexpr const char* kUiExtensionId = "io.modelcontextprotocol/ui";
inline constexpr const char* kAppMimeType = "text/html;profile=mcp-app";

struct CspPolicy {
    std::vector<std::string> connect_domains;
    std::vector<std::string> resource_domains;
    std::vector<std::string> frame_domains;
    std::vector<std::string> base_uri_domains;
};

struct PermissionsPolicy {
    bool camera = false;
    bool microphone = false;
    bool geolocation = false;
    bool clipboard_write = false;
};

struct UiResourceMeta {
    CspPolicy csp;
    PermissionsPolicy permissions;
    std::string domain;
    bool prefers_border = false;
};

struct ToolUiMeta {
    std::string resource_uri;
    std::vector<std::string> visibility = {"model", "app"};
};

bool validate_csp_domain(std::string_view domain);
bool validate_csp(const CspPolicy& csp);
void validate_ui_resource_meta(const UiResourceMeta& meta);
std::string build_csp(const UiResourceMeta& meta);
std::string build_permissions_allow(const PermissionsPolicy& permissions);

nlohmann::json tool_ui_meta_to_json(const ToolUiMeta& meta);
std::optional<ToolUiMeta> tool_ui_meta_from_json(const nlohmann::json& value);
nlohmann::json ui_resource_meta_to_json(const UiResourceMeta& meta);
UiResourceMeta ui_resource_meta_from_json(const nlohmann::json& value);

bool client_supports_ui(const nlohmann::json& capabilities);
std::vector<std::string> lint_app_html(std::string_view html);

}  // namespace cppmcp::apps
