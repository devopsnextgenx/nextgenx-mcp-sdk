// SPDX-License-Identifier: MIT
#pragma once

#include <cstddef>
#include <string>
#include <vector>

#include "cppmcp/apps/apps.hpp"
#include "cppmcp/auth/scope_authorization.hpp"
#include "cppmcp/server.hpp"
#include "cppmcp/server/features.hpp"

namespace cppmcp {

enum class AppsListing { always, supported_only };

struct AppSpec {
    std::string uri;
    std::string html;
    apps::UiResourceMeta ui_meta;
    std::string title;
    std::string description;
    std::size_t max_bytes = 8 * 1024 * 1024;
    auth::ScopeSet required_scopes;
    auth::DynamicScopeRequirements dynamic_scope_requirements;
    examples::CacheHint cache_hint{60'000, "private"};
};

class AppBuilder {
public:
    AppBuilder(cppmcp::Server& server, AppSpec spec);
    ~AppBuilder();

    AppBuilder& html(std::string value);
    AppBuilder& html_file(std::string path);
    AppBuilder& csp(apps::CspPolicy value);
    AppBuilder& permissions(apps::PermissionsPolicy value);
    AppBuilder& domain(std::string value);
    AppBuilder& prefers_border(bool value);
    AppBuilder& title(std::string value);
    AppBuilder& description(std::string value);
    AppBuilder& max_bytes(std::size_t value);
    AppBuilder& requires_scopes(auth::ScopeSet scopes);
    AppBuilder& cache_hint(examples::CacheHint value);

private:
    void register_app();
    cppmcp::Server* server_;
    AppSpec spec_;
};

ToolBuilder& operator_ui(ToolBuilder& builder, std::string resource_uri);

}  // namespace cppmcp
