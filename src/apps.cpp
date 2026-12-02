// SPDX-License-Identifier: MIT
#include "cppmcp/apps/apps.hpp"

#include <algorithm>
#include <cctype>
#include <array>
#include <stdexcept>

namespace cppmcp::apps {

namespace {
constexpr std::size_t kMaxDomains = 64;
constexpr std::size_t kMaxDomainLength = 512;

bool valid_visibility(const nlohmann::json& value) {
    if (!value.is_array() || value.empty() || value.size() > 2) return false;
    for (const auto& entry : value) {
        if (!entry.is_string()) return false;
        const auto text = entry.get<std::string>();
        if (text != "model" && text != "app") return false;
    }
    return true;
}
}  // namespace

bool validate_csp_domain(std::string_view domain) {
    if (domain.empty() || domain.size() > kMaxDomainLength) return false;
    if (domain.find_first_of(" \t\r\n;,\"'") != std::string_view::npos) return false;
    std::string text(domain);
    const auto scheme = text.find("://");
    if (scheme == std::string::npos) return false;
    const std::string scheme_text = text.substr(0, scheme);
    if (scheme_text != "http" && scheme_text != "https" &&
        scheme_text != "ws" && scheme_text != "wss") return false;
    std::string authority = text.substr(scheme + 3);
    if (authority.empty() || authority.find('@') != std::string::npos) return false;
    if (authority.find('/') != std::string::npos || authority.find('?') != std::string::npos ||
        authority.find('#') != std::string::npos) return false;
    std::string host = authority;
    if (auto colon = host.find(':'); colon != std::string::npos) {
        host = host.substr(0, colon);
        const auto port = authority.substr(colon + 1);
        if (port.empty()) return false;
        for (char ch : port) if (!std::isdigit(static_cast<unsigned char>(ch))) return false;
        int number = 0;
        for (char ch : port) number = number * 10 + (ch - '0');
        if (number < 1 || number > 65535) return false;
    }
    if (!host.empty() && host.rfind("*.", 0) == 0) host = host.substr(2);
    if (host.empty()) return false;
    for (char ch : host) {
        if (!(std::isalnum(static_cast<unsigned char>(ch)) || ch == '-' ||
              ch == '.' || ch == ':')) return false;
    }
    return host.find("..") == std::string::npos;
}

bool validate_csp(const CspPolicy& csp) {
    const std::vector<const std::vector<std::string>*> lists = {
        &csp.connect_domains, &csp.resource_domains,
        &csp.frame_domains, &csp.base_uri_domains};
    for (const auto* list : lists) {
        if (list->size() > kMaxDomains) return false;
        for (const auto& domain : *list) if (!validate_csp_domain(domain)) return false;
    }
    return true;
}

void validate_ui_resource_meta(const UiResourceMeta& meta) {
    if (!validate_csp(meta.csp)) throw std::invalid_argument("invalid MCP App CSP domain");
}

std::string build_csp(const UiResourceMeta& meta) {
    validate_ui_resource_meta(meta);
    std::string csp = "default-src 'none'";
    auto append = [&](const char* directive, const std::vector<std::string>& domains,
                      const std::string& extras = "") {
        csp += "; " + std::string(directive);
        if (!extras.empty()) csp += " " + extras;
        for (const auto& domain : domains) csp += " " + domain;
    };
    append("connect-src", meta.csp.connect_domains);
    append("script-src", meta.csp.resource_domains, "'self' 'unsafe-inline'");
    append("style-src", meta.csp.resource_domains, "'self' 'unsafe-inline'");
    append("img-src", meta.csp.resource_domains, "'self' data:");
    append("font-src", meta.csp.resource_domains);
    append("media-src", meta.csp.resource_domains, "'self' data:");
    append("frame-src", meta.csp.frame_domains);
    append("base-uri", meta.csp.base_uri_domains);
    return csp;
}

std::string build_permissions_allow(const PermissionsPolicy& permissions) {
    std::vector<std::string> allow;
    if (permissions.camera) allow.emplace_back("camera");
    if (permissions.microphone) allow.emplace_back("microphone");
    if (permissions.geolocation) allow.emplace_back("geolocation");
    if (permissions.clipboard_write) allow.emplace_back("clipboard-write");
    return allow.empty() ? std::string{} : ("allow=" + [&]{
        std::string value;
        for (std::size_t i = 0; i < allow.size(); ++i) {
            if (i) value += "; ";
            value += allow[i];
        }
        return value;
    }());
}

nlohmann::json tool_ui_meta_to_json(const ToolUiMeta& meta) {
    if (!meta.resource_uri.empty() &&
        (meta.resource_uri.rfind("ui://", 0) != 0 ||
         meta.resource_uri.find_first_of(" \r\n\t") != std::string::npos)) {
        throw std::invalid_argument("invalid ui:// resourceUri");
    }
    if (!valid_visibility(nlohmann::json(meta.visibility))) {
        throw std::invalid_argument("invalid MCP App tool visibility");
    }
    nlohmann::json ui = {{"visibility", meta.visibility}};
    if (!meta.resource_uri.empty()) ui["resourceUri"] = meta.resource_uri;
    return ui;
}

std::optional<ToolUiMeta> tool_ui_meta_from_json(const nlohmann::json& value) {
    if (!value.is_object()) return std::nullopt;
    ToolUiMeta result;
    if (value.contains("resourceUri")) {
        if (!value["resourceUri"].is_string()) return std::nullopt;
        result.resource_uri = value["resourceUri"].get<std::string>();
    }
    if (value.contains("visibility")) {
        if (!valid_visibility(value["visibility"])) return std::nullopt;
        result.visibility = value["visibility"].get<std::vector<std::string>>();
    }
    if (!result.resource_uri.empty() && result.resource_uri.rfind("ui://", 0) != 0)
        return std::nullopt;
    return result;
}

nlohmann::json ui_resource_meta_to_json(const UiResourceMeta& meta) {
    validate_ui_resource_meta(meta);
    nlohmann::json ui = {
        {"csp", {
            {"connectDomains", meta.csp.connect_domains},
            {"resourceDomains", meta.csp.resource_domains},
            {"frameDomains", meta.csp.frame_domains},
            {"baseUriDomains", meta.csp.base_uri_domains}}},
        {"permissions", nlohmann::json::object()},
        {"prefersBorder", meta.prefers_border}};
    if (meta.permissions.camera) ui["permissions"]["camera"] = nlohmann::json::object();
    if (meta.permissions.microphone) ui["permissions"]["microphone"] = nlohmann::json::object();
    if (meta.permissions.geolocation) ui["permissions"]["geolocation"] = nlohmann::json::object();
    if (meta.permissions.clipboard_write) ui["permissions"]["clipboardWrite"] = nlohmann::json::object();
    if (!meta.domain.empty()) ui["domain"] = meta.domain;
    return ui;
}

UiResourceMeta ui_resource_meta_from_json(const nlohmann::json& value) {
    if (!value.is_object()) throw std::invalid_argument("MCP App resource _meta.ui must be an object");
    UiResourceMeta result;
    if (!value.contains("csp") || !value["csp"].is_object()) return result;
    const auto& csp = value["csp"];
    for (const auto& [key, target] : std::initializer_list<std::pair<const char*, std::vector<std::string>*>>{
             {"connectDomains", &result.csp.connect_domains},
             {"resourceDomains", &result.csp.resource_domains},
             {"frameDomains", &result.csp.frame_domains},
             {"baseUriDomains", &result.csp.base_uri_domains}}) {
        if (csp.contains(key)) {
            if (!csp[key].is_array()) throw std::invalid_argument("invalid CSP domain list");
            for (const auto& entry : csp[key]) {
                if (!entry.is_string()) throw std::invalid_argument("invalid CSP domain");
                target->push_back(entry.get<std::string>());
            }
        }
    }
    if (value.contains("domain")) {
        if (!value["domain"].is_string()) throw std::invalid_argument("invalid MCP App domain");
        result.domain = value["domain"].get<std::string>();
    }
    result.prefers_border = value.value("prefersBorder", false);
    if (value.contains("permissions") && value["permissions"].is_object()) {
        const auto& permissions = value["permissions"];
        result.permissions.camera = permissions.contains("camera");
        result.permissions.microphone = permissions.contains("microphone");
        result.permissions.geolocation = permissions.contains("geolocation");
        result.permissions.clipboard_write = permissions.contains("clipboardWrite");
    }
    validate_ui_resource_meta(result);
    return result;
}

bool client_supports_ui(const nlohmann::json& capabilities) {
    if (!capabilities.is_object()) return false;
    const auto extensions = capabilities.find("extensions");
    if (extensions == capabilities.end() || !extensions->is_object()) return false;
    const auto ui = extensions->find(kUiExtensionId);
    if (ui == extensions->end() || !ui->is_object()) return false;
    const auto mime_types = ui->find("mimeTypes");
    if (mime_types == ui->end() || !mime_types->is_array()) return false;
    for (const auto& type : *mime_types) {
        if (type.is_string() && type.get<std::string>() == kAppMimeType) return true;
    }
    return false;
}

std::vector<std::string> lint_app_html(std::string_view html) {
    std::vector<std::string> warnings;
    const std::string text(html);
    const std::array<std::string, 5> lifecycle = {
        "ui/initialize", "ui/notifications/initialized",
        "ui/notifications/tool-input", "ui/notifications/tool-result",
        "ui/resource-teardown"};
    for (const auto& value : lifecycle) if (text.find(value) == std::string::npos) warnings.push_back("missing " + value);
    if (text.find("eval(") != std::string::npos) warnings.push_back("contains eval()");
    if (text.find("<script src=") != std::string::npos) warnings.push_back("contains remote script");
    return warnings;
}

}  // namespace cppmcp::apps
