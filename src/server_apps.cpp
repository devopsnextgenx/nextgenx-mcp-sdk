// SPDX-License-Identifier: MIT
#include "cppmcp/server/apps.hpp"

#include <fstream>
#include <iterator>
#include <stdexcept>

namespace cppmcp {

AppBuilder::AppBuilder(cppmcp::Server& server, AppSpec spec)
    : server_(&server), spec_(std::move(spec)) {}

AppBuilder::~AppBuilder() {
    // Registration is performed by html/html_file (and mutators re-register as needed).
}

AppBuilder& AppBuilder::html(std::string value) {
    if (value.size() > spec_.max_bytes) throw std::invalid_argument("MCP App HTML exceeds max_bytes");
    spec_.html = std::move(value);
    register_app();
    return *this;
}

AppBuilder& AppBuilder::html_file(std::string path) {
    std::ifstream input;
    for (const std::string& candidate : {path, "../" + path, "../../" + path}) {
        input.open(candidate, std::ios::binary);
        if (input) break;
        input.clear();
    }
    if (!input) throw std::invalid_argument("unable to open MCP App HTML file");
    spec_.html.assign(std::istreambuf_iterator<char>(input), std::istreambuf_iterator<char>());
    if (spec_.html.size() > spec_.max_bytes) throw std::invalid_argument("MCP App HTML exceeds max_bytes");
    if (!spec_.html.empty()) register_app();
    return *this;
}

AppBuilder& AppBuilder::csp(apps::CspPolicy value) {
    spec_.ui_meta.csp = std::move(value);
    apps::validate_ui_resource_meta(spec_.ui_meta);
    if (!spec_.html.empty()) register_app();
    return *this;
}

AppBuilder& AppBuilder::permissions(apps::PermissionsPolicy value) {
    spec_.ui_meta.permissions = value;
    if (!spec_.html.empty()) register_app();
    return *this;
}

AppBuilder& AppBuilder::domain(std::string value) {
    spec_.ui_meta.domain = std::move(value);
    if (!spec_.html.empty()) register_app();
    return *this;
}

AppBuilder& AppBuilder::prefers_border(bool value) {
    spec_.ui_meta.prefers_border = value;
    if (!spec_.html.empty()) register_app();
    return *this;
}

AppBuilder& AppBuilder::title(std::string value) {
    spec_.title = std::move(value);
    return *this;
}

AppBuilder& AppBuilder::description(std::string value) {
    spec_.description = std::move(value);
    return *this;
}

AppBuilder& AppBuilder::max_bytes(std::size_t value) {
    spec_.max_bytes = value;
    return *this;
}

AppBuilder& AppBuilder::requires_scopes(auth::ScopeSet scopes) {
    spec_.required_scopes = std::move(scopes);
    return *this;
}

AppBuilder& AppBuilder::cache_hint(examples::CacheHint value) {
    spec_.cache_hint = std::move(value);
    return *this;
}

void AppBuilder::register_app() {
    if (spec_.uri.rfind("ui://", 0) != 0) throw std::invalid_argument("MCP App resource URI must start with ui://");
    if (spec_.uri.find_first_of(" \t\r\n") != std::string::npos)
        throw std::invalid_argument("invalid MCP App resource URI");
    if (spec_.html.empty()) throw std::invalid_argument("MCP App HTML must not be empty");
    if (spec_.html.size() > spec_.max_bytes) throw std::invalid_argument("MCP App HTML exceeds max_bytes");
    apps::validate_ui_resource_meta(spec_.ui_meta);
    server_->app_resources_.insert(spec_.uri);

    auto ui_meta = apps::ui_resource_meta_to_json(spec_.ui_meta);
    auto html = spec_.html;
    auto uri = spec_.uri;
    examples::ResourceBuilder builder = server_->resource(spec_.uri)
        .name(spec_.uri)
        .mime_type(apps::kAppMimeType)
        .size(spec_.html.size())
        .meta({{"ui", ui_meta}})
        .cache_hint(spec_.cache_hint);
    if (!spec_.title.empty()) builder.title(spec_.title);
    if (!spec_.description.empty()) builder.description(spec_.description);
    if (!spec_.required_scopes.empty()) builder.requires_scopes(spec_.required_scopes);
    builder.handler([html = std::move(html), uri = std::move(uri), ui_meta](const ToolContext&) {
        nlohmann::json content = {
            {"uri", uri},
            {"mimeType", apps::kAppMimeType},
            {"text", html},
            {"_meta", {{"ui", ui_meta}}}};
        return ReadResult{{{"contents", nlohmann::json::array({std::move(content)})}}};
    });
}

}  // namespace cppmcp
