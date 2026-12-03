<?xml version='1.0' encoding='UTF-8' standalone='yes' ?>
<tagfile doxygen_version="1.9.8">
  <compound kind="file">
    <name>bridge.hpp</name>
    <path>cppmcp/apps/host/</path>
    <filename>bridge_8hpp.html</filename>
    <includes id="apps_2apps_8hpp" name="apps.hpp" local="yes" import="no" module="no" objc="no">cppmcp/apps/apps.hpp</includes>
    <includes id="client_8hpp" name="client.hpp" local="yes" import="no" module="no" objc="no">cppmcp/client.hpp</includes>
    <class kind="struct">cppmcp::apps::UiLaunch</class>
    <class kind="class">cppmcp::apps::IUiResourceReviewer</class>
    <class kind="class">cppmcp::apps::LintUiResourceReviewer</class>
    <class kind="class">cppmcp::apps::IViewChannel</class>
    <class kind="class">cppmcp::apps::InMemoryViewChannel</class>
    <class kind="class">cppmcp::apps::PipeViewChannel</class>
    <class kind="struct">cppmcp::apps::HostContext</class>
    <class kind="class">cppmcp::apps::HostContextProvider</class>
    <class kind="class">cppmcp::apps::IHostActions</class>
    <class kind="struct">cppmcp::apps::HostPolicy</class>
    <class kind="class">cppmcp::apps::AppBridge</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::apps</namespace>
  </compound>
  <compound kind="file">
    <name>auth_context.hpp</name>
    <path>cppmcp/auth/</path>
    <filename>auth__context_8hpp.html</filename>
    <class kind="struct">cppmcp::auth::AuthContext</class>
    <class kind="class">cppmcp::auth::TokenVerificationError</class>
    <class kind="class">cppmcp::auth::ITokenVerifier</class>
    <class kind="class">cppmcp::auth::IRateLimiter</class>
    <class kind="struct">cppmcp::auth::ExchangedToken</class>
    <class kind="class">cppmcp::auth::ITokenExchanger</class>
    <class kind="class">cppmcp::auth::StaticBearerAuthenticator</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::auth</namespace>
  </compound>
  <compound kind="file">
    <name>introspection_verifier.hpp</name>
    <path>cppmcp/auth/</path>
    <filename>introspection__verifier_8hpp.html</filename>
    <includes id="auth__context_8hpp" name="auth_context.hpp" local="yes" import="no" module="no" objc="no">cppmcp/auth/auth_context.hpp</includes>
    <includes id="network__policy_8hpp" name="network_policy.hpp" local="yes" import="no" module="no" objc="no">cppmcp/net/network_policy.hpp</includes>
    <class kind="struct">cppmcp::auth::IntrospectionVerifierOptions</class>
    <class kind="class">cppmcp::auth::IntrospectionVerifier</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::auth</namespace>
  </compound>
  <compound kind="file">
    <name>jwt_verifier.hpp</name>
    <path>cppmcp/auth/</path>
    <filename>jwt__verifier_8hpp.html</filename>
    <includes id="auth__context_8hpp" name="auth_context.hpp" local="yes" import="no" module="no" objc="no">cppmcp/auth/auth_context.hpp</includes>
    <includes id="network__policy_8hpp" name="network_policy.hpp" local="yes" import="no" module="no" objc="no">cppmcp/net/network_policy.hpp</includes>
    <class kind="struct">cppmcp::auth::JwtVerifierOptions</class>
    <class kind="class">cppmcp::auth::JwtVerifier</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::auth</namespace>
  </compound>
  <compound kind="file">
    <name>scope_authorization.hpp</name>
    <path>cppmcp/auth/</path>
    <filename>scope__authorization_8hpp.html</filename>
    <class kind="struct">cppmcp::auth::RequestView</class>
    <class kind="class">cppmcp::auth::ScopeHierarchy</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::auth</namespace>
  </compound>
  <compound kind="file">
    <name>client.hpp</name>
    <path>cppmcp/</path>
    <filename>client_8hpp.html</filename>
    <includes id="connection_8hpp" name="connection.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/connection.hpp</includes>
    <includes id="transport_8hpp" name="transport.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/transport.hpp</includes>
    <includes id="sampling_8hpp" name="sampling.hpp" local="yes" import="no" module="no" objc="no">cppmcp/sampling.hpp</includes>
    <includes id="client_2tasks_8hpp" name="tasks.hpp" local="yes" import="no" module="no" objc="no">cppmcp/client/tasks.hpp</includes>
    <includes id="server_8hpp" name="server.hpp" local="yes" import="no" module="no" objc="no">cppmcp/server.hpp</includes>
    <includes id="http__client_8hpp" name="http_client.hpp" local="yes" import="no" module="no" objc="no">cppmcp/transport/http_client.hpp</includes>
    <class kind="struct">cppmcp::ClientInfo</class>
    <class kind="struct">cppmcp::ClientOptions</class>
    <class kind="class">cppmcp::ClientCache</class>
    <class kind="class">cppmcp::Client</class>
    <class kind="struct">cppmcp::Client::CallToolOptions</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::apps</namespace>
  </compound>
  <compound kind="file">
    <name>oauth_metadata.hpp</name>
    <path>cppmcp/client/</path>
    <filename>oauth__metadata_8hpp.html</filename>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::client</namespace>
  </compound>
  <compound kind="file">
    <name>oauth_provider.hpp</name>
    <path>cppmcp/client/</path>
    <filename>oauth__provider_8hpp.html</filename>
    <includes id="scope__authorization_8hpp" name="scope_authorization.hpp" local="yes" import="no" module="no" objc="no">cppmcp/auth/scope_authorization.hpp</includes>
    <includes id="network__policy_8hpp" name="network_policy.hpp" local="yes" import="no" module="no" objc="no">cppmcp/net/network_policy.hpp</includes>
    <includes id="http__client_8hpp" name="http_client.hpp" local="yes" import="no" module="no" objc="no">cppmcp/transport/http_client.hpp</includes>
    <class kind="struct">cppmcp::client::OAuthClientRegistration</class>
    <class kind="struct">cppmcp::client::OAuthToken</class>
    <class kind="struct">cppmcp::client::OAuthTokenKey</class>
    <class kind="class">cppmcp::client::ITokenStore</class>
    <class kind="class">cppmcp::client::MemoryTokenStore</class>
    <class kind="class">cppmcp::client::FileTokenStore</class>
    <class kind="class">cppmcp::client::ClientRegistrationStore</class>
    <class kind="class">cppmcp::client::OAuthError</class>
    <class kind="class">cppmcp::client::IClientInfoPrompt</class>
    <class kind="class">cppmcp::client::IUserAgentLauncher</class>
    <class kind="struct">cppmcp::client::OAuthProviderOptions</class>
    <class kind="class">cppmcp::client::OAuthProvider</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::client</namespace>
    <member kind="define">
      <type>#define</type>
      <name>CPPMCP_OAUTH_ERROR</name>
      <anchorfile>oauth__provider_8hpp.html</anchorfile>
      <anchor>ae182c912a37c39677666958fb9f4ccd4</anchor>
      <arglist>(name, reason_text)</arglist>
    </member>
  </compound>
  <compound kind="file">
    <name>tasks.hpp</name>
    <path>cppmcp/client/</path>
    <filename>client_2tasks_8hpp.html</filename>
    <class kind="class">cppmcp::TaskHandle</class>
    <namespace>cppmcp</namespace>
  </compound>
  <compound kind="file">
    <name>tasks.hpp</name>
    <path>cppmcp/server/</path>
    <filename>server_2tasks_8hpp.html</filename>
    <class kind="struct">cppmcp::TaskRecord</class>
    <class kind="class">cppmcp::ITaskStore</class>
    <class kind="class">cppmcp::InMemoryTaskStore</class>
    <namespace>cppmcp</namespace>
  </compound>
  <compound kind="file">
    <name>token_store_adapters.hpp</name>
    <path>cppmcp/client/</path>
    <filename>token__store__adapters_8hpp.html</filename>
    <includes id="oauth__provider_8hpp" name="oauth_provider.hpp" local="yes" import="no" module="no" objc="no">cppmcp/client/oauth_provider.hpp</includes>
    <class kind="class">cppmcp::client::KeychainTokenStore</class>
    <class kind="class">cppmcp::client::CredentialManagerTokenStore</class>
    <class kind="class">cppmcp::client::SecretServiceTokenStore</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::client</namespace>
  </compound>
  <compound kind="file">
    <name>connection.hpp</name>
    <path>cppmcp/core/</path>
    <filename>connection_8hpp.html</filename>
    <includes id="json__rpc_8hpp" name="json_rpc.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/json_rpc.hpp</includes>
    <includes id="transport_8hpp" name="transport.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/transport.hpp</includes>
    <class kind="class">cppmcp::core::Connection</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::core</namespace>
  </compound>
  <compound kind="file">
    <name>json_rpc.hpp</name>
    <path>cppmcp/core/</path>
    <filename>json__rpc_8hpp.html</filename>
    <class kind="struct">cppmcp::core::RpcError</class>
    <class kind="struct">cppmcp::core::Request</class>
    <class kind="struct">cppmcp::core::Notification</class>
    <class kind="struct">cppmcp::core::ResultResponse</class>
    <class kind="struct">cppmcp::core::ErrorResponse</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::core</namespace>
  </compound>
  <compound kind="file">
    <name>json_schema.hpp</name>
    <path>cppmcp/core/</path>
    <filename>json__schema_8hpp.html</filename>
    <class kind="struct">cppmcp::core::SchemaValidationLimits</class>
    <class kind="struct">cppmcp::core::SchemaValidationError</class>
    <class kind="class">cppmcp::core::ICompiledSchema</class>
    <class kind="class">cppmcp::core::ISchemaValidator</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::core</namespace>
  </compound>
  <compound kind="file">
    <name>limits.hpp</name>
    <path>cppmcp/core/</path>
    <filename>limits_8hpp.html</filename>
    <class kind="struct">cppmcp::ServerLimits</class>
    <namespace>cppmcp</namespace>
  </compound>
  <compound kind="file">
    <name>log.hpp</name>
    <path>cppmcp/core/</path>
    <filename>log_8hpp.html</filename>
    <class kind="struct">cppmcp::core::log::detail::State</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::core</namespace>
    <namespace>cppmcp::core::log</namespace>
    <namespace>cppmcp::core::log::detail</namespace>
    <member kind="define">
      <type>#define</type>
      <name>CPPMCP_FUNC</name>
      <anchorfile>log_8hpp.html</anchorfile>
      <anchor>a1faa3d03fd50d8a2060d6fee0e531b10</anchor>
      <arglist></arglist>
    </member>
    <member kind="define">
      <type>#define</type>
      <name>CPPMCP_LOG</name>
      <anchorfile>log_8hpp.html</anchorfile>
      <anchor>ae7505ababce76104b641ef08b7bff8ca</anchor>
      <arglist>(level_, expr_)</arglist>
    </member>
    <member kind="define">
      <type>#define</type>
      <name>CPPMCP_LOG_TRACE</name>
      <anchorfile>log_8hpp.html</anchorfile>
      <anchor>a6470352f949ee8b5a892bdb92651176c</anchor>
      <arglist>(expr_)</arglist>
    </member>
    <member kind="define">
      <type>#define</type>
      <name>CPPMCP_LOG_DEBUG</name>
      <anchorfile>log_8hpp.html</anchorfile>
      <anchor>a0913ec92bd1d0288ffda7aeda29c34b7</anchor>
      <arglist>(expr_)</arglist>
    </member>
    <member kind="define">
      <type>#define</type>
      <name>CPPMCP_LOG_INFO</name>
      <anchorfile>log_8hpp.html</anchorfile>
      <anchor>aac96e26580ffef13286138be7f15a249</anchor>
      <arglist>(expr_)</arglist>
    </member>
    <member kind="define">
      <type>#define</type>
      <name>CPPMCP_LOG_WARN</name>
      <anchorfile>log_8hpp.html</anchorfile>
      <anchor>a24fa479df285085b935c2b7234a233a4</anchor>
      <arglist>(expr_)</arglist>
    </member>
    <member kind="define">
      <type>#define</type>
      <name>CPPMCP_LOG_ERROR</name>
      <anchorfile>log_8hpp.html</anchorfile>
      <anchor>a19503aa286fdf8671b16d5393f65fc18</anchor>
      <arglist>(expr_)</arglist>
    </member>
  </compound>
  <compound kind="file">
    <name>meta.hpp</name>
    <path>cppmcp/core/</path>
    <filename>meta_8hpp.html</filename>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::core</namespace>
    <namespace>cppmcp::core::meta</namespace>
  </compound>
  <compound kind="file">
    <name>observability.hpp</name>
    <path>cppmcp/core/</path>
    <filename>observability_8hpp.html</filename>
    <class kind="class">cppmcp::ILogger</class>
    <class kind="class">cppmcp::IMetricsSink</class>
    <class kind="struct">cppmcp::TraceContext</class>
    <class kind="class">cppmcp::ITracer</class>
    <class kind="class">cppmcp::RedactingLogger</class>
    <namespace>cppmcp</namespace>
  </compound>
  <compound kind="file">
    <name>request_state.hpp</name>
    <path>cppmcp/core/</path>
    <filename>request__state_8hpp.html</filename>
    <class kind="struct">cppmcp::core::RequestStateKey</class>
    <class kind="struct">cppmcp::core::RequestStateBinding</class>
    <class kind="struct">cppmcp::core::RequestStateClaims</class>
    <class kind="class">cppmcp::core::IRequestStateCodec</class>
    <class kind="class">cppmcp::core::HmacRequestStateCodec</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::core</namespace>
  </compound>
  <compound kind="file">
    <name>transport.hpp</name>
    <path>cppmcp/core/</path>
    <filename>transport_8hpp.html</filename>
    <includes id="json__rpc_8hpp" name="json_rpc.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/json_rpc.hpp</includes>
    <class kind="class">cppmcp::core::ITransport</class>
    <class kind="class">cppmcp::core::IExecutor</class>
    <class kind="class">cppmcp::core::ThreadPoolExecutor</class>
    <class kind="class">cppmcp::core::MemoryTransport</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::core</namespace>
  </compound>
  <compound kind="file">
    <name>uri_template.hpp</name>
    <path>cppmcp/core/</path>
    <filename>uri__template_8hpp.html</filename>
    <class kind="class">cppmcp::core::UriTemplate</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::core</namespace>
  </compound>
  <compound kind="file">
    <name>version.hpp</name>
    <path>cppmcp/core/</path>
    <filename>version_8hpp.html</filename>
    <includes id="json__rpc_8hpp" name="json_rpc.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/json_rpc.hpp</includes>
    <class kind="struct">cppmcp::core::ProtocolVersion</class>
    <class kind="struct">cppmcp::core::VersionNegotiation</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::core</namespace>
    <member kind="define">
      <type>#define</type>
      <name>CPPMCP_VERSION_MAJOR</name>
      <anchorfile>version_8hpp.html</anchorfile>
      <anchor>a36f8749f7a06e69efabf0c0f18505ef1</anchor>
      <arglist></arglist>
    </member>
    <member kind="define">
      <type>#define</type>
      <name>CPPMCP_VERSION_MINOR</name>
      <anchorfile>version_8hpp.html</anchorfile>
      <anchor>a469912db6b6ecbe5f495d82362b536b1</anchor>
      <arglist></arglist>
    </member>
    <member kind="define">
      <type>#define</type>
      <name>CPPMCP_VERSION_PATCH</name>
      <anchorfile>version_8hpp.html</anchorfile>
      <anchor>a7002d63650b5a236dec578c6cd903521</anchor>
      <arglist></arglist>
    </member>
    <member kind="define">
      <type>#define</type>
      <name>CPPMCP_VERSION_STRING</name>
      <anchorfile>version_8hpp.html</anchorfile>
      <anchor>a7ae93acdec9d90e9b8926b36b19fa65c</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="file">
    <name>export.hpp</name>
    <path>cppmcp/</path>
    <filename>export_8hpp.html</filename>
    <member kind="define">
      <type>#define</type>
      <name>CPPMCP_API</name>
      <anchorfile>export_8hpp.html</anchorfile>
      <anchor>a86ba833e667cc2df9d95f2518b470578</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="file">
    <name>network_policy.hpp</name>
    <path>cppmcp/net/</path>
    <filename>network__policy_8hpp.html</filename>
    <class kind="struct">cppmcp::net::NetworkPolicy</class>
    <class kind="class">cppmcp::net::BlockedAddress</class>
    <class kind="struct">cppmcp::net::HttpResponse</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::net</namespace>
  </compound>
  <compound kind="file">
    <name>sampling.hpp</name>
    <path>cppmcp/</path>
    <filename>sampling_8hpp.html</filename>
    <class kind="struct">cppmcp::SamplingRequest</class>
    <class kind="struct">cppmcp::SamplingResult</class>
    <class kind="struct">cppmcp::Root</class>
    <class kind="struct">cppmcp::SamplingLimits</class>
    <class kind="class">cppmcp::ISamplingApprover</class>
    <namespace>cppmcp</namespace>
  </compound>
  <compound kind="file">
    <name>server.hpp</name>
    <path>cppmcp/</path>
    <filename>server_8hpp.html</filename>
    <includes id="auth__context_8hpp" name="auth_context.hpp" local="yes" import="no" module="no" objc="no">cppmcp/auth/auth_context.hpp</includes>
    <includes id="scope__authorization_8hpp" name="scope_authorization.hpp" local="yes" import="no" module="no" objc="no">cppmcp/auth/scope_authorization.hpp</includes>
    <includes id="json__rpc_8hpp" name="json_rpc.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/json_rpc.hpp</includes>
    <includes id="json__schema_8hpp" name="json_schema.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/json_schema.hpp</includes>
    <includes id="meta_8hpp" name="meta.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/meta.hpp</includes>
    <includes id="limits_8hpp" name="limits.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/limits.hpp</includes>
    <includes id="observability_8hpp" name="observability.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/observability.hpp</includes>
    <includes id="request__state_8hpp" name="request_state.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/request_state.hpp</includes>
    <includes id="version_8hpp" name="version.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/version.hpp</includes>
    <includes id="sampling_8hpp" name="sampling.hpp" local="yes" import="no" module="no" objc="no">cppmcp/sampling.hpp</includes>
    <includes id="server_2tasks_8hpp" name="tasks.hpp" local="yes" import="no" module="no" objc="no">cppmcp/server/tasks.hpp</includes>
    <includes id="http__server_8hpp" name="http_server.hpp" local="yes" import="no" module="no" objc="no">cppmcp/transport/http_server.hpp</includes>
    <class kind="struct">cppmcp::ServerInfo</class>
    <class kind="class">cppmcp::IRequestStateSubjectProvider</class>
    <class kind="struct">cppmcp::ServerOptions</class>
    <class kind="struct">cppmcp::ToolAnnotation</class>
    <class kind="struct">cppmcp::HeaderParamDefinition</class>
    <class kind="struct">cppmcp::InputRequired</class>
    <class kind="struct">cppmcp::PromptResult</class>
    <class kind="struct">cppmcp::ReadResult</class>
    <class kind="struct">cppmcp::ToolResult</class>
    <class kind="struct">cppmcp::ToolDefinition</class>
    <class kind="class">cppmcp::ToolBuilder</class>
    <class kind="class">cppmcp::ToolContext</class>
    <class kind="class">cppmcp::Server</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::transport</namespace>
    <namespace>cppmcp::examples</namespace>
  </compound>
  <compound kind="file">
    <name>apps.hpp</name>
    <path>cppmcp/apps/</path>
    <filename>apps_2apps_8hpp.html</filename>
    <class kind="struct">cppmcp::apps::CspPolicy</class>
    <class kind="struct">cppmcp::apps::PermissionsPolicy</class>
    <class kind="struct">cppmcp::apps::UiResourceMeta</class>
    <class kind="struct">cppmcp::apps::ToolUiMeta</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::apps</namespace>
  </compound>
  <compound kind="file">
    <name>apps.hpp</name>
    <path>cppmcp/server/</path>
    <filename>server_2apps_8hpp.html</filename>
    <includes id="apps_2apps_8hpp" name="apps.hpp" local="yes" import="no" module="no" objc="no">cppmcp/apps/apps.hpp</includes>
    <includes id="scope__authorization_8hpp" name="scope_authorization.hpp" local="yes" import="no" module="no" objc="no">cppmcp/auth/scope_authorization.hpp</includes>
    <includes id="server_8hpp" name="server.hpp" local="yes" import="no" module="no" objc="no">cppmcp/server.hpp</includes>
    <includes id="features_8hpp" name="features.hpp" local="yes" import="no" module="no" objc="no">cppmcp/server/features.hpp</includes>
    <class kind="struct">cppmcp::AppSpec</class>
    <class kind="class">cppmcp::AppBuilder</class>
    <namespace>cppmcp</namespace>
  </compound>
  <compound kind="file">
    <name>features.hpp</name>
    <path>cppmcp/server/</path>
    <filename>features_8hpp.html</filename>
    <includes id="json__rpc_8hpp" name="json_rpc.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/json_rpc.hpp</includes>
    <includes id="uri__template_8hpp" name="uri_template.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/uri_template.hpp</includes>
    <includes id="scope__authorization_8hpp" name="scope_authorization.hpp" local="yes" import="no" module="no" objc="no">cppmcp/auth/scope_authorization.hpp</includes>
    <includes id="server_8hpp" name="server.hpp" local="yes" import="no" module="no" objc="no">cppmcp/server.hpp</includes>
    <class kind="struct">cppmcp::examples::CacheHint</class>
    <class kind="struct">cppmcp::examples::PromptArgument</class>
    <class kind="struct">cppmcp::examples::PromptDefinition</class>
    <class kind="struct">cppmcp::examples::ResourceContent</class>
    <class kind="struct">cppmcp::examples::ResourceDefinition</class>
    <class kind="struct">cppmcp::examples::ResourceTemplateDefinition</class>
    <class kind="class">cppmcp::examples::ICompletionProvider</class>
    <class kind="struct">cppmcp::examples::FeatureOptions</class>
    <class kind="class">cppmcp::examples::FileResourceProvider</class>
    <class kind="class">cppmcp::examples::FeatureRegistry</class>
    <class kind="class">cppmcp::examples::PromptBuilder</class>
    <class kind="class">cppmcp::examples::ResourceBuilder</class>
    <class kind="class">cppmcp::examples::ResourceTemplateBuilder</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::examples</namespace>
    <namespace>cppmcp::examples::detail</namespace>
  </compound>
  <compound kind="file">
    <name>file_resource_provider.hpp</name>
    <path>cppmcp/server/</path>
    <filename>file__resource__provider_8hpp.html</filename>
    <includes id="features_8hpp" name="features.hpp" local="yes" import="no" module="no" objc="no">cppmcp/server/features.hpp</includes>
    <namespace>cppmcp</namespace>
  </compound>
  <compound kind="file">
    <name>http.hpp</name>
    <path>cppmcp/transport/</path>
    <filename>http_8hpp.html</filename>
    <includes id="auth__context_8hpp" name="auth_context.hpp" local="yes" import="no" module="no" objc="no">cppmcp/auth/auth_context.hpp</includes>
    <includes id="scope__authorization_8hpp" name="scope_authorization.hpp" local="yes" import="no" module="no" objc="no">cppmcp/auth/scope_authorization.hpp</includes>
    <includes id="limits_8hpp" name="limits.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/limits.hpp</includes>
    <includes id="observability_8hpp" name="observability.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/observability.hpp</includes>
    <includes id="server_8hpp" name="server.hpp" local="yes" import="no" module="no" objc="no">cppmcp/server.hpp</includes>
    <class kind="struct">cppmcp::transport::SseEvent</class>
    <class kind="class">cppmcp::transport::SseParser</class>
    <class kind="struct">cppmcp::transport::PeerInfo</class>
    <class kind="struct">cppmcp::transport::HttpRequest</class>
    <class kind="class">cppmcp::transport::SseStream</class>
    <class kind="class">cppmcp::transport::IHttpExchange</class>
    <class kind="struct">cppmcp::transport::OAuthResourceOptions</class>
    <class kind="struct">cppmcp::transport::HttpHandlerOptions</class>
    <class kind="struct">cppmcp::transport::HttpTlsOptions</class>
    <class kind="struct">cppmcp::transport::HttpOptions</class>
    <class kind="struct">cppmcp::transport::SubscriptionFilter</class>
    <class kind="struct">cppmcp::transport::LegacyStreamToken</class>
    <class kind="class">cppmcp::transport::SubscriptionLimitError</class>
    <class kind="class">cppmcp::transport::SubscriptionRegistry</class>
    <class kind="class">cppmcp::transport::McpHttpHandler</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::transport</namespace>
  </compound>
  <compound kind="file">
    <name>http_client.hpp</name>
    <path>cppmcp/transport/</path>
    <filename>http__client_8hpp.html</filename>
    <includes id="transport_8hpp" name="transport.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/transport.hpp</includes>
    <includes id="http_8hpp" name="http.hpp" local="yes" import="no" module="no" objc="no">cppmcp/transport/http.hpp</includes>
    <class kind="struct">cppmcp::AuthChallenge</class>
    <class kind="class">cppmcp::IAuthProvider</class>
    <class kind="class">cppmcp::StaticBearerProvider</class>
    <class kind="struct">cppmcp::HttpClientOptions</class>
    <class kind="class">cppmcp::AuthRequired</class>
    <class kind="class">cppmcp::InsufficientScope</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::transport</namespace>
  </compound>
  <compound kind="file">
    <name>http_server.hpp</name>
    <path>cppmcp/transport/</path>
    <filename>http__server_8hpp.html</filename>
    <includes id="transport_8hpp" name="transport.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/transport.hpp</includes>
    <class kind="class">cppmcp::transport::HttpServerHandle</class>
    <class kind="class">cppmcp::transport::AsioExecutor</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::transport</namespace>
  </compound>
  <compound kind="file">
    <name>stdio.hpp</name>
    <path>cppmcp/transport/</path>
    <filename>stdio_8hpp.html</filename>
    <includes id="json__rpc_8hpp" name="json_rpc.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/json_rpc.hpp</includes>
    <includes id="transport_8hpp" name="transport.hpp" local="yes" import="no" module="no" objc="no">cppmcp/core/transport.hpp</includes>
    <class kind="struct">cppmcp::transport::StdioProcessSpec</class>
    <class kind="class">cppmcp::transport::StdioServerTransport</class>
    <class kind="class">cppmcp::transport::StdioClientTransport</class>
    <namespace>cppmcp</namespace>
    <namespace>cppmcp::transport</namespace>
  </compound>
  <compound kind="class">
    <name>cppmcp::apps::AppBridge</name>
    <filename>classcppmcp_1_1apps_1_1AppBridge.html</filename>
    <member kind="function">
      <type></type>
      <name>AppBridge</name>
      <anchorfile>classcppmcp_1_1apps_1_1AppBridge.html</anchorfile>
      <anchor>a493ebbee4ee74be8f26fb982f43e73c0</anchor>
      <arglist>(Client &amp;client, UiLaunch launch, IViewChannel &amp;channel, IHostActions &amp;actions, HostPolicy policy={}, HostContextProvider *context_provider=nullptr, IUiResourceReviewer *reviewer=nullptr)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>~AppBridge</name>
      <anchorfile>classcppmcp_1_1apps_1_1AppBridge.html</anchorfile>
      <anchor>aa41f5deed15a110c13d9be9024180782</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>start</name>
      <anchorfile>classcppmcp_1_1apps_1_1AppBridge.html</anchorfile>
      <anchor>af690b262cbcddf0fd98ede1925724ee1</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>deliver_tool_input</name>
      <anchorfile>classcppmcp_1_1apps_1_1AppBridge.html</anchorfile>
      <anchor>a9feebb8284e2da76673b7460dc785e92</anchor>
      <arglist>(const nlohmann::json &amp;input, bool partial=false)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>deliver_tool_result</name>
      <anchorfile>classcppmcp_1_1apps_1_1AppBridge.html</anchorfile>
      <anchor>abe901eaea7678d711359efe38a3afe23</anchor>
      <arglist>(const nlohmann::json &amp;result)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>deliver_tool_cancelled</name>
      <anchorfile>classcppmcp_1_1apps_1_1AppBridge.html</anchorfile>
      <anchor>a020849eaa40ffea9130cec180490b73d</anchor>
      <arglist>(const nlohmann::json &amp;details)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>push_host_context_changed</name>
      <anchorfile>classcppmcp_1_1apps_1_1AppBridge.html</anchorfile>
      <anchor>a027edcc0f211f182f2d98532bb68a5dd</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>teardown</name>
      <anchorfile>classcppmcp_1_1apps_1_1AppBridge.html</anchorfile>
      <anchor>ae666ffaaee73078f505b5f9a72b1a20f</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>initialized</name>
      <anchorfile>classcppmcp_1_1apps_1_1AppBridge.html</anchorfile>
      <anchor>a75ea5f37aa6f94758eaa8a48d5db1e3d</anchor>
      <arglist>() const noexcept</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::AppBuilder</name>
    <filename>classcppmcp_1_1AppBuilder.html</filename>
    <member kind="function">
      <type></type>
      <name>AppBuilder</name>
      <anchorfile>classcppmcp_1_1AppBuilder.html</anchorfile>
      <anchor>ab224144e5dda90841a4f28c24e1e87b4</anchor>
      <arglist>(cppmcp::Server &amp;server, AppSpec spec)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>~AppBuilder</name>
      <anchorfile>classcppmcp_1_1AppBuilder.html</anchorfile>
      <anchor>af2310bfc017d843c86d25670b5c75748</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>AppBuilder &amp;</type>
      <name>html</name>
      <anchorfile>classcppmcp_1_1AppBuilder.html</anchorfile>
      <anchor>abe551e8c44b94678da244a0df0d9e5f7</anchor>
      <arglist>(std::string value)</arglist>
    </member>
    <member kind="function">
      <type>AppBuilder &amp;</type>
      <name>html_file</name>
      <anchorfile>classcppmcp_1_1AppBuilder.html</anchorfile>
      <anchor>aff6c2cc36f8f9fc87d2d833071a9c14d</anchor>
      <arglist>(std::string path)</arglist>
    </member>
    <member kind="function">
      <type>AppBuilder &amp;</type>
      <name>csp</name>
      <anchorfile>classcppmcp_1_1AppBuilder.html</anchorfile>
      <anchor>abc65b49890181557fbb7a2e46d4d4047</anchor>
      <arglist>(apps::CspPolicy value)</arglist>
    </member>
    <member kind="function">
      <type>AppBuilder &amp;</type>
      <name>permissions</name>
      <anchorfile>classcppmcp_1_1AppBuilder.html</anchorfile>
      <anchor>a3c24ce48a632e879bf513ce74d360cbb</anchor>
      <arglist>(apps::PermissionsPolicy value)</arglist>
    </member>
    <member kind="function">
      <type>AppBuilder &amp;</type>
      <name>domain</name>
      <anchorfile>classcppmcp_1_1AppBuilder.html</anchorfile>
      <anchor>a57194f14b54799c5126f52d2883decd3</anchor>
      <arglist>(std::string value)</arglist>
    </member>
    <member kind="function">
      <type>AppBuilder &amp;</type>
      <name>prefers_border</name>
      <anchorfile>classcppmcp_1_1AppBuilder.html</anchorfile>
      <anchor>a650b9053ade8f95448d1be8ae8f7315c</anchor>
      <arglist>(bool value)</arglist>
    </member>
    <member kind="function">
      <type>AppBuilder &amp;</type>
      <name>title</name>
      <anchorfile>classcppmcp_1_1AppBuilder.html</anchorfile>
      <anchor>a8196bc0327257aa2082e3c819d4acbc9</anchor>
      <arglist>(std::string value)</arglist>
    </member>
    <member kind="function">
      <type>AppBuilder &amp;</type>
      <name>description</name>
      <anchorfile>classcppmcp_1_1AppBuilder.html</anchorfile>
      <anchor>a2c6a9f05cde11df6087dc8bcdadeea4d</anchor>
      <arglist>(std::string value)</arglist>
    </member>
    <member kind="function">
      <type>AppBuilder &amp;</type>
      <name>max_bytes</name>
      <anchorfile>classcppmcp_1_1AppBuilder.html</anchorfile>
      <anchor>a95223bb4b14b416a84c8f19309151694</anchor>
      <arglist>(std::size_t value)</arglist>
    </member>
    <member kind="function">
      <type>AppBuilder &amp;</type>
      <name>requires_scopes</name>
      <anchorfile>classcppmcp_1_1AppBuilder.html</anchorfile>
      <anchor>abe06d95bf3eb8d8367518b26accf563e</anchor>
      <arglist>(auth::ScopeSet scopes)</arglist>
    </member>
    <member kind="function">
      <type>AppBuilder &amp;</type>
      <name>cache_hint</name>
      <anchorfile>classcppmcp_1_1AppBuilder.html</anchorfile>
      <anchor>a4baf064345542f505e8598e4eb1178c0</anchor>
      <arglist>(examples::CacheHint value)</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::AppSpec</name>
    <filename>structcppmcp_1_1AppSpec.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>uri</name>
      <anchorfile>structcppmcp_1_1AppSpec.html</anchorfile>
      <anchor>a859a9b20b7fadb437644387f3ea199f9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>html</name>
      <anchorfile>structcppmcp_1_1AppSpec.html</anchorfile>
      <anchor>ac89447fb8727669cdcde4d2126724e7e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>apps::UiResourceMeta</type>
      <name>ui_meta</name>
      <anchorfile>structcppmcp_1_1AppSpec.html</anchorfile>
      <anchor>a680ee062ced131d938e5c54afb1d0dc5</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>title</name>
      <anchorfile>structcppmcp_1_1AppSpec.html</anchorfile>
      <anchor>a4dbb5c3ff6af8a11e8ba1b7f2a429dc1</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>description</name>
      <anchorfile>structcppmcp_1_1AppSpec.html</anchorfile>
      <anchor>ae110e5cfbd573c53aaa540d410e4eab1</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_bytes</name>
      <anchorfile>structcppmcp_1_1AppSpec.html</anchorfile>
      <anchor>add28395c08bf47871b2cf253ea71e871</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>auth::ScopeSet</type>
      <name>required_scopes</name>
      <anchorfile>structcppmcp_1_1AppSpec.html</anchorfile>
      <anchor>a7bebc2f03eff49958137c9dcab0343f5</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>auth::DynamicScopeRequirements</type>
      <name>dynamic_scope_requirements</name>
      <anchorfile>structcppmcp_1_1AppSpec.html</anchorfile>
      <anchor>af876c01338804741346ce8ffa9d3039b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>examples::CacheHint</type>
      <name>cache_hint</name>
      <anchorfile>structcppmcp_1_1AppSpec.html</anchorfile>
      <anchor>a08bf4fb916c5adfd1b305237607ea250</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::transport::AsioExecutor</name>
    <filename>classcppmcp_1_1transport_1_1AsioExecutor.html</filename>
    <base>cppmcp::core::IExecutor</base>
    <member kind="function">
      <type></type>
      <name>AsioExecutor</name>
      <anchorfile>classcppmcp_1_1transport_1_1AsioExecutor.html</anchorfile>
      <anchor>aa6df2861a176b350f79e326047d5b3fc</anchor>
      <arglist>(std::size_t workers=2)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>~AsioExecutor</name>
      <anchorfile>classcppmcp_1_1transport_1_1AsioExecutor.html</anchorfile>
      <anchor>a81f75e0833cc3ecfb6e17c79de6c554a</anchor>
      <arglist>() override</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>AsioExecutor</name>
      <anchorfile>classcppmcp_1_1transport_1_1AsioExecutor.html</anchorfile>
      <anchor>a39c37b72d1e1c2c34764115998b9515b</anchor>
      <arglist>(const AsioExecutor &amp;)=delete</arglist>
    </member>
    <member kind="function">
      <type>AsioExecutor &amp;</type>
      <name>operator=</name>
      <anchorfile>classcppmcp_1_1transport_1_1AsioExecutor.html</anchorfile>
      <anchor>a195ae3c97b5df0f76f0f13de41ba4114</anchor>
      <arglist>(const AsioExecutor &amp;)=delete</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>post</name>
      <anchorfile>classcppmcp_1_1transport_1_1AsioExecutor.html</anchorfile>
      <anchor>a9660615f6c573b7902de4c926dc681d0</anchor>
      <arglist>(std::function&lt; void()&gt; task) override</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::AuthChallenge</name>
    <filename>structcppmcp_1_1AuthChallenge.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>scheme</name>
      <anchorfile>structcppmcp_1_1AuthChallenge.html</anchorfile>
      <anchor>a46a1179b49be847f3026b110906299c9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::map&lt; std::string, std::string &gt;</type>
      <name>parameters</name>
      <anchorfile>structcppmcp_1_1AuthChallenge.html</anchorfile>
      <anchor>a3ffa509b5f7470b7f43fd2a091f52d4b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>error</name>
      <anchorfile>structcppmcp_1_1AuthChallenge.html</anchorfile>
      <anchor>a1b0d4787f99377ab1d094340d85a3737</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>scope</name>
      <anchorfile>structcppmcp_1_1AuthChallenge.html</anchorfile>
      <anchor>a42f67b40e6f9e880b5b65c1ddb1a3ecd</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>resource_metadata</name>
      <anchorfile>structcppmcp_1_1AuthChallenge.html</anchorfile>
      <anchor>a1f39f56aa77440176c8e7838997bef63</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>error_description</name>
      <anchorfile>structcppmcp_1_1AuthChallenge.html</anchorfile>
      <anchor>a0cd1b9e544220b1448d9b04aa4f0ff76</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>operation</name>
      <anchorfile>structcppmcp_1_1AuthChallenge.html</anchorfile>
      <anchor>a43dc2c64c5a42c67715012178379b2f3</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::auth::AuthContext</name>
    <filename>structcppmcp_1_1auth_1_1AuthContext.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>issuer</name>
      <anchorfile>structcppmcp_1_1auth_1_1AuthContext.html</anchorfile>
      <anchor>a404c24b38d6879632c26260e19111e14</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>subject</name>
      <anchorfile>structcppmcp_1_1auth_1_1AuthContext.html</anchorfile>
      <anchor>a4b7ce0d07aa34c7e9e8baf4e9303580b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>client_id</name>
      <anchorfile>structcppmcp_1_1auth_1_1AuthContext.html</anchorfile>
      <anchor>a3803e87fc397ed933e801161ffb75bac</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::set&lt; std::string &gt;</type>
      <name>scopes</name>
      <anchorfile>structcppmcp_1_1auth_1_1AuthContext.html</anchorfile>
      <anchor>abee18d1bff83648fa7b1ced125d548be</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>audience</name>
      <anchorfile>structcppmcp_1_1auth_1_1AuthContext.html</anchorfile>
      <anchor>a529226caab5f4fb4500d9b8448f08486</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::system_clock::time_point</type>
      <name>expires_at</name>
      <anchorfile>structcppmcp_1_1auth_1_1AuthContext.html</anchorfile>
      <anchor>aa914abbde1dc12b0d4981c4193fe13de</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::system_clock::time_point</type>
      <name>issued_at</name>
      <anchorfile>structcppmcp_1_1auth_1_1AuthContext.html</anchorfile>
      <anchor>a4be19869b152d43537b583ee7d01d9e0</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>token_id</name>
      <anchorfile>structcppmcp_1_1auth_1_1AuthContext.html</anchorfile>
      <anchor>aa79af15fed977657460b70b8d5d45b22</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>claims</name>
      <anchorfile>structcppmcp_1_1auth_1_1AuthContext.html</anchorfile>
      <anchor>a9ce7f4f90c6b354c9427d28966c8f5a3</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::AuthRequired</name>
    <filename>classcppmcp_1_1AuthRequired.html</filename>
    <member kind="function">
      <type></type>
      <name>AuthRequired</name>
      <anchorfile>classcppmcp_1_1AuthRequired.html</anchorfile>
      <anchor>ac88f400b09dace10f22789b9c4787fbd</anchor>
      <arglist>(AuthChallenge challenge)</arglist>
    </member>
    <member kind="function">
      <type>const AuthChallenge &amp;</type>
      <name>challenge</name>
      <anchorfile>classcppmcp_1_1AuthRequired.html</anchorfile>
      <anchor>a8b993d8408183f46aa7c805df3637b95</anchor>
      <arglist>() const noexcept</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::net::BlockedAddress</name>
    <filename>classcppmcp_1_1net_1_1BlockedAddress.html</filename>
  </compound>
  <compound kind="struct">
    <name>cppmcp::examples::CacheHint</name>
    <filename>structcppmcp_1_1examples_1_1CacheHint.html</filename>
    <member kind="variable">
      <type>std::int64_t</type>
      <name>ttl_ms</name>
      <anchorfile>structcppmcp_1_1examples_1_1CacheHint.html</anchorfile>
      <anchor>af22917b739568bb41ef1868921c55f11</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>scope</name>
      <anchorfile>structcppmcp_1_1examples_1_1CacheHint.html</anchorfile>
      <anchor>a2c4e2cef83d0007e20d8eef8debf9728</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::Client::CallToolOptions</name>
    <filename>structcppmcp_1_1Client_1_1CallToolOptions.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>log_level</name>
      <anchorfile>structcppmcp_1_1Client_1_1CallToolOptions.html</anchorfile>
      <anchor>a526647dddfd75406078808cfbb2ef09c</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; void(double, std::optional&lt; double &gt;, std::optional&lt; std::string &gt;)&gt;</type>
      <name>on_progress</name>
      <anchorfile>structcppmcp_1_1Client_1_1CallToolOptions.html</anchorfile>
      <anchor>af6dadd073d71335611b4ed51322fd598</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; void(const std::string &amp;, const std::string &amp;, const nlohmann::json &amp;)&gt;</type>
      <name>on_log</name>
      <anchorfile>structcppmcp_1_1Client_1_1CallToolOptions.html</anchorfile>
      <anchor>aeb2d02b30550c00430a1d2235eb88f8c</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; nlohmann::json(const std::string &amp;, const nlohmann::json &amp;)&gt;</type>
      <name>on_elicit</name>
      <anchorfile>structcppmcp_1_1Client_1_1CallToolOptions.html</anchorfile>
      <anchor>a2d99e7311598f28f93e915a6852822f2</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; nlohmann::json(const std::string &amp;, const nlohmann::json &amp;)&gt;</type>
      <name>on_input</name>
      <anchorfile>structcppmcp_1_1Client_1_1CallToolOptions.html</anchorfile>
      <anchor>af9f152d2e00f275e5710f05af403db9d</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>client_capabilities</name>
      <anchorfile>structcppmcp_1_1Client_1_1CallToolOptions.html</anchorfile>
      <anchor>ada14820156c4eb258ce82430135b40f6</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>allow_url_elicitation</name>
      <anchorfile>structcppmcp_1_1Client_1_1CallToolOptions.html</anchorfile>
      <anchor>afb1900f2dc6276a755be7a02a8eff608</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>enable_tasks</name>
      <anchorfile>structcppmcp_1_1Client_1_1CallToolOptions.html</anchorfile>
      <anchor>a1cc5411739f96f4e6374f25687137cf9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_rounds</name>
      <anchorfile>structcppmcp_1_1Client_1_1CallToolOptions.html</anchorfile>
      <anchor>a2387980f02b0770c94cab5d2f0e3c2ff</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>timeout</name>
      <anchorfile>structcppmcp_1_1Client_1_1CallToolOptions.html</anchorfile>
      <anchor>a31799aa4b15e7e4da4790afa64fa8382</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::Client</name>
    <filename>classcppmcp_1_1Client.html</filename>
    <class kind="struct">cppmcp::Client::CallToolOptions</class>
    <member kind="typedef">
      <type>std::function&lt; nlohmann::json(const std::string &amp;, const nlohmann::json &amp;)&gt;</type>
      <name>ElicitationHandler</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>ae25d6d5a4a11dd136e406645272213ea</anchor>
      <arglist></arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>Client</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a4e392e6e8dcd7f7fe7ca3d28827c47f1</anchor>
      <arglist>(ClientInfo info={&quot;cppmcp-client&quot;, &quot;cppmcp client&quot;, &quot;0.1.0&quot;}, NegotiationPolicy policy=NegotiationPolicy::prefer_modern, ClientOptions options={})</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>~Client</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a129571b09a21921943d1219ad3cad712</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>connect</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a90f580578319612fec750a52ef292bac</anchor>
      <arglist>(std::shared_ptr&lt; cppmcp::core::ITransport &gt; transport)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>connect_http</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>ad71d00daf9a8638ed767639a56a8d291</anchor>
      <arglist>(HttpClientOptions options)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>close</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>acada670da7713084a2c34cb3e3780634</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_elicitation_handler</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a4ef02bb8811ad718d2ca6405ae9db346</anchor>
      <arglist>(ElicitationHandler handler, std::size_t max_rounds=10)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>cancel</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a85d1108cb6b572893aa51b42822bd6d1</anchor>
      <arglist>(const cppmcp::core::RequestId &amp;request_id)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>notify_roots_list_changed</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a9253a3101de645e64300f41d8207c6fc</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>http_mode</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a95a931af65377cd96429da4148ce9f57</anchor>
      <arglist>() const</arglist>
    </member>
    <member kind="function">
      <type>std::shared_ptr&lt; transport::ListenHandle &gt;</type>
      <name>listen</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>aee3457df0cf3c2562366238e012c1287</anchor>
      <arglist>(nlohmann::json filter, std::function&lt; void(const core::Notification &amp;)&gt; callback, transport::ListenCallbacks callbacks={}, transport::ListenOptions options={})</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>subscribe_resource</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a2373295af14ce474aff7f0a7578b5404</anchor>
      <arglist>(std::string uri, std::function&lt; void(const core::Notification &amp;)&gt; callback)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>unsubscribe_resource</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a393f2b10d4b3ffe0108fb4f738996403</anchor>
      <arglist>(std::string_view uri)</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>discover</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a43cfeab723ecaf34a1a77f4467bd0d61</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>list_tools</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a0d367439e1ae866e6a11dfd64bd9354b</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>list_prompts</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a00cbb67b65324c4cec4577815a732ba3</anchor>
      <arglist>(std::optional&lt; std::string &gt; cursor=std::nullopt)</arglist>
    </member>
    <member kind="function">
      <type>std::vector&lt; nlohmann::json &gt;</type>
      <name>list_all_prompts</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>ad27a7ef647c02f9b6b62ea189b0aecd8</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>get_prompt</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a515fdc574baa3eb4a885f1cbe69aa34d</anchor>
      <arglist>(const std::string &amp;name, const nlohmann::json &amp;arguments=nlohmann::json::object())</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>list_resources</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a0999db1da83bb229ae71e3b7c3427122</anchor>
      <arglist>(std::optional&lt; std::string &gt; cursor=std::nullopt)</arglist>
    </member>
    <member kind="function">
      <type>std::vector&lt; nlohmann::json &gt;</type>
      <name>list_all_resources</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a565325d2679c97dde26036275e6435be</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>list_resource_templates</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a9fce733b8952a66fedf91dc113910273</anchor>
      <arglist>(std::optional&lt; std::string &gt; cursor=std::nullopt)</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>read_resource</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>ae46b2eba869a745fc6984669ed8674fe</anchor>
      <arglist>(const std::string &amp;uri)</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>complete</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>adb9a5ba1d4885f446a862ba939e8d9d0</anchor>
      <arglist>(const nlohmann::json &amp;params)</arglist>
    </member>
    <member kind="function">
      <type>ClientCache &amp;</type>
      <name>cache</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>ad38f902a8a0e540203091bb9d20b5338</anchor>
      <arglist>() noexcept</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>call_tool</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a229b781fc61dc09a821bb6076006acd5</anchor>
      <arglist>(const std::string &amp;name, const nlohmann::json &amp;args=nlohmann::json::object())</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>call_tool</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a3ba097692dc64b72a6ada740eec3a5fc</anchor>
      <arglist>(const std::string &amp;name, const nlohmann::json &amp;args, CallToolOptions options)</arglist>
    </member>
    <member kind="function">
      <type>ToolOutcome</type>
      <name>call_tool_outcome</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>abf5493dd766a69b7395cbcdd262fa119</anchor>
      <arglist>(const std::string &amp;name, const nlohmann::json &amp;args, CallToolOptions options)</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>call_tool_and_wait</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>aa09b9b3324fc90404fe364485b8a0069</anchor>
      <arglist>(const std::string &amp;name, const nlohmann::json &amp;args, CallToolOptions options, std::chrono::milliseconds timeout=std::chrono::minutes(5))</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>ping</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>afe43499150c2559e4a0b08ead2df6cc4</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; apps::UiLaunch &gt;</type>
      <name>resolve_ui</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>afd63cd5ad29e1a56f347c584bb50fbc9</anchor>
      <arglist>(const std::string &amp;tool_name, std::size_t max_resource_bytes=8 *1024 *1024)</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>call_tool_ui</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>a370fa364dea5e82aff2e9818c78d2531</anchor>
      <arglist>(const std::string &amp;name, const nlohmann::json &amp;args, std::optional&lt; apps::UiLaunch &gt; *launch=nullptr)</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>call_tool_ui</name>
      <anchorfile>classcppmcp_1_1Client.html</anchorfile>
      <anchor>ad6ffb92eebe2fec8c14b4885fb51b82d</anchor>
      <arglist>(const std::string &amp;name, const nlohmann::json &amp;args, std::optional&lt; apps::UiLaunch &gt; *launch, CallToolOptions options)</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::ClientCache</name>
    <filename>classcppmcp_1_1ClientCache.html</filename>
    <member kind="function">
      <type></type>
      <name>ClientCache</name>
      <anchorfile>classcppmcp_1_1ClientCache.html</anchorfile>
      <anchor>adfb5842481b0e3a8a0b0cc236cc105a4</anchor>
      <arglist>(std::size_t max_entries=256)</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; nlohmann::json &gt;</type>
      <name>get</name>
      <anchorfile>classcppmcp_1_1ClientCache.html</anchorfile>
      <anchor>aee881d7ad9e391aa13648cc6aa7b9d74</anchor>
      <arglist>(std::string_view key)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>put</name>
      <anchorfile>classcppmcp_1_1ClientCache.html</anchorfile>
      <anchor>a0f6a2d4f9ad1857b1ca0466ca7c86a83</anchor>
      <arglist>(std::string key, nlohmann::json value, std::chrono::milliseconds ttl)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>erase</name>
      <anchorfile>classcppmcp_1_1ClientCache.html</anchorfile>
      <anchor>a89357073f8dba515b2b6558a5b007f52</anchor>
      <arglist>(std::string_view key)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>clear</name>
      <anchorfile>classcppmcp_1_1ClientCache.html</anchorfile>
      <anchor>ac3a328c0a7527bdeb2d1cd20537c8f55</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>std::size_t</type>
      <name>size</name>
      <anchorfile>classcppmcp_1_1ClientCache.html</anchorfile>
      <anchor>ae085893f2da78077a768eea437f7089e</anchor>
      <arglist>() const</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::ClientInfo</name>
    <filename>structcppmcp_1_1ClientInfo.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>name</name>
      <anchorfile>structcppmcp_1_1ClientInfo.html</anchorfile>
      <anchor>a1797f86628141d15619a5f645d64836a</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>title</name>
      <anchorfile>structcppmcp_1_1ClientInfo.html</anchorfile>
      <anchor>a13f9e072a947b087b7eb5532764a71ef</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>version</name>
      <anchorfile>structcppmcp_1_1ClientInfo.html</anchorfile>
      <anchor>ae102678f61551a5ec3bbc48b81a02b6f</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::ClientOptions</name>
    <filename>structcppmcp_1_1ClientOptions.html</filename>
    <member kind="variable">
      <type>bool</type>
      <name>enable_tasks</name>
      <anchorfile>structcppmcp_1_1ClientOptions.html</anchorfile>
      <anchor>af912bbfa4b57cbfa1ccb736f9de74f59</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>SamplingHandler</type>
      <name>sampling_handler</name>
      <anchorfile>structcppmcp_1_1ClientOptions.html</anchorfile>
      <anchor>aebd93b99e0b96195a96987fcf3400509</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::shared_ptr&lt; ISamplingApprover &gt;</type>
      <name>sampling_approver</name>
      <anchorfile>structcppmcp_1_1ClientOptions.html</anchorfile>
      <anchor>a76326e5c88d3ac69d45ba8d48020a06f</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>sampling_tools</name>
      <anchorfile>structcppmcp_1_1ClientOptions.html</anchorfile>
      <anchor>af594c4187f9c5c3c4233fa37e02732dc</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>SamplingLimits</type>
      <name>sampling_limits</name>
      <anchorfile>structcppmcp_1_1ClientOptions.html</anchorfile>
      <anchor>a202cff0bdc2ef6068fe58aedf75511c8</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>RootsProvider</type>
      <name>roots_provider</name>
      <anchorfile>structcppmcp_1_1ClientOptions.html</anchorfile>
      <anchor>a2cf9cf0fa01a8be05f68487b10e27430</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::client::ClientRegistrationStore</name>
    <filename>classcppmcp_1_1client_1_1ClientRegistrationStore.html</filename>
    <member kind="function">
      <type>void</type>
      <name>put</name>
      <anchorfile>classcppmcp_1_1client_1_1ClientRegistrationStore.html</anchorfile>
      <anchor>af55fc471db62d6ca04153f714a85d9ae</anchor>
      <arglist>(std::string issuer, OAuthClientRegistration registration)</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; OAuthClientRegistration &gt;</type>
      <name>get</name>
      <anchorfile>classcppmcp_1_1client_1_1ClientRegistrationStore.html</anchorfile>
      <anchor>a3d5694af9bfc564d5763fb11f1849e1e</anchor>
      <arglist>(std::string_view issuer) const</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::core::Connection</name>
    <filename>classcppmcp_1_1core_1_1Connection.html</filename>
    <member kind="function">
      <type></type>
      <name>Connection</name>
      <anchorfile>classcppmcp_1_1core_1_1Connection.html</anchorfile>
      <anchor>a1c73ff74cc1a8f946f1038f208a00288</anchor>
      <arglist>(std::shared_ptr&lt; ITransport &gt; transport, std::shared_ptr&lt; IExecutor &gt; executor=std::make_shared&lt; ThreadPoolExecutor &gt;(2))</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>~Connection</name>
      <anchorfile>classcppmcp_1_1core_1_1Connection.html</anchorfile>
      <anchor>ad57e8ec4b3cd02f1bd8085b09c79079c</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>Connection</name>
      <anchorfile>classcppmcp_1_1core_1_1Connection.html</anchorfile>
      <anchor>a7736b83490d2d9becf92cb49db3394ce</anchor>
      <arglist>(const Connection &amp;)=delete</arglist>
    </member>
    <member kind="function">
      <type>Connection &amp;</type>
      <name>operator=</name>
      <anchorfile>classcppmcp_1_1core_1_1Connection.html</anchorfile>
      <anchor>a6e7b73d093fc3e87ad22aaa9bca4b987</anchor>
      <arglist>(const Connection &amp;)=delete</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_request_handler</name>
      <anchorfile>classcppmcp_1_1core_1_1Connection.html</anchorfile>
      <anchor>ad67df511c063339b001668f3022fed37</anchor>
      <arglist>(std::function&lt; void(const Request &amp;)&gt; handler)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_notification_handler</name>
      <anchorfile>classcppmcp_1_1core_1_1Connection.html</anchorfile>
      <anchor>a02f1406a1a6dcb7eee989fb8e7e2e771</anchor>
      <arglist>(std::function&lt; void(const Notification &amp;)&gt; handler)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_result_handler</name>
      <anchorfile>classcppmcp_1_1core_1_1Connection.html</anchorfile>
      <anchor>a2b134e20ae0a624a9abccf6b0872b192</anchor>
      <arglist>(std::function&lt; void(const ResultResponse &amp;)&gt; handler)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_error_handler</name>
      <anchorfile>classcppmcp_1_1core_1_1Connection.html</anchorfile>
      <anchor>ab3cba09b16bb65055496869170119042</anchor>
      <arglist>(std::function&lt; void(const ErrorResponse &amp;)&gt; handler)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>start</name>
      <anchorfile>classcppmcp_1_1core_1_1Connection.html</anchorfile>
      <anchor>af131533ce2c78506f43ae65f1d42a82c</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>close</name>
      <anchorfile>classcppmcp_1_1core_1_1Connection.html</anchorfile>
      <anchor>a66df7251c249e8d0302dd4d2341f0120</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>std::future&lt; Json &gt;</type>
      <name>send_request</name>
      <anchorfile>classcppmcp_1_1core_1_1Connection.html</anchorfile>
      <anchor>a4f6af3963c142dc494ecd9c9cefa23a2</anchor>
      <arglist>(std::string method, Json params=Json::object(), std::chrono::milliseconds timeout=std::chrono::milliseconds{5000})</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>send_notification</name>
      <anchorfile>classcppmcp_1_1core_1_1Connection.html</anchorfile>
      <anchor>a3f42e3d59773f65802d0d47e1d170b71</anchor>
      <arglist>(std::string method, Json params=Json::object())</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>cancel</name>
      <anchorfile>classcppmcp_1_1core_1_1Connection.html</anchorfile>
      <anchor>a7334ed109fe174623a47ddaa33ea7c6f</anchor>
      <arglist>(const RequestId &amp;request_id)</arglist>
    </member>
    <member kind="function">
      <type>std::int64_t</type>
      <name>next_request_id</name>
      <anchorfile>classcppmcp_1_1core_1_1Connection.html</anchorfile>
      <anchor>aa89e6003dea875af55b774a8832d1750</anchor>
      <arglist>()</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::client::CredentialManagerTokenStore</name>
    <filename>classcppmcp_1_1client_1_1CredentialManagerTokenStore.html</filename>
    <base>cppmcp::client::ITokenStore</base>
    <member kind="function">
      <type></type>
      <name>CredentialManagerTokenStore</name>
      <anchorfile>classcppmcp_1_1client_1_1CredentialManagerTokenStore.html</anchorfile>
      <anchor>ab54cdd76bfdb9abf011861bb699ced31</anchor>
      <arglist>(std::string service=&quot;cppmcp&quot;)</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; OAuthToken &gt;</type>
      <name>get</name>
      <anchorfile>classcppmcp_1_1client_1_1CredentialManagerTokenStore.html</anchorfile>
      <anchor>abd181589b2055a8a764d55beec61cd1a</anchor>
      <arglist>(const OAuthTokenKey &amp;key) const override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>put</name>
      <anchorfile>classcppmcp_1_1client_1_1CredentialManagerTokenStore.html</anchorfile>
      <anchor>a1f87d52f7fdad954fb32d7f8bcc55dd2</anchor>
      <arglist>(const OAuthTokenKey &amp;key, const OAuthToken &amp;token) override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>erase</name>
      <anchorfile>classcppmcp_1_1client_1_1CredentialManagerTokenStore.html</anchorfile>
      <anchor>a3eb8e3c12bc25868a369da5cba18bd8a</anchor>
      <arglist>(const OAuthTokenKey &amp;key) override</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; OAuthClientRegistration &gt;</type>
      <name>get_registration</name>
      <anchorfile>classcppmcp_1_1client_1_1CredentialManagerTokenStore.html</anchorfile>
      <anchor>ae5b18fd34777e018fd42481a6649d0db</anchor>
      <arglist>(std::string_view issuer) const override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>put_registration</name>
      <anchorfile>classcppmcp_1_1client_1_1CredentialManagerTokenStore.html</anchorfile>
      <anchor>a383135d317b790bb4feb7aed181986b6</anchor>
      <arglist>(std::string issuer, OAuthClientRegistration registration) override</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::apps::CspPolicy</name>
    <filename>structcppmcp_1_1apps_1_1CspPolicy.html</filename>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>connect_domains</name>
      <anchorfile>structcppmcp_1_1apps_1_1CspPolicy.html</anchorfile>
      <anchor>a02525ee019636eeacdedda74978a4310</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>resource_domains</name>
      <anchorfile>structcppmcp_1_1apps_1_1CspPolicy.html</anchorfile>
      <anchor>a9cc0d8763e3f01ea62cc8f51d5e77152</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>frame_domains</name>
      <anchorfile>structcppmcp_1_1apps_1_1CspPolicy.html</anchorfile>
      <anchor>a8f8c99d5cb7b327588d1c6496dde5e99</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>base_uri_domains</name>
      <anchorfile>structcppmcp_1_1apps_1_1CspPolicy.html</anchorfile>
      <anchor>a0f923d70379c8d23ee0e9909d9a61db2</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::core::ErrorResponse</name>
    <filename>structcppmcp_1_1core_1_1ErrorResponse.html</filename>
    <member kind="variable">
      <type>std::optional&lt; RequestId &gt;</type>
      <name>id</name>
      <anchorfile>structcppmcp_1_1core_1_1ErrorResponse.html</anchorfile>
      <anchor>a0e63f0bf760eb078d56a925dc01a5527</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>RpcError</type>
      <name>error</name>
      <anchorfile>structcppmcp_1_1core_1_1ErrorResponse.html</anchorfile>
      <anchor>a30e6624dc4e76f328b214a87565be477</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::auth::ExchangedToken</name>
    <filename>structcppmcp_1_1auth_1_1ExchangedToken.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>access_token</name>
      <anchorfile>structcppmcp_1_1auth_1_1ExchangedToken.html</anchorfile>
      <anchor>a48737f3f6331b1da417ba5a2ef5e44c7</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>token_type</name>
      <anchorfile>structcppmcp_1_1auth_1_1ExchangedToken.html</anchorfile>
      <anchor>aff1a5f225a0be47da5487b68498f7cc9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>resource</name>
      <anchorfile>structcppmcp_1_1auth_1_1ExchangedToken.html</anchorfile>
      <anchor>a5faa85f1ed24f5b3bcb3fb2a897896cf</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::set&lt; std::string &gt;</type>
      <name>scopes</name>
      <anchorfile>structcppmcp_1_1auth_1_1ExchangedToken.html</anchorfile>
      <anchor>a5838783747f633d81c082e8b14679382</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::system_clock::time_point</type>
      <name>expires_at</name>
      <anchorfile>structcppmcp_1_1auth_1_1ExchangedToken.html</anchorfile>
      <anchor>a070cb394d73861c06b805d2a9db88681</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::examples::FeatureOptions</name>
    <filename>structcppmcp_1_1examples_1_1FeatureOptions.html</filename>
    <member kind="variable">
      <type>std::size_t</type>
      <name>page_size</name>
      <anchorfile>structcppmcp_1_1examples_1_1FeatureOptions.html</anchorfile>
      <anchor>a2de4bb2902b153a31df5844f2c8b16ae</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>CacheHint</type>
      <name>default_cache_hint</name>
      <anchorfile>structcppmcp_1_1examples_1_1FeatureOptions.html</anchorfile>
      <anchor>acfe3f0ec16d7b51ed53ca0edaf982444</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>resource_root</name>
      <anchorfile>structcppmcp_1_1examples_1_1FeatureOptions.html</anchorfile>
      <anchor>a653574d1dd2246a47a8a566bf3013f6e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_resource_bytes</name>
      <anchorfile>structcppmcp_1_1examples_1_1FeatureOptions.html</anchorfile>
      <anchor>a4ff9dff23512c0e6bc21face3ea7c374</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_tasks</name>
      <anchorfile>structcppmcp_1_1examples_1_1FeatureOptions.html</anchorfile>
      <anchor>a65fa44b859da8c8792071029b18a16bb</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::int64_t</type>
      <name>default_task_ttl_ms</name>
      <anchorfile>structcppmcp_1_1examples_1_1FeatureOptions.html</anchorfile>
      <anchor>a04cd5d9a6dc8674e3d52358590551793</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::int64_t</type>
      <name>max_task_ttl_ms</name>
      <anchorfile>structcppmcp_1_1examples_1_1FeatureOptions.html</anchorfile>
      <anchor>aab05c4f65de13e740de1ffcb9d37cae9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::int64_t</type>
      <name>task_poll_interval_ms</name>
      <anchorfile>structcppmcp_1_1examples_1_1FeatureOptions.html</anchorfile>
      <anchor>a8c10e8a2886634557f0f5139df3f6505</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>task_result_wait</name>
      <anchorfile>structcppmcp_1_1examples_1_1FeatureOptions.html</anchorfile>
      <anchor>a5175976a31f7c5e29c35831a3e4acf35</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::examples::FeatureRegistry</name>
    <filename>classcppmcp_1_1examples_1_1FeatureRegistry.html</filename>
    <member kind="typedef">
      <type>std::function&lt; core::Message(const core::Request &amp;, std::stop_token)&gt;</type>
      <name>ToolExecutor</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a6e9d3cce034f461d2d995c4618b3eed4</anchor>
      <arglist></arglist>
    </member>
    <member kind="typedef">
      <type>std::function&lt; void(const std::string &amp;method, const Json &amp;params)&gt;</type>
      <name>Notifier</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>af0f71be99188c8ebe6774adf6b998122</anchor>
      <arglist></arglist>
    </member>
    <member kind="typedef">
      <type>std::function&lt; void(const std::string &amp;resource_kind)&gt;</type>
      <name>ListChangedNotifier</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>ae50750db923c99fc1e1ee87a436f4a45</anchor>
      <arglist></arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>FeatureRegistry</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a53b4004b274a87f582cea5020d9c1be8</anchor>
      <arglist>(FeatureOptions options={})</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>~FeatureRegistry</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a257afe541867e483a08760e896891752</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>FeatureRegistry</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a63b1c5a37832358404cf13477ef8fe89</anchor>
      <arglist>(const FeatureRegistry &amp;)=delete</arglist>
    </member>
    <member kind="function">
      <type>FeatureRegistry &amp;</type>
      <name>operator=</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>aafc2a90dd3573c3e1e4be703b8748648</anchor>
      <arglist>(const FeatureRegistry &amp;)=delete</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>configure</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>acd1e8a91ac35f2da9bcdd19479e72c3e</anchor>
      <arglist>(FeatureOptions options)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>add_prompt</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a6dde91bac3dd21c2281d4ac96d42946c</anchor>
      <arglist>(PromptDefinition prompt)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>add_resource</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a28ff67b51fa86d2808ee4765350f5130</anchor>
      <arglist>(ResourceDefinition resource)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>add_resource_template</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a4e2b1d16701c3b3971ad2d15c63a6ec7</anchor>
      <arglist>(ResourceTemplateDefinition tmpl)</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>remove_prompt</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a1e5518a5b27f91e2385dfefa4aa040ff</anchor>
      <arglist>(std::string_view name)</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>remove_resource</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a449d6e7de261fa71da1e94c6ec121b5c</anchor>
      <arglist>(std::string_view uri)</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>remove_resource_template</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a4b917e6a42b905af8d65c513a9c32dc0</anchor>
      <arglist>(std::string_view uri_template)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>add_file_resource_template</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a781c2f5a3f1bad69dc9df797bea1f64c</anchor>
      <arglist>(auth::ScopeSet required_scopes={})</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>add_prompt_completion</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a36a56aaf05a20258f812fada65b6eeac</anchor>
      <arglist>(std::string prompt, std::string argument, CompletionFn fn)</arglist>
    </member>
    <member kind="function">
      <type>auth::ScopeSet</type>
      <name>required_prompt_scopes</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a9237a98ea7e875b3d815895cd7808e14</anchor>
      <arglist>(std::string_view name, const auth::RequestView &amp;request) const</arglist>
    </member>
    <member kind="function">
      <type>auth::ScopeSet</type>
      <name>required_resource_scopes</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>af6b85abae73c60263a8236cb1fdb7e53</anchor>
      <arglist>(std::string_view uri, const auth::RequestView &amp;request) const</arglist>
    </member>
    <member kind="function">
      <type>std::vector&lt; std::pair&lt; std::string, auth::ScopeSet &gt; &gt;</type>
      <name>prompt_listing_scope_requirements</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a948ac13f9ec4ec8b802c693ecf0698d6</anchor>
      <arglist>() const</arglist>
    </member>
    <member kind="function">
      <type>std::vector&lt; std::pair&lt; std::string, auth::ScopeSet &gt; &gt;</type>
      <name>resource_listing_scope_requirements</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>ab67bb1518180a38ab008d86c3af7912b</anchor>
      <arglist>() const</arglist>
    </member>
    <member kind="function">
      <type>std::vector&lt; std::pair&lt; std::string, auth::ScopeSet &gt; &gt;</type>
      <name>template_listing_scope_requirements</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a2099d71e221fcb38c8f91f116cbe00eb</anchor>
      <arglist>() const</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>add_resource_completion</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a79e15bf58ee71c2b420bd51d0c0dca1c</anchor>
      <arglist>(std::string uri_template, std::string variable, CompletionFn fn)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_tool_executor</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>ab4e1b1cabb1eca00b7c7a0d1d0e597b4</anchor>
      <arglist>(ToolExecutor executor)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_notifier</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a643bd103c8141a5770ba2ffa22bb8f37</anchor>
      <arglist>(Notifier notifier)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_list_changed_notifier</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>ad3bc5b305b37dccf2dd43255e1c20191</anchor>
      <arglist>(ListChangedNotifier notifier)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>shutdown</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a8070f517098dce6492e2daa67bd65840</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>augment_discover</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a7f033cd4daa3d9914e464b203cc3a446</anchor>
      <arglist>(Json &amp;result) const</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>resource_updated</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>a8f9d0e7cc15916b9c69fde56eb6021b6</anchor>
      <arglist>(const std::string &amp;uri)</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; core::Message &gt;</type>
      <name>try_handle</name>
      <anchorfile>classcppmcp_1_1examples_1_1FeatureRegistry.html</anchorfile>
      <anchor>aca535b26e75da92f34760ccb0f41de2a</anchor>
      <arglist>(const core::Request &amp;request, ToolContext *context=nullptr)</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::examples::FileResourceProvider</name>
    <filename>classcppmcp_1_1examples_1_1FileResourceProvider.html</filename>
    <member kind="function">
      <type></type>
      <name>FileResourceProvider</name>
      <anchorfile>classcppmcp_1_1examples_1_1FileResourceProvider.html</anchorfile>
      <anchor>a3b7d66a96a171bd3e2b7c205d95f569d</anchor>
      <arglist>(std::string root, std::size_t max_bytes, bool allow_unsafe_windows_sandbox=false)</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; ResourceContent &gt;</type>
      <name>read</name>
      <anchorfile>classcppmcp_1_1examples_1_1FileResourceProvider.html</anchorfile>
      <anchor>ab3fa0c2cb5e16529006728c96724dc05</anchor>
      <arglist>(std::string path) const</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::client::FileTokenStore</name>
    <filename>classcppmcp_1_1client_1_1FileTokenStore.html</filename>
    <base>cppmcp::client::ITokenStore</base>
    <member kind="function">
      <type></type>
      <name>FileTokenStore</name>
      <anchorfile>classcppmcp_1_1client_1_1FileTokenStore.html</anchorfile>
      <anchor>a8ec301765a7c93de17b99d020814e128</anchor>
      <arglist>(std::string path, std::string encryption_key_env={})</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; OAuthToken &gt;</type>
      <name>get</name>
      <anchorfile>classcppmcp_1_1client_1_1FileTokenStore.html</anchorfile>
      <anchor>a4ffd3ea34af58fa8b684661f8250c816</anchor>
      <arglist>(const OAuthTokenKey &amp;key) const override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>put</name>
      <anchorfile>classcppmcp_1_1client_1_1FileTokenStore.html</anchorfile>
      <anchor>a85cf4fe40a623a3cc997cdeeff47d189</anchor>
      <arglist>(const OAuthTokenKey &amp;key, const OAuthToken &amp;token) override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>erase</name>
      <anchorfile>classcppmcp_1_1client_1_1FileTokenStore.html</anchorfile>
      <anchor>addbcfc56c693e10fc578f32df15cb65c</anchor>
      <arglist>(const OAuthTokenKey &amp;key) override</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; OAuthClientRegistration &gt;</type>
      <name>get_registration</name>
      <anchorfile>classcppmcp_1_1client_1_1FileTokenStore.html</anchorfile>
      <anchor>a8473e71700ee44b407d242e729aa65c1</anchor>
      <arglist>(std::string_view issuer) const override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>put_registration</name>
      <anchorfile>classcppmcp_1_1client_1_1FileTokenStore.html</anchorfile>
      <anchor>ac7e17d753b798fbb3571ac6c12912111</anchor>
      <arglist>(std::string issuer, OAuthClientRegistration registration) override</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::HeaderParamDefinition</name>
    <filename>structcppmcp_1_1HeaderParamDefinition.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>name</name>
      <anchorfile>structcppmcp_1_1HeaderParamDefinition.html</anchorfile>
      <anchor>a82bc63147ccc9fd617379e1bf3104e8e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>required</name>
      <anchorfile>structcppmcp_1_1HeaderParamDefinition.html</anchorfile>
      <anchor>aa7030f74f3b83ec4f9e1691bc7a937cb</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>type</name>
      <anchorfile>structcppmcp_1_1HeaderParamDefinition.html</anchorfile>
      <anchor>a7f6cc26e7d10a42344c719e7ed69ea79</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::core::HmacRequestStateCodec</name>
    <filename>classcppmcp_1_1core_1_1HmacRequestStateCodec.html</filename>
    <base>cppmcp::core::IRequestStateCodec</base>
    <member kind="typedef">
      <type>std::function&lt; std::chrono::system_clock::time_point()&gt;</type>
      <name>Clock</name>
      <anchorfile>classcppmcp_1_1core_1_1HmacRequestStateCodec.html</anchorfile>
      <anchor>a2e09a1fd2d62a2b0851a8182f2c9bc1f</anchor>
      <arglist></arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>HmacRequestStateCodec</name>
      <anchorfile>classcppmcp_1_1core_1_1HmacRequestStateCodec.html</anchorfile>
      <anchor>a00a6be41115e15e4f35bdcc53114caf5</anchor>
      <arglist>(std::vector&lt; RequestStateKey &gt; keys, std::chrono::seconds ttl=std::chrono::minutes(10), std::size_t max_token_bytes=8192, Clock clock={})</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>issue</name>
      <anchorfile>classcppmcp_1_1core_1_1HmacRequestStateCodec.html</anchorfile>
      <anchor>a8dc11165a8315c51223b43974720fb87</anchor>
      <arglist>(const RequestStateBinding &amp;binding) const override</arglist>
    </member>
    <member kind="function">
      <type>RequestStateClaims</type>
      <name>verify</name>
      <anchorfile>classcppmcp_1_1core_1_1HmacRequestStateCodec.html</anchorfile>
      <anchor>acd3a6c31b136c40f301d14514aa5d55f</anchor>
      <arglist>(std::string_view token, const RequestStateBinding &amp;expected) const override</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::apps::HostContext</name>
    <filename>structcppmcp_1_1apps_1_1HostContext.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>theme</name>
      <anchorfile>structcppmcp_1_1apps_1_1HostContext.html</anchorfile>
      <anchor>abd1d3cf46f02ebcb02a8b87e6c3a83d7</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>locale</name>
      <anchorfile>structcppmcp_1_1apps_1_1HostContext.html</anchorfile>
      <anchor>acb2fbed6e28e84f42460664a040489d2</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>time_zone</name>
      <anchorfile>structcppmcp_1_1apps_1_1HostContext.html</anchorfile>
      <anchor>a1ae2422d927fcfa91be3f0ae1ad61977</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>display_mode</name>
      <anchorfile>structcppmcp_1_1apps_1_1HostContext.html</anchorfile>
      <anchor>a5db57bd154724cdca4156a2afdf528b9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>available_display_modes</name>
      <anchorfile>structcppmcp_1_1apps_1_1HostContext.html</anchorfile>
      <anchor>a98162a56b9e1adc0033a93a42f0c6757</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>container_dimensions</name>
      <anchorfile>structcppmcp_1_1apps_1_1HostContext.html</anchorfile>
      <anchor>a57535e8ca205eca6cddfa8be3f33aeaa</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>platform</name>
      <anchorfile>structcppmcp_1_1apps_1_1HostContext.html</anchorfile>
      <anchor>ab04f16d7277e1478a16ddb3581425711</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>css_variables</name>
      <anchorfile>structcppmcp_1_1apps_1_1HostContext.html</anchorfile>
      <anchor>a09289a0a822e843e33491423bd760b17</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::apps::HostContextProvider</name>
    <filename>classcppmcp_1_1apps_1_1HostContextProvider.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~HostContextProvider</name>
      <anchorfile>classcppmcp_1_1apps_1_1HostContextProvider.html</anchorfile>
      <anchor>aa6ba2f3d94ff6a0ffb3e5713cfa816df</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual HostContext</type>
      <name>context</name>
      <anchorfile>classcppmcp_1_1apps_1_1HostContextProvider.html</anchorfile>
      <anchor>a2e41721d5fc106fdd1029db2cc1377c8</anchor>
      <arglist>()=0</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::apps::HostPolicy</name>
    <filename>structcppmcp_1_1apps_1_1HostPolicy.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>extra_csp</name>
      <anchorfile>structcppmcp_1_1apps_1_1HostPolicy.html</anchorfile>
      <anchor>a078b7ce4a10865165948838a06497629</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_message_bytes</name>
      <anchorfile>structcppmcp_1_1apps_1_1HostPolicy.html</anchorfile>
      <anchor>a5ded84d44f66cb6135d81fd3deded24a</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>message_rate_limit</name>
      <anchorfile>structcppmcp_1_1apps_1_1HostPolicy.html</anchorfile>
      <anchor>a00ec688cec38097139a393c3d3466104</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>message_rate_window</name>
      <anchorfile>structcppmcp_1_1apps_1_1HostPolicy.html</anchorfile>
      <anchor>ac15c0f240c6c3adfabca4be0039cf4f8</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>teardown_timeout</name>
      <anchorfile>structcppmcp_1_1apps_1_1HostPolicy.html</anchorfile>
      <anchor>a6ecf7f5e8ddf28a32e7a431f294f13b1</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>resource_allow_list</name>
      <anchorfile>structcppmcp_1_1apps_1_1HostPolicy.html</anchorfile>
      <anchor>a9b6735b04c060259b4f5a83c3d77c865</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::HttpClientOptions</name>
    <filename>structcppmcp_1_1HttpClientOptions.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>url</name>
      <anchorfile>structcppmcp_1_1HttpClientOptions.html</anchorfile>
      <anchor>ac92849c38edf7dbbd378b72a879146ab</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>client_capabilities</name>
      <anchorfile>structcppmcp_1_1HttpClientOptions.html</anchorfile>
      <anchor>ae6042e4bf34e2b0ccca950a2bf2ac1c7</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>NegotiationPolicy</type>
      <name>policy</name>
      <anchorfile>structcppmcp_1_1HttpClientOptions.html</anchorfile>
      <anchor>a3b8b847bba625a000bd7e323164890bc</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>connect_timeout</name>
      <anchorfile>structcppmcp_1_1HttpClientOptions.html</anchorfile>
      <anchor>a803a56b59913507e12d2154d35c51e31</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>request_timeout</name>
      <anchorfile>structcppmcp_1_1HttpClientOptions.html</anchorfile>
      <anchor>a9975a5cc9ad8d844fa035e268d7c2560</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_response_bytes</name>
      <anchorfile>structcppmcp_1_1HttpClientOptions.html</anchorfile>
      <anchor>a66aa7c509e251a92e76bae1fe0d29d51</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>ca_file</name>
      <anchorfile>structcppmcp_1_1HttpClientOptions.html</anchorfile>
      <anchor>a052bbae846f8ff1f499cee8e1d1f6c54</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>dangerous_disable_verification</name>
      <anchorfile>structcppmcp_1_1HttpClientOptions.html</anchorfile>
      <anchor>a19870e0abc0eb4b6272c7848cdf941a1</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::shared_ptr&lt; IAuthProvider &gt;</type>
      <name>auth_provider</name>
      <anchorfile>structcppmcp_1_1HttpClientOptions.html</anchorfile>
      <anchor>a8f61711f010606d9fd125c44027ef2d6</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::transport::HttpHandlerOptions</name>
    <filename>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>path</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a8fa2ae26f66db2217e8b5da071c1cbc4</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>legacy_sse_enabled</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a56d0d5b2bd6e19b0956ef0a40e7a8013</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>legacy_sse_only</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>ad728b9f76f3b5829eee6a1b9dc0aa56f</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>legacy_sse_path</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>ab6199467c2fed89b207b93b09fd07b23</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>legacy_messages_path</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a5c4937cf5a3a25b53bc1d72e4cea2b7e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>legacy_sse_endpoint_origin</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>abc6ae01053d62f68a3e991b0e3455bae</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>legacy_sse_idle_timeout</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a61ccda074d583c81bfb83af93040fdd4</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>legacy_sse_absolute_timeout</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>aa77a328119e2c42d3c7c6a06a71be0d8</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>legacy_sse_max_sessions</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a4e4c59cbeaa3f7ca40be88fc9c35c6d3</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>legacy_sse_outbound_queue_max_bytes</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>ad98ca9caca904f965ac82fe9d08fc682</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>legacy_sse_max_message_bytes</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a8621d82945c5b177425062449477d677</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>legacy_sse_max_requests_per_second</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a484ae965baafa82921d9bf8e73d31431</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>HttpMode</type>
      <name>mode</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a0bbd75827a96fcea8f05fa50eff18b84</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>HttpResponseMode</type>
      <name>response_mode</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a83857f6d77591a02cdec2e216998779b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>ping_interval</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a645a86aeea7a5ab59af22c90bc7d2aa2</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>notification_min_interval</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>aa69864e3c289dfa51ef17355cc0229a1</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_notifications_per_request</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a34d3e73d9b6a3378d17551f5098a913b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>input_request_timeout</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a54d6af1bd6a2c50202f85fc7098aa138</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>allowed_origins</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a9d5975d79477beeee657da21e9b3f0a1</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>allowed_hosts</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a10a754600aa92c244ad696302c04acac</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; bool(const HttpRequest &amp;)&gt;</type>
      <name>authenticator</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a2c42f5606b694c1c8028d1e138fa338f</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; std::string(const HttpRequest &amp;)&gt;</type>
      <name>request_state_subject</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>ac3b3c8a0187f4af03b38b1f2064615ba</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::shared_ptr&lt; const auth::ITokenVerifier &gt;</type>
      <name>token_verifier</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a74ad4695a95bc0f851ee2d9f1332de09</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::shared_ptr&lt; const auth::IRateLimiter &gt;</type>
      <name>failed_auth_rate_limiter</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>a6d297c9f81bd3f5b2875412d8b11f8ee</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::optional&lt; OAuthResourceOptions &gt;</type>
      <name>oauth</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpHandlerOptions.html</anchorfile>
      <anchor>abca7bd6f63f7b4d5f21f442269daacac</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::transport::HttpOptions</name>
    <filename>structcppmcp_1_1transport_1_1HttpOptions.html</filename>
    <member kind="variable">
      <type>ServerLimits</type>
      <name>limits</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a0976680c0f49c34c1561169af85249d1</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>bind_address</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a5046a4cd0ad0ea1522300e709e23e003</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>unsigned short</type>
      <name>port</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a757a8fb3aa48f189a2046b8992a11d1f</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>bearer_token</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a7a3ed2a4b24fc005df666fb98e682905</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>request_state_key</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a891df6992998aac27005e10c0e73dcab</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>validate_output</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>ac0cd476b26f856129085aee685bdd6f0</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>allow_non_loopback</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a062017f9af8ac24ce4550b48d67d3598</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>allow_insecure_remote</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a8cc185b76bf7357f8e157c06180d15cc</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::optional&lt; HttpTlsOptions &gt;</type>
      <name>tls</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a791c3addf5a68576bfa284d3a2bfc44c</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::optional&lt; OAuthResourceOptions &gt;</type>
      <name>oauth</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a2542d323996e8857b7acfc3ce5ff2c4f</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>HttpMode</type>
      <name>mode</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a2f15214315eacf266d603056f1ba6321</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>HttpHandlerOptions</type>
      <name>handler</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a896b4c3a522c5365be0b6196c2660cb5</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; std::optional&lt; std::string &gt;(const HttpRequest &amp;)&gt;</type>
      <name>route</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a0865d00f51b8e464b08621dd21770328</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_header_bytes</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a545a7a37012e34018050eed105a8af7e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_body_bytes</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a00ae3ff379605a19492b270d2d2a65f5</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>sse_queue_max_bytes</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>ae70605821ee5647470b7f70bb05126c8</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>header_timeout</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a599002014293d65af85e7210099b01c2</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>body_timeout</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a6b1f943a4a23d62e3e5c9ab371f0f0b9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>idle_timeout</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a17d85c970d9651cd8ee8479466615edf</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>sse_keep_alive_interval</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a5c00628694001c6cf483d52a9de6abf3</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>notify_interval</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpOptions.html</anchorfile>
      <anchor>a82d2c909462a9c986a47b89f4dc2ea1c</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::transport::HttpRequest</name>
    <filename>structcppmcp_1_1transport_1_1HttpRequest.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>method</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpRequest.html</anchorfile>
      <anchor>a7ff40aecc75c3d6c8528b494baf37f38</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>target</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpRequest.html</anchorfile>
      <anchor>aed53b4498ecf7d26671b3d0b0a6d7f2d</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>Headers</type>
      <name>headers</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpRequest.html</anchorfile>
      <anchor>a66323c3b35654a36b7ff718721f61b5f</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>body</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpRequest.html</anchorfile>
      <anchor>a76cb408ea8ca8792c7b484d3a1efe71c</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>PeerInfo</type>
      <name>peer</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpRequest.html</anchorfile>
      <anchor>a42805f41dc47d627927bf848f59d5f11</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>scheme</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpRequest.html</anchorfile>
      <anchor>a74428400abe16cfe65e47fd21256d9e7</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::net::HttpResponse</name>
    <filename>structcppmcp_1_1net_1_1HttpResponse.html</filename>
    <member kind="variable">
      <type>int</type>
      <name>status</name>
      <anchorfile>structcppmcp_1_1net_1_1HttpResponse.html</anchorfile>
      <anchor>a5f87c78afaee76d9fc2c44dc6020be9d</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::map&lt; std::string, std::string &gt;</type>
      <name>headers</name>
      <anchorfile>structcppmcp_1_1net_1_1HttpResponse.html</anchorfile>
      <anchor>a7f36c72bbd1df81de6a80be405b2353b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>body</name>
      <anchorfile>structcppmcp_1_1net_1_1HttpResponse.html</anchorfile>
      <anchor>a6cb44f6c4884a979c73c60caade70980</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::transport::HttpServerHandle</name>
    <filename>classcppmcp_1_1transport_1_1HttpServerHandle.html</filename>
    <member kind="function">
      <type></type>
      <name>~HttpServerHandle</name>
      <anchorfile>classcppmcp_1_1transport_1_1HttpServerHandle.html</anchorfile>
      <anchor>af002dced8e20c34619d733532149c602</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>HttpServerHandle</name>
      <anchorfile>classcppmcp_1_1transport_1_1HttpServerHandle.html</anchorfile>
      <anchor>a50cd047f3442f0503ea4dcd718acee2c</anchor>
      <arglist>(HttpServerHandle &amp;&amp;) noexcept</arglist>
    </member>
    <member kind="function">
      <type>HttpServerHandle &amp;</type>
      <name>operator=</name>
      <anchorfile>classcppmcp_1_1transport_1_1HttpServerHandle.html</anchorfile>
      <anchor>a45de643e428580ab9f7cd4fd2fe4d40f</anchor>
      <arglist>(HttpServerHandle &amp;&amp;) noexcept</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>HttpServerHandle</name>
      <anchorfile>classcppmcp_1_1transport_1_1HttpServerHandle.html</anchorfile>
      <anchor>aaa9767a6c9a22c323f6399f5fe40ac9c</anchor>
      <arglist>(const HttpServerHandle &amp;)=delete</arglist>
    </member>
    <member kind="function">
      <type>HttpServerHandle &amp;</type>
      <name>operator=</name>
      <anchorfile>classcppmcp_1_1transport_1_1HttpServerHandle.html</anchorfile>
      <anchor>a340a69f8a77471a9cb98f0ddb6685f19</anchor>
      <arglist>(const HttpServerHandle &amp;)=delete</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>stop</name>
      <anchorfile>classcppmcp_1_1transport_1_1HttpServerHandle.html</anchorfile>
      <anchor>a0c6caaaebe264405ed89ccc7f3c29418</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>wait</name>
      <anchorfile>classcppmcp_1_1transport_1_1HttpServerHandle.html</anchorfile>
      <anchor>a05b6e3a82246e4bb474d573f3f83698d</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>unsigned short</type>
      <name>port</name>
      <anchorfile>classcppmcp_1_1transport_1_1HttpServerHandle.html</anchorfile>
      <anchor>a05f1b0ae34cb83cefcfa2241bd1d737c</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="friend">
      <type>friend class</type>
      <name>::cppmcp::Server</name>
      <anchorfile>classcppmcp_1_1transport_1_1HttpServerHandle.html</anchorfile>
      <anchor>a4287ab055a256424d9dce94971cd4a7d</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::transport::HttpTlsOptions</name>
    <filename>structcppmcp_1_1transport_1_1HttpTlsOptions.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>cert_chain_file</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpTlsOptions.html</anchorfile>
      <anchor>a685c08ab32b96fe969a64125635d126f</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>private_key_file</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpTlsOptions.html</anchorfile>
      <anchor>ad3f7d413b726bfdb68162430a74b4d7e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>TlsVersion</type>
      <name>min_version</name>
      <anchorfile>structcppmcp_1_1transport_1_1HttpTlsOptions.html</anchorfile>
      <anchor>a59b9c5d4fe248ef52dfa5409e98b427d</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::IAuthProvider</name>
    <filename>classcppmcp_1_1IAuthProvider.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~IAuthProvider</name>
      <anchorfile>classcppmcp_1_1IAuthProvider.html</anchorfile>
      <anchor>aba8e246412e4c399b209470e41f6ca74</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>apply</name>
      <anchorfile>classcppmcp_1_1IAuthProvider.html</anchorfile>
      <anchor>a42e1b09f1cb605583d53b71ad2ef7e6c</anchor>
      <arglist>(transport::Headers &amp;headers)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual AuthAction</type>
      <name>on_challenge</name>
      <anchorfile>classcppmcp_1_1IAuthProvider.html</anchorfile>
      <anchor>a3928be1a6a1810110bc5af88a99d93aa</anchor>
      <arglist>(const AuthChallenge &amp;challenge)=0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::client::IClientInfoPrompt</name>
    <filename>classcppmcp_1_1client_1_1IClientInfoPrompt.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~IClientInfoPrompt</name>
      <anchorfile>classcppmcp_1_1client_1_1IClientInfoPrompt.html</anchorfile>
      <anchor>a4dc303261cc82346eab814dda246597e</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual OAuthClientRegistration</type>
      <name>prompt</name>
      <anchorfile>classcppmcp_1_1client_1_1IClientInfoPrompt.html</anchorfile>
      <anchor>a1a835d63ca9ae6735537b683bb116f81</anchor>
      <arglist>(std::string_view issuer)=0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::core::ICompiledSchema</name>
    <filename>classcppmcp_1_1core_1_1ICompiledSchema.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~ICompiledSchema</name>
      <anchorfile>classcppmcp_1_1core_1_1ICompiledSchema.html</anchorfile>
      <anchor>acc72ae8981c17cc624ff8d94fb6bb20c</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual std::optional&lt; SchemaValidationError &gt;</type>
      <name>validate</name>
      <anchorfile>classcppmcp_1_1core_1_1ICompiledSchema.html</anchorfile>
      <anchor>a9a16f8ba31c2b4b4b2dadec646370460</anchor>
      <arglist>(const nlohmann::json &amp;instance) const =0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::examples::ICompletionProvider</name>
    <filename>classcppmcp_1_1examples_1_1ICompletionProvider.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~ICompletionProvider</name>
      <anchorfile>classcppmcp_1_1examples_1_1ICompletionProvider.html</anchorfile>
      <anchor>a85bd0d2d02fb1bf1dafcb3d67a79ad31</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual std::vector&lt; std::string &gt;</type>
      <name>complete</name>
      <anchorfile>classcppmcp_1_1examples_1_1ICompletionProvider.html</anchorfile>
      <anchor>a685cd4ddc604f433c54a5990a6e6d0fa</anchor>
      <arglist>(std::string_view value, const Json &amp;context) const =0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::core::IExecutor</name>
    <filename>classcppmcp_1_1core_1_1IExecutor.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~IExecutor</name>
      <anchorfile>classcppmcp_1_1core_1_1IExecutor.html</anchorfile>
      <anchor>a064fa90c4063ca6159ebe4d80d761502</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>post</name>
      <anchorfile>classcppmcp_1_1core_1_1IExecutor.html</anchorfile>
      <anchor>a18c5d713a27c146a5b19232bfd81f927</anchor>
      <arglist>(std::function&lt; void()&gt;)=0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::apps::IHostActions</name>
    <filename>classcppmcp_1_1apps_1_1IHostActions.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~IHostActions</name>
      <anchorfile>classcppmcp_1_1apps_1_1IHostActions.html</anchorfile>
      <anchor>a09f82f56ddf07c5912827a99c52ba9b2</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual bool</type>
      <name>open_link</name>
      <anchorfile>classcppmcp_1_1apps_1_1IHostActions.html</anchorfile>
      <anchor>a20821a302ecd1fdf50429a74619a6aad</anchor>
      <arglist>(const std::string &amp;url)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual bool</type>
      <name>send_message</name>
      <anchorfile>classcppmcp_1_1apps_1_1IHostActions.html</anchorfile>
      <anchor>a38d1846f6918dd753f7c7a65ed39c4d7</anchor>
      <arglist>(const nlohmann::json &amp;message)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual bool</type>
      <name>update_model_context</name>
      <anchorfile>classcppmcp_1_1apps_1_1IHostActions.html</anchorfile>
      <anchor>a5c91f3a6d41f63bdb819b4c356b98b29</anchor>
      <arglist>(const nlohmann::json &amp;context)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual bool</type>
      <name>request_display_mode</name>
      <anchorfile>classcppmcp_1_1apps_1_1IHostActions.html</anchorfile>
      <anchor>a1c6e7b656dfed9ed148bfc564cfd5ea2</anchor>
      <arglist>(const std::string &amp;mode)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>on_size_changed</name>
      <anchorfile>classcppmcp_1_1apps_1_1IHostActions.html</anchorfile>
      <anchor>abb454ae962d71d3e847730524fa4a480</anchor>
      <arglist>(const nlohmann::json &amp;size)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>log</name>
      <anchorfile>classcppmcp_1_1apps_1_1IHostActions.html</anchorfile>
      <anchor>a32e048f8ee8dbf3925f96120c575f1d4</anchor>
      <arglist>(const std::string &amp;level, const nlohmann::json &amp;data)=0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::transport::IHttpExchange</name>
    <filename>classcppmcp_1_1transport_1_1IHttpExchange.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~IHttpExchange</name>
      <anchorfile>classcppmcp_1_1transport_1_1IHttpExchange.html</anchorfile>
      <anchor>ad15e47f5c646ad1959bf232f3c487b00</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual const HttpRequest &amp;</type>
      <name>request</name>
      <anchorfile>classcppmcp_1_1transport_1_1IHttpExchange.html</anchorfile>
      <anchor>a78ce8566e7ea42787e31f7379a2603de</anchor>
      <arglist>() const =0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>respond</name>
      <anchorfile>classcppmcp_1_1transport_1_1IHttpExchange.html</anchorfile>
      <anchor>adf73dd28cd11b50d4263b4e2f55429ed</anchor>
      <arglist>(int status, Headers headers, std::string body)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual SseStream &amp;</type>
      <name>begin_sse</name>
      <anchorfile>classcppmcp_1_1transport_1_1IHttpExchange.html</anchorfile>
      <anchor>a6dc1ea0428513811e7b8b6e03cf9814e</anchor>
      <arglist>(int status, Headers headers)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>on_disconnect</name>
      <anchorfile>classcppmcp_1_1transport_1_1IHttpExchange.html</anchorfile>
      <anchor>aad609e0a1e2954984f501b86788d8ed3</anchor>
      <arglist>(std::function&lt; void()&gt; callback)=0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::ILogger</name>
    <filename>classcppmcp_1_1ILogger.html</filename>
    <member kind="enumeration">
      <type></type>
      <name>Level</name>
      <anchorfile>classcppmcp_1_1ILogger.html</anchorfile>
      <anchor>aac2dc755d67b5a12d0ed9294ac906a86</anchor>
      <arglist></arglist>
      <enumvalue file="classcppmcp_1_1ILogger.html" anchor="aac2dc755d67b5a12d0ed9294ac906a86a04a75036e9d520bb983c5ed03b8d0182">trace</enumvalue>
      <enumvalue file="classcppmcp_1_1ILogger.html" anchor="aac2dc755d67b5a12d0ed9294ac906a86aad42f6697b035b7580e4fef93be20b4d">debug</enumvalue>
      <enumvalue file="classcppmcp_1_1ILogger.html" anchor="aac2dc755d67b5a12d0ed9294ac906a86acaf9b6b99962bf5c2264824231d7a40c">info</enumvalue>
      <enumvalue file="classcppmcp_1_1ILogger.html" anchor="aac2dc755d67b5a12d0ed9294ac906a86a1ea4c3ab05ee0c6d4de30740443769cb">warn</enumvalue>
      <enumvalue file="classcppmcp_1_1ILogger.html" anchor="aac2dc755d67b5a12d0ed9294ac906a86acb5e100e5a9a3e7f6d1fd97512215282">error</enumvalue>
    </member>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~ILogger</name>
      <anchorfile>classcppmcp_1_1ILogger.html</anchorfile>
      <anchor>a668511b50c64bc483618639bf1eace21</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>log</name>
      <anchorfile>classcppmcp_1_1ILogger.html</anchorfile>
      <anchor>a710208364f6d5910c749c388680d736a</anchor>
      <arglist>(Level level, std::string_view message, const std::map&lt; std::string, std::string &gt; &amp;fields={})=0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::IMetricsSink</name>
    <filename>classcppmcp_1_1IMetricsSink.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~IMetricsSink</name>
      <anchorfile>classcppmcp_1_1IMetricsSink.html</anchorfile>
      <anchor>a48976ae9ee804f7ac1016348d2ca153f</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>counter</name>
      <anchorfile>classcppmcp_1_1IMetricsSink.html</anchorfile>
      <anchor>a1aa7dcb0555af8f1d1f03e0595781a71</anchor>
      <arglist>(std::string_view name, std::uint64_t value, const std::map&lt; std::string, std::string &gt; &amp;labels={})=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>histogram</name>
      <anchorfile>classcppmcp_1_1IMetricsSink.html</anchorfile>
      <anchor>a789ee6059934a8d932c0700a47be4fb0</anchor>
      <arglist>(std::string_view name, double value, const std::map&lt; std::string, std::string &gt; &amp;labels={})=0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::InMemoryTaskStore</name>
    <filename>classcppmcp_1_1InMemoryTaskStore.html</filename>
    <base>cppmcp::ITaskStore</base>
    <member kind="function">
      <type>bool</type>
      <name>create</name>
      <anchorfile>classcppmcp_1_1InMemoryTaskStore.html</anchorfile>
      <anchor>a1ca443e7398c4ff06d8676fa2e4a3770</anchor>
      <arglist>(TaskRecord task, std::size_t max_global, std::size_t max_per_principal) override</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; TaskRecord &gt;</type>
      <name>get</name>
      <anchorfile>classcppmcp_1_1InMemoryTaskStore.html</anchorfile>
      <anchor>a8b9055890e91539da6d3fa7794ce51d4</anchor>
      <arglist>(std::string_view task_id, std::string_view principal) override</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>update</name>
      <anchorfile>classcppmcp_1_1InMemoryTaskStore.html</anchorfile>
      <anchor>ac0d9e624c339b986ad723f988c3d3a66</anchor>
      <arglist>(std::string_view task_id, std::string_view principal, TaskStatus status, std::optional&lt; std::string &gt; status_message=std::nullopt, nlohmann::json input_requests=nlohmann::json::object(), nlohmann::json result=nullptr, nlohmann::json error=nullptr) override</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>cancel</name>
      <anchorfile>classcppmcp_1_1InMemoryTaskStore.html</anchorfile>
      <anchor>ac46f4cc0abab8206cd2c9609c32111be</anchor>
      <arglist>(std::string_view task_id, std::string_view principal) override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>expire</name>
      <anchorfile>classcppmcp_1_1InMemoryTaskStore.html</anchorfile>
      <anchor>ac4dc146d80343ddd34acc393c915854a</anchor>
      <arglist>() override</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::apps::InMemoryViewChannel</name>
    <filename>classcppmcp_1_1apps_1_1InMemoryViewChannel.html</filename>
    <base>cppmcp::apps::IViewChannel</base>
    <member kind="function">
      <type>void</type>
      <name>send</name>
      <anchorfile>classcppmcp_1_1apps_1_1InMemoryViewChannel.html</anchorfile>
      <anchor>ae898e9d06e2b02b5077155c28307c53b</anchor>
      <arglist>(const nlohmann::json &amp;message) override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>on_message</name>
      <anchorfile>classcppmcp_1_1apps_1_1InMemoryViewChannel.html</anchorfile>
      <anchor>a82cd318db700213ecc0e87ea7d0f6f54</anchor>
      <arglist>(std::function&lt; void(const nlohmann::json &amp;)&gt; callback) override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>close</name>
      <anchorfile>classcppmcp_1_1apps_1_1InMemoryViewChannel.html</anchorfile>
      <anchor>a3204094d12e56cbb8492f502ba311325</anchor>
      <arglist>() override</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>receive_one</name>
      <anchorfile>classcppmcp_1_1apps_1_1InMemoryViewChannel.html</anchorfile>
      <anchor>a9517986dbd8d81efdfb923a66098e01e</anchor>
      <arglist>()</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::InputRequired</name>
    <filename>structcppmcp_1_1InputRequired.html</filename>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>to_json</name>
      <anchorfile>structcppmcp_1_1InputRequired.html</anchorfile>
      <anchor>a0cd8cd8e4ffd77365256ee48dc03b07a</anchor>
      <arglist>() const</arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>input_requests</name>
      <anchorfile>structcppmcp_1_1InputRequired.html</anchorfile>
      <anchor>a794153dc497a55b7b8ea7aef1c7de301</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>private_state</name>
      <anchorfile>structcppmcp_1_1InputRequired.html</anchorfile>
      <anchor>a0552ecfd8cd3804f84f8628501312386</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::InsufficientScope</name>
    <filename>classcppmcp_1_1InsufficientScope.html</filename>
    <member kind="function">
      <type></type>
      <name>InsufficientScope</name>
      <anchorfile>classcppmcp_1_1InsufficientScope.html</anchorfile>
      <anchor>a6b77469a1e5bb0c3bf0fb4b213f17054</anchor>
      <arglist>(AuthChallenge challenge)</arglist>
    </member>
    <member kind="function">
      <type>const AuthChallenge &amp;</type>
      <name>challenge</name>
      <anchorfile>classcppmcp_1_1InsufficientScope.html</anchorfile>
      <anchor>a0ee0de333eedb32b69460bebe1a9d61e</anchor>
      <arglist>() const noexcept</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::auth::IntrospectionVerifier</name>
    <filename>classcppmcp_1_1auth_1_1IntrospectionVerifier.html</filename>
    <base>cppmcp::auth::ITokenVerifier</base>
    <member kind="function">
      <type></type>
      <name>IntrospectionVerifier</name>
      <anchorfile>classcppmcp_1_1auth_1_1IntrospectionVerifier.html</anchorfile>
      <anchor>a77107917d44ffb1f29ea5366a71eaec5</anchor>
      <arglist>(IntrospectionVerifierOptions options)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>~IntrospectionVerifier</name>
      <anchorfile>classcppmcp_1_1auth_1_1IntrospectionVerifier.html</anchorfile>
      <anchor>aef8c9ecabd2386d318e11c02207d827d</anchor>
      <arglist>() override</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>IntrospectionVerifier</name>
      <anchorfile>classcppmcp_1_1auth_1_1IntrospectionVerifier.html</anchorfile>
      <anchor>abe36b3ac484f3d7570fd74135c7e2ec4</anchor>
      <arglist>(const IntrospectionVerifier &amp;)=delete</arglist>
    </member>
    <member kind="function">
      <type>IntrospectionVerifier &amp;</type>
      <name>operator=</name>
      <anchorfile>classcppmcp_1_1auth_1_1IntrospectionVerifier.html</anchorfile>
      <anchor>a56b5bda803805f223c963cef6d562599</anchor>
      <arglist>(const IntrospectionVerifier &amp;)=delete</arglist>
    </member>
    <member kind="function">
      <type>AuthContext</type>
      <name>verify</name>
      <anchorfile>classcppmcp_1_1auth_1_1IntrospectionVerifier.html</anchorfile>
      <anchor>a162c273d04220dd58cc106e2479b946b</anchor>
      <arglist>(std::string_view token, std::string_view resource) const override</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::auth::IntrospectionVerifierOptions</name>
    <filename>structcppmcp_1_1auth_1_1IntrospectionVerifierOptions.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>endpoint</name>
      <anchorfile>structcppmcp_1_1auth_1_1IntrospectionVerifierOptions.html</anchorfile>
      <anchor>abccb902644171c604cac3d9ab3ab380e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>client_id</name>
      <anchorfile>structcppmcp_1_1auth_1_1IntrospectionVerifierOptions.html</anchorfile>
      <anchor>aaa61389fefe2a0f396c4c0e3bbd0e919</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>client_secret</name>
      <anchorfile>structcppmcp_1_1auth_1_1IntrospectionVerifierOptions.html</anchorfile>
      <anchor>a86937d99a5f783312e3c806e7be55eb0</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>issuers</name>
      <anchorfile>structcppmcp_1_1auth_1_1IntrospectionVerifierOptions.html</anchorfile>
      <anchor>ab1f6710f8f7b090b70bbdebd9d66e3f5</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>resource</name>
      <anchorfile>structcppmcp_1_1auth_1_1IntrospectionVerifierOptions.html</anchorfile>
      <anchor>ad4ecde9109e4567759613d9ff25bfeb9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::seconds</type>
      <name>cache_ttl</name>
      <anchorfile>structcppmcp_1_1auth_1_1IntrospectionVerifierOptions.html</anchorfile>
      <anchor>a346ee5c614a6f6d805af6752f24a5985</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>net::NetworkPolicy</type>
      <name>network_policy</name>
      <anchorfile>structcppmcp_1_1auth_1_1IntrospectionVerifierOptions.html</anchorfile>
      <anchor>a3df81729bd682d6a5d98c2ec51650bc7</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::auth::IRateLimiter</name>
    <filename>classcppmcp_1_1auth_1_1IRateLimiter.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~IRateLimiter</name>
      <anchorfile>classcppmcp_1_1auth_1_1IRateLimiter.html</anchorfile>
      <anchor>a262be5657da614fec78a10d72e678bac</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual bool</type>
      <name>allow</name>
      <anchorfile>classcppmcp_1_1auth_1_1IRateLimiter.html</anchorfile>
      <anchor>a70fa4a9a10e77a605f0fc9c749ddec77</anchor>
      <arglist>(std::string_view peer) const =0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::core::IRequestStateCodec</name>
    <filename>classcppmcp_1_1core_1_1IRequestStateCodec.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~IRequestStateCodec</name>
      <anchorfile>classcppmcp_1_1core_1_1IRequestStateCodec.html</anchorfile>
      <anchor>a24f589fd37cd578686962564f323955c</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual std::string</type>
      <name>issue</name>
      <anchorfile>classcppmcp_1_1core_1_1IRequestStateCodec.html</anchorfile>
      <anchor>abdea8177cd5caa50172aaf49754a5d36</anchor>
      <arglist>(const RequestStateBinding &amp;binding) const =0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual RequestStateClaims</type>
      <name>verify</name>
      <anchorfile>classcppmcp_1_1core_1_1IRequestStateCodec.html</anchorfile>
      <anchor>aca74833097a7975bfb78cfda9f323231</anchor>
      <arglist>(std::string_view token, const RequestStateBinding &amp;expected) const =0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::IRequestStateSubjectProvider</name>
    <filename>classcppmcp_1_1IRequestStateSubjectProvider.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~IRequestStateSubjectProvider</name>
      <anchorfile>classcppmcp_1_1IRequestStateSubjectProvider.html</anchorfile>
      <anchor>a9512acb6ddaf933cbd805d9ca2ffa480</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual std::string</type>
      <name>subject</name>
      <anchorfile>classcppmcp_1_1IRequestStateSubjectProvider.html</anchorfile>
      <anchor>a8a91af67cf0e183b4a74f9992cb5ad57</anchor>
      <arglist>(const core::Request &amp;request) const =0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::ISamplingApprover</name>
    <filename>classcppmcp_1_1ISamplingApprover.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~ISamplingApprover</name>
      <anchorfile>classcppmcp_1_1ISamplingApprover.html</anchorfile>
      <anchor>afa402760f426b08ab4b5c56dd2729540</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual bool</type>
      <name>approve</name>
      <anchorfile>classcppmcp_1_1ISamplingApprover.html</anchorfile>
      <anchor>af8060152a5c728380d96d003c3adaf81</anchor>
      <arglist>(const SamplingRequest &amp;request)=0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::core::ISchemaValidator</name>
    <filename>classcppmcp_1_1core_1_1ISchemaValidator.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~ISchemaValidator</name>
      <anchorfile>classcppmcp_1_1core_1_1ISchemaValidator.html</anchorfile>
      <anchor>a79e1305f457ba2fbd2affb83d1a7b1d4</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual std::shared_ptr&lt; const ICompiledSchema &gt;</type>
      <name>compile</name>
      <anchorfile>classcppmcp_1_1core_1_1ISchemaValidator.html</anchorfile>
      <anchor>a71bf7511b292d852fbe5ce2dc2e89fbc</anchor>
      <arglist>(const nlohmann::json &amp;schema, const SchemaValidationLimits &amp;limits={}) const =0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::ITaskStore</name>
    <filename>classcppmcp_1_1ITaskStore.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~ITaskStore</name>
      <anchorfile>classcppmcp_1_1ITaskStore.html</anchorfile>
      <anchor>a5ef623c11e3f8fbc9898339f30d16552</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual bool</type>
      <name>create</name>
      <anchorfile>classcppmcp_1_1ITaskStore.html</anchorfile>
      <anchor>af3675dd202cf7e354792db5adf59a527</anchor>
      <arglist>(TaskRecord task, std::size_t max_global, std::size_t max_per_principal)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual std::optional&lt; TaskRecord &gt;</type>
      <name>get</name>
      <anchorfile>classcppmcp_1_1ITaskStore.html</anchorfile>
      <anchor>a57c3576c1571ff66644fc361c9a1fa9d</anchor>
      <arglist>(std::string_view task_id, std::string_view principal)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual bool</type>
      <name>update</name>
      <anchorfile>classcppmcp_1_1ITaskStore.html</anchorfile>
      <anchor>a4004df6c85aa14f0197978d540ea992a</anchor>
      <arglist>(std::string_view task_id, std::string_view principal, TaskStatus status, std::optional&lt; std::string &gt; status_message=std::nullopt, nlohmann::json input_requests=nlohmann::json::object(), nlohmann::json result=nullptr, nlohmann::json error=nullptr)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual bool</type>
      <name>cancel</name>
      <anchorfile>classcppmcp_1_1ITaskStore.html</anchorfile>
      <anchor>af2933b0cfc8ba740457ac9c60b326430</anchor>
      <arglist>(std::string_view task_id, std::string_view principal)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>expire</name>
      <anchorfile>classcppmcp_1_1ITaskStore.html</anchorfile>
      <anchor>acc536cbb3366c28d86fca28c32222692</anchor>
      <arglist>()=0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::auth::ITokenExchanger</name>
    <filename>classcppmcp_1_1auth_1_1ITokenExchanger.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~ITokenExchanger</name>
      <anchorfile>classcppmcp_1_1auth_1_1ITokenExchanger.html</anchorfile>
      <anchor>a9bbabde50a28ad0076f08c9fc2cee076</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual ExchangedToken</type>
      <name>exchange</name>
      <anchorfile>classcppmcp_1_1auth_1_1ITokenExchanger.html</anchorfile>
      <anchor>ae4456594342cabc085ba93b5c93360ff</anchor>
      <arglist>(const AuthContext &amp;subject, std::string_view resource, const std::set&lt; std::string &gt; &amp;scopes) const =0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::client::ITokenStore</name>
    <filename>classcppmcp_1_1client_1_1ITokenStore.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~ITokenStore</name>
      <anchorfile>classcppmcp_1_1client_1_1ITokenStore.html</anchorfile>
      <anchor>ad4f0515b561ba033204ed2536e2fc12e</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual std::optional&lt; OAuthToken &gt;</type>
      <name>get</name>
      <anchorfile>classcppmcp_1_1client_1_1ITokenStore.html</anchorfile>
      <anchor>a16cf31dc46bd21b2918a3900871d6772</anchor>
      <arglist>(const OAuthTokenKey &amp;key) const =0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>put</name>
      <anchorfile>classcppmcp_1_1client_1_1ITokenStore.html</anchorfile>
      <anchor>a026c2a8850cfb437b9c8c03b95e41464</anchor>
      <arglist>(const OAuthTokenKey &amp;key, const OAuthToken &amp;token)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>erase</name>
      <anchorfile>classcppmcp_1_1client_1_1ITokenStore.html</anchorfile>
      <anchor>aabeff8c8ceaa581693ceef953986289f</anchor>
      <arglist>(const OAuthTokenKey &amp;key)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual std::optional&lt; OAuthClientRegistration &gt;</type>
      <name>get_registration</name>
      <anchorfile>classcppmcp_1_1client_1_1ITokenStore.html</anchorfile>
      <anchor>a70ad5346b32ea2653a5449466580df3d</anchor>
      <arglist>(std::string_view issuer) const =0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>put_registration</name>
      <anchorfile>classcppmcp_1_1client_1_1ITokenStore.html</anchorfile>
      <anchor>a96d361a5b9ec6764fa7bf7bd3e2a72de</anchor>
      <arglist>(std::string issuer, OAuthClientRegistration registration)=0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::auth::ITokenVerifier</name>
    <filename>classcppmcp_1_1auth_1_1ITokenVerifier.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~ITokenVerifier</name>
      <anchorfile>classcppmcp_1_1auth_1_1ITokenVerifier.html</anchorfile>
      <anchor>a4103707d0c39f6d78036f7cd901aa0d6</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual AuthContext</type>
      <name>verify</name>
      <anchorfile>classcppmcp_1_1auth_1_1ITokenVerifier.html</anchorfile>
      <anchor>a5dd93b16689c0f7eb70999197bebbda0</anchor>
      <arglist>(std::string_view token, std::string_view resource) const =0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::ITracer</name>
    <filename>classcppmcp_1_1ITracer.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~ITracer</name>
      <anchorfile>classcppmcp_1_1ITracer.html</anchorfile>
      <anchor>a4379b9a61aac4537bd8a663258139bc0</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual TraceContext</type>
      <name>extract</name>
      <anchorfile>classcppmcp_1_1ITracer.html</anchorfile>
      <anchor>a133f1b01ad828788079168001eb6517c</anchor>
      <arglist>(std::string_view traceparent, std::string_view tracestate, std::string_view baggage)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual TraceContext</type>
      <name>current</name>
      <anchorfile>classcppmcp_1_1ITracer.html</anchorfile>
      <anchor>ab755c234eba3dc38db60db13896f06de</anchor>
      <arglist>() const =0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::core::ITransport</name>
    <filename>classcppmcp_1_1core_1_1ITransport.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~ITransport</name>
      <anchorfile>classcppmcp_1_1core_1_1ITransport.html</anchorfile>
      <anchor>a81b6b1d16351b2bfca9bbcc4127c1f0d</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>start</name>
      <anchorfile>classcppmcp_1_1core_1_1ITransport.html</anchorfile>
      <anchor>ac39ea589ccfd43a28887eb204e5f9eb1</anchor>
      <arglist>()=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>send</name>
      <anchorfile>classcppmcp_1_1core_1_1ITransport.html</anchorfile>
      <anchor>ab1c31962d88fa46aeb4a2c05387a36db</anchor>
      <arglist>(const Message &amp;)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>close</name>
      <anchorfile>classcppmcp_1_1core_1_1ITransport.html</anchorfile>
      <anchor>ad664f3873be518d7f94bf2b4bc4b016c</anchor>
      <arglist>()=0</arglist>
    </member>
    <member kind="function" virtualness="virtual">
      <type>virtual CancellationStrategy</type>
      <name>cancellation_strategy</name>
      <anchorfile>classcppmcp_1_1core_1_1ITransport.html</anchorfile>
      <anchor>a6dc5f727a13ce8d61413e95e07ffe61f</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="function" virtualness="virtual">
      <type>virtual void</type>
      <name>cancel_request</name>
      <anchorfile>classcppmcp_1_1core_1_1ITransport.html</anchorfile>
      <anchor>aed97b1c16ac2e8242dba1cc196a459c1</anchor>
      <arglist>(const RequestId &amp;request_id)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>on_message</name>
      <anchorfile>classcppmcp_1_1core_1_1ITransport.html</anchorfile>
      <anchor>a61b90b703ad5424566abd192d947d184</anchor>
      <arglist>(std::function&lt; void(Message)&gt; callback)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>on_parse_error</name>
      <anchorfile>classcppmcp_1_1core_1_1ITransport.html</anchorfile>
      <anchor>afb4274433316f2723677d94d809f9b14</anchor>
      <arglist>(std::function&lt; void(RpcError)&gt; callback)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>on_close</name>
      <anchorfile>classcppmcp_1_1core_1_1ITransport.html</anchorfile>
      <anchor>a3d45a0801352b6dc80818d54fca6f64d</anchor>
      <arglist>(std::function&lt; void(CloseReason)&gt; callback)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>on_error</name>
      <anchorfile>classcppmcp_1_1core_1_1ITransport.html</anchorfile>
      <anchor>a35712f5d68b6f4a8f0f1a1737b803a9a</anchor>
      <arglist>(std::function&lt; void(std::string)&gt; callback)</arglist>
    </member>
    <member kind="variable" protection="protected">
      <type>std::function&lt; void(Message)&gt;</type>
      <name>on_message_</name>
      <anchorfile>classcppmcp_1_1core_1_1ITransport.html</anchorfile>
      <anchor>a8868e6d50e9761c632b9f1fb939c176f</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable" protection="protected">
      <type>std::function&lt; void(RpcError)&gt;</type>
      <name>on_parse_error_</name>
      <anchorfile>classcppmcp_1_1core_1_1ITransport.html</anchorfile>
      <anchor>ad803bc7a75a0b251549992e07061eba3</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable" protection="protected">
      <type>std::function&lt; void(CloseReason)&gt;</type>
      <name>on_close_</name>
      <anchorfile>classcppmcp_1_1core_1_1ITransport.html</anchorfile>
      <anchor>a04fb8a6a0337bd2637b051ffa88936c1</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable" protection="protected">
      <type>std::function&lt; void(std::string)&gt;</type>
      <name>on_error_</name>
      <anchorfile>classcppmcp_1_1core_1_1ITransport.html</anchorfile>
      <anchor>aae7234f4b37c0f0bd8b4b2c2f9bf8271</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::apps::IUiResourceReviewer</name>
    <filename>classcppmcp_1_1apps_1_1IUiResourceReviewer.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~IUiResourceReviewer</name>
      <anchorfile>classcppmcp_1_1apps_1_1IUiResourceReviewer.html</anchorfile>
      <anchor>afd473816cd13d146c3db07327fac9f30</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual bool</type>
      <name>review</name>
      <anchorfile>classcppmcp_1_1apps_1_1IUiResourceReviewer.html</anchorfile>
      <anchor>aa1b6075d72b4d4422477c7c1a30198c1</anchor>
      <arglist>(const UiLaunch &amp;launch)=0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::client::IUserAgentLauncher</name>
    <filename>classcppmcp_1_1client_1_1IUserAgentLauncher.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~IUserAgentLauncher</name>
      <anchorfile>classcppmcp_1_1client_1_1IUserAgentLauncher.html</anchorfile>
      <anchor>aecc25ec4213425a3d0a58d1f68464fd2</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>launch</name>
      <anchorfile>classcppmcp_1_1client_1_1IUserAgentLauncher.html</anchorfile>
      <anchor>a2c885221773755d9e84a8132c7544acc</anchor>
      <arglist>(std::string_view authorization_url)=0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::apps::IViewChannel</name>
    <filename>classcppmcp_1_1apps_1_1IViewChannel.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~IViewChannel</name>
      <anchorfile>classcppmcp_1_1apps_1_1IViewChannel.html</anchorfile>
      <anchor>a3d5de2d3b2016ec15211a8981890785d</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>send</name>
      <anchorfile>classcppmcp_1_1apps_1_1IViewChannel.html</anchorfile>
      <anchor>a2e484b0a55e87c57e6c940ff7cd0e395</anchor>
      <arglist>(const nlohmann::json &amp;message)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>on_message</name>
      <anchorfile>classcppmcp_1_1apps_1_1IViewChannel.html</anchorfile>
      <anchor>ad75345e446025c28ee5ce84d3449d4db</anchor>
      <arglist>(std::function&lt; void(const nlohmann::json &amp;)&gt; callback)=0</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>close</name>
      <anchorfile>classcppmcp_1_1apps_1_1IViewChannel.html</anchorfile>
      <anchor>a0b7c6f7df98885bbe4713a4bb8847acf</anchor>
      <arglist>()=0</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::auth::JwtVerifier</name>
    <filename>classcppmcp_1_1auth_1_1JwtVerifier.html</filename>
    <base>cppmcp::auth::ITokenVerifier</base>
    <member kind="function">
      <type></type>
      <name>JwtVerifier</name>
      <anchorfile>classcppmcp_1_1auth_1_1JwtVerifier.html</anchorfile>
      <anchor>a1a61dc658281434ee44b03805ac5955d</anchor>
      <arglist>(JwtVerifierOptions options)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>~JwtVerifier</name>
      <anchorfile>classcppmcp_1_1auth_1_1JwtVerifier.html</anchorfile>
      <anchor>aacbb6df96d540b6180042867823bae23</anchor>
      <arglist>() override</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>JwtVerifier</name>
      <anchorfile>classcppmcp_1_1auth_1_1JwtVerifier.html</anchorfile>
      <anchor>a7d1934a3c698c2ba539f2a2e5cba4ce4</anchor>
      <arglist>(const JwtVerifier &amp;)=delete</arglist>
    </member>
    <member kind="function">
      <type>JwtVerifier &amp;</type>
      <name>operator=</name>
      <anchorfile>classcppmcp_1_1auth_1_1JwtVerifier.html</anchorfile>
      <anchor>ab2a463f8153f6746ed23fec3779e720e</anchor>
      <arglist>(const JwtVerifier &amp;)=delete</arglist>
    </member>
    <member kind="function">
      <type>AuthContext</type>
      <name>verify</name>
      <anchorfile>classcppmcp_1_1auth_1_1JwtVerifier.html</anchorfile>
      <anchor>aac61fa882236c4d54933a40eb13722f0</anchor>
      <arglist>(std::string_view token, std::string_view resource) const override</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::auth::JwtVerifierOptions</name>
    <filename>structcppmcp_1_1auth_1_1JwtVerifierOptions.html</filename>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>issuers</name>
      <anchorfile>structcppmcp_1_1auth_1_1JwtVerifierOptions.html</anchorfile>
      <anchor>a09e0131cded0d7a44b93724adacd45ba</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>accepted_audiences</name>
      <anchorfile>structcppmcp_1_1auth_1_1JwtVerifierOptions.html</anchorfile>
      <anchor>a7f2434e3e30ae6f85be6bbe59811ed64</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>jwks_uri</name>
      <anchorfile>structcppmcp_1_1auth_1_1JwtVerifierOptions.html</anchorfile>
      <anchor>a6d5033ef0317aeef86657a3a9a931231</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::seconds</type>
      <name>clock_skew</name>
      <anchorfile>structcppmcp_1_1auth_1_1JwtVerifierOptions.html</anchorfile>
      <anchor>a98e6ec0fa29dee1dd6b912b12899646c</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::seconds</type>
      <name>min_jwks_refresh</name>
      <anchorfile>structcppmcp_1_1auth_1_1JwtVerifierOptions.html</anchorfile>
      <anchor>ac225c22b53cdcf1804e949139e35bba2</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::seconds</type>
      <name>stale_key_grace</name>
      <anchorfile>structcppmcp_1_1auth_1_1JwtVerifierOptions.html</anchorfile>
      <anchor>ab12695a67efd750aae5e54c6d00293e0</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_token_bytes</name>
      <anchorfile>structcppmcp_1_1auth_1_1JwtVerifierOptions.html</anchorfile>
      <anchor>a392d149c7ed3f1b11f0cf298c6267f7e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>require_subject</name>
      <anchorfile>structcppmcp_1_1auth_1_1JwtVerifierOptions.html</anchorfile>
      <anchor>a0c0c243712963e6b60374b5cd14db01a</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>require_access_token_type</name>
      <anchorfile>structcppmcp_1_1auth_1_1JwtVerifierOptions.html</anchorfile>
      <anchor>a0d40f2536b5434d142b8415db58803b5</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>allowed_algorithms</name>
      <anchorfile>structcppmcp_1_1auth_1_1JwtVerifierOptions.html</anchorfile>
      <anchor>a0d2b599ade0d23a6d98d3c15b3f215e0</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>net::NetworkPolicy</type>
      <name>network_policy</name>
      <anchorfile>structcppmcp_1_1auth_1_1JwtVerifierOptions.html</anchorfile>
      <anchor>ada1dfc7878883cec3686946234bc1eb9</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::client::KeychainTokenStore</name>
    <filename>classcppmcp_1_1client_1_1KeychainTokenStore.html</filename>
    <base>cppmcp::client::ITokenStore</base>
    <member kind="function">
      <type></type>
      <name>KeychainTokenStore</name>
      <anchorfile>classcppmcp_1_1client_1_1KeychainTokenStore.html</anchorfile>
      <anchor>a42c553b7f62ee4fa9b9634c5cc4b7a81</anchor>
      <arglist>(std::string service=&quot;cppmcp&quot;)</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; OAuthToken &gt;</type>
      <name>get</name>
      <anchorfile>classcppmcp_1_1client_1_1KeychainTokenStore.html</anchorfile>
      <anchor>aacb5578232b948cd33d14e619b40d797</anchor>
      <arglist>(const OAuthTokenKey &amp;key) const override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>put</name>
      <anchorfile>classcppmcp_1_1client_1_1KeychainTokenStore.html</anchorfile>
      <anchor>a5e9e4eb24294943ff6c520e6545cd58a</anchor>
      <arglist>(const OAuthTokenKey &amp;key, const OAuthToken &amp;token) override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>erase</name>
      <anchorfile>classcppmcp_1_1client_1_1KeychainTokenStore.html</anchorfile>
      <anchor>a2562e6f88f4f233bdc2df719e123a446</anchor>
      <arglist>(const OAuthTokenKey &amp;key) override</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; OAuthClientRegistration &gt;</type>
      <name>get_registration</name>
      <anchorfile>classcppmcp_1_1client_1_1KeychainTokenStore.html</anchorfile>
      <anchor>aaff47c81302a6307ca0ba3ec080fb265</anchor>
      <arglist>(std::string_view issuer) const override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>put_registration</name>
      <anchorfile>classcppmcp_1_1client_1_1KeychainTokenStore.html</anchorfile>
      <anchor>a11908da454640b3cea52a8f42491873f</anchor>
      <arglist>(std::string issuer, OAuthClientRegistration registration) override</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::transport::LegacyStreamToken</name>
    <filename>structcppmcp_1_1transport_1_1LegacyStreamToken.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>session_id</name>
      <anchorfile>structcppmcp_1_1transport_1_1LegacyStreamToken.html</anchorfile>
      <anchor>aa444c258efbdf46f4d6487dbfaab3ab3</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::uint64_t</type>
      <name>stream_id</name>
      <anchorfile>structcppmcp_1_1transport_1_1LegacyStreamToken.html</anchorfile>
      <anchor>ac1a9fa665a9eff5678ea08f65717f963</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::apps::LintUiResourceReviewer</name>
    <filename>classcppmcp_1_1apps_1_1LintUiResourceReviewer.html</filename>
    <base>cppmcp::apps::IUiResourceReviewer</base>
    <member kind="function">
      <type></type>
      <name>LintUiResourceReviewer</name>
      <anchorfile>classcppmcp_1_1apps_1_1LintUiResourceReviewer.html</anchorfile>
      <anchor>a99cd22e03d66a942d4682ecabb247472</anchor>
      <arglist>(std::size_t max_bytes=8 *1024 *1024)</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>review</name>
      <anchorfile>classcppmcp_1_1apps_1_1LintUiResourceReviewer.html</anchorfile>
      <anchor>a6f818f2fa88007f9f0dfb4c1f1d4a243</anchor>
      <arglist>(const UiLaunch &amp;launch) override</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::transport::McpHttpHandler</name>
    <filename>classcppmcp_1_1transport_1_1McpHttpHandler.html</filename>
    <member kind="function">
      <type></type>
      <name>McpHttpHandler</name>
      <anchorfile>classcppmcp_1_1transport_1_1McpHttpHandler.html</anchorfile>
      <anchor>a7a201a211d4ef42bcabbb0c3747d673e</anchor>
      <arglist>(Server &amp;server, HttpHandlerOptions options={}, std::optional&lt; OAuthResourceOptions &gt; oauth=std::nullopt)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>handle</name>
      <anchorfile>classcppmcp_1_1transport_1_1McpHttpHandler.html</anchorfile>
      <anchor>af25c148afe7bf7feec0e08b4e17440f3</anchor>
      <arglist>(const std::shared_ptr&lt; IHttpExchange &gt; &amp;exchange) const</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::client::MemoryTokenStore</name>
    <filename>classcppmcp_1_1client_1_1MemoryTokenStore.html</filename>
    <base>cppmcp::client::ITokenStore</base>
    <member kind="function">
      <type>std::optional&lt; OAuthToken &gt;</type>
      <name>get</name>
      <anchorfile>classcppmcp_1_1client_1_1MemoryTokenStore.html</anchorfile>
      <anchor>a06be509451120eb1ded426454d7d7a09</anchor>
      <arglist>(const OAuthTokenKey &amp;key) const override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>put</name>
      <anchorfile>classcppmcp_1_1client_1_1MemoryTokenStore.html</anchorfile>
      <anchor>ad6aef9c3295ed2e4dee57ff9f595d13d</anchor>
      <arglist>(const OAuthTokenKey &amp;key, const OAuthToken &amp;token) override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>erase</name>
      <anchorfile>classcppmcp_1_1client_1_1MemoryTokenStore.html</anchorfile>
      <anchor>ac135ab0457c2b65f899151215076f897</anchor>
      <arglist>(const OAuthTokenKey &amp;key) override</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; OAuthClientRegistration &gt;</type>
      <name>get_registration</name>
      <anchorfile>classcppmcp_1_1client_1_1MemoryTokenStore.html</anchorfile>
      <anchor>ac0f4869af13a51902b0d9e57c229d1a8</anchor>
      <arglist>(std::string_view issuer) const override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>put_registration</name>
      <anchorfile>classcppmcp_1_1client_1_1MemoryTokenStore.html</anchorfile>
      <anchor>a6d01a2b4c929c575b9b39c921f1dd3c8</anchor>
      <arglist>(std::string issuer, OAuthClientRegistration registration) override</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::core::MemoryTransport</name>
    <filename>classcppmcp_1_1core_1_1MemoryTransport.html</filename>
    <base>cppmcp::core::ITransport</base>
    <member kind="function">
      <type>void</type>
      <name>start</name>
      <anchorfile>classcppmcp_1_1core_1_1MemoryTransport.html</anchorfile>
      <anchor>af69e82ba3b5a0b2d41ab344d1d3a684c</anchor>
      <arglist>() override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>send</name>
      <anchorfile>classcppmcp_1_1core_1_1MemoryTransport.html</anchorfile>
      <anchor>a2de68d30b99e340fc6d6df676372d853</anchor>
      <arglist>(const Message &amp;message) override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>close</name>
      <anchorfile>classcppmcp_1_1core_1_1MemoryTransport.html</anchorfile>
      <anchor>a69c946bd39cc8ff0854a689f336f3f5f</anchor>
      <arglist>() override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>connect</name>
      <anchorfile>classcppmcp_1_1core_1_1MemoryTransport.html</anchorfile>
      <anchor>a887901131ca7e0d740e7000388c425cd</anchor>
      <arglist>(const std::shared_ptr&lt; MemoryTransport &gt; &amp;peer)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>deliver</name>
      <anchorfile>classcppmcp_1_1core_1_1MemoryTransport.html</anchorfile>
      <anchor>a3342117d25c3e5b1fc0e009ddef0971c</anchor>
      <arglist>(const Message &amp;message)</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>closed</name>
      <anchorfile>classcppmcp_1_1core_1_1MemoryTransport.html</anchorfile>
      <anchor>a854baded85071c241e75ec86ee293ba8</anchor>
      <arglist>() const</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::net::NetworkPolicy</name>
    <filename>structcppmcp_1_1net_1_1NetworkPolicy.html</filename>
    <member kind="variable">
      <type>bool</type>
      <name>require_https</name>
      <anchorfile>structcppmcp_1_1net_1_1NetworkPolicy.html</anchorfile>
      <anchor>a7bcc854a56062d88405e345cc6c4e91e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>allow_http_loopback</name>
      <anchorfile>structcppmcp_1_1net_1_1NetworkPolicy.html</anchorfile>
      <anchor>a75c7654de417ccb499c0647761dc4704</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>allow_ipv4_mapped</name>
      <anchorfile>structcppmcp_1_1net_1_1NetworkPolicy.html</anchorfile>
      <anchor>a7c45599b09a755396a168694b5e5c65d</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>block_private_ranges</name>
      <anchorfile>structcppmcp_1_1net_1_1NetworkPolicy.html</anchorfile>
      <anchor>ae55b8f0efd38d7f05685eddb776dad3b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>follow_redirects</name>
      <anchorfile>structcppmcp_1_1net_1_1NetworkPolicy.html</anchorfile>
      <anchor>af6dc649b0ee03e0de36fd8a46928431c</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_response_bytes</name>
      <anchorfile>structcppmcp_1_1net_1_1NetworkPolicy.html</anchorfile>
      <anchor>a4d49fd3ab4b95bf37b8b3947ad029fc8</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>connect_timeout</name>
      <anchorfile>structcppmcp_1_1net_1_1NetworkPolicy.html</anchorfile>
      <anchor>aed60cc7b9f94d9924c36b6626e102b40</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>read_timeout</name>
      <anchorfile>structcppmcp_1_1net_1_1NetworkPolicy.html</anchorfile>
      <anchor>a95bf544f8e721f40ca3d807a7b10fc37</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>allowed_hosts</name>
      <anchorfile>structcppmcp_1_1net_1_1NetworkPolicy.html</anchorfile>
      <anchor>a572d66bdf2e7d436e908f2ad8fbe141a</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::core::Notification</name>
    <filename>structcppmcp_1_1core_1_1Notification.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>method</name>
      <anchorfile>structcppmcp_1_1core_1_1Notification.html</anchorfile>
      <anchor>ab16c1570a996fff0e0993c7096a07faa</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>Json</type>
      <name>params</name>
      <anchorfile>structcppmcp_1_1core_1_1Notification.html</anchorfile>
      <anchor>a76196c3d979e4d0d2f704c7be3031495</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::client::OAuthClientRegistration</name>
    <filename>structcppmcp_1_1client_1_1OAuthClientRegistration.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>client_id</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthClientRegistration.html</anchorfile>
      <anchor>ab76de00f39aa6ec5ab7702708b833fec</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>client_secret</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthClientRegistration.html</anchorfile>
      <anchor>ab5fd8581fd1c05e65c837c7855ab0a95</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>token_endpoint_auth_method</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthClientRegistration.html</anchorfile>
      <anchor>ab59bdf364d0f33d68f6a2dfa436db681</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::client::OAuthError</name>
    <filename>classcppmcp_1_1client_1_1OAuthError.html</filename>
    <member kind="function">
      <type></type>
      <name>OAuthError</name>
      <anchorfile>classcppmcp_1_1client_1_1OAuthError.html</anchorfile>
      <anchor>a7485fa7db41622299ece527bd374dab0</anchor>
      <arglist>(std::string reason, std::string message)</arglist>
    </member>
    <member kind="function">
      <type>const std::string &amp;</type>
      <name>reason</name>
      <anchorfile>classcppmcp_1_1client_1_1OAuthError.html</anchorfile>
      <anchor>ae7e246157b0b2e9d8f35e773fc4ddaab</anchor>
      <arglist>() const noexcept</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::client::OAuthProvider</name>
    <filename>classcppmcp_1_1client_1_1OAuthProvider.html</filename>
    <base>cppmcp::IAuthProvider</base>
    <member kind="function">
      <type></type>
      <name>OAuthProvider</name>
      <anchorfile>classcppmcp_1_1client_1_1OAuthProvider.html</anchorfile>
      <anchor>a01033e5858388b7869f12fc667df3003</anchor>
      <arglist>(OAuthProviderOptions options)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>~OAuthProvider</name>
      <anchorfile>classcppmcp_1_1client_1_1OAuthProvider.html</anchorfile>
      <anchor>a534dbf0395e3482b066e8ff56894e0d2</anchor>
      <arglist>() override</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>OAuthProvider</name>
      <anchorfile>classcppmcp_1_1client_1_1OAuthProvider.html</anchorfile>
      <anchor>ab65611277db711701abb7b5b46ce5cf5</anchor>
      <arglist>(const OAuthProvider &amp;)=delete</arglist>
    </member>
    <member kind="function">
      <type>OAuthProvider &amp;</type>
      <name>operator=</name>
      <anchorfile>classcppmcp_1_1client_1_1OAuthProvider.html</anchorfile>
      <anchor>a56f4c7fd0190439579e99d48c6b75445</anchor>
      <arglist>(const OAuthProvider &amp;)=delete</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>apply</name>
      <anchorfile>classcppmcp_1_1client_1_1OAuthProvider.html</anchorfile>
      <anchor>ad3970332afada50d1feaeb1854876142</anchor>
      <arglist>(transport::Headers &amp;headers) override</arglist>
    </member>
    <member kind="function">
      <type>AuthAction</type>
      <name>on_challenge</name>
      <anchorfile>classcppmcp_1_1client_1_1OAuthProvider.html</anchorfile>
      <anchor>a04b405de90adf785dcb6a0fe6da2c181</anchor>
      <arglist>(const AuthChallenge &amp;challenge) override</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::client::OAuthProviderOptions</name>
    <filename>structcppmcp_1_1client_1_1OAuthProviderOptions.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>resource_url</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>ab58ae1b8fc1913ad1e266ba0a9ebc478</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>client_id</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>a836599ae38fe36dd6273f78efbda418f</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>client_secret</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>a50b437b2d9d7eb792c74ee9d38dacee3</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>client_secret_auth_method</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>a603d92bbb48b7a0e33477099b817a792</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>cimd_url</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>a5a7a31b4afe8f9a06aaf6937bf35ffb5</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>client_name</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>aa2c6e814c2e752dabd04f675332a20a8</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>grant_type</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>aa54437eb5cea6ce08dcab664b3fa2521</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>private_key_file</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>a10357b2dfae214d2155dd68ae1d5a25b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>private_key_algorithm</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>a7f4bb8ebba811099be192d57f348da45</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>private_key_kid</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>a9a1adde97c547d4091128b0b100c6094</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>launcher</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>a323d2faccb534e008d4648079c8c5cc0</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>unsigned short</type>
      <name>redirect_port</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>a17a34677541c45cbe208494d3e57a305</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>enable_dcr</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>aae2f01f1c8f288dc4b341258ac918a5e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>allow_insecure_loopback</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>ad0dae5ac89f8674b72b75c57d998709a</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>step_up_limit</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>a9ad18c44127def151e79dfa6803793b8</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>auth::ScopeSet</type>
      <name>requested_scopes</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>a76ec679f697609ba19dc7fb66fb37b50</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>net::NetworkPolicy</type>
      <name>network_policy</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>a9b1402a7fb9dfeee5afad0d06a13c65c</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::shared_ptr&lt; ITokenStore &gt;</type>
      <name>token_store</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>a0400b48b66163d8fd45d9563e159b4a9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::shared_ptr&lt; ClientRegistrationStore &gt;</type>
      <name>registrations</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>a96c1f36302fa8e9f8b0cfa48d8acc68c</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::shared_ptr&lt; IClientInfoPrompt &gt;</type>
      <name>registration_prompt</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>aae40880c2bd3cf74af3c0ad30c95badd</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; std::string(const std::vector&lt; std::string &gt; &amp;)&gt;</type>
      <name>authorization_server_selector</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>a64eaef13fc5ae4b0ac0b3e7e0b463c3b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::shared_ptr&lt; IUserAgentLauncher &gt;</type>
      <name>user_agent_launcher</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>af1e9ec5588346e99c42370b67407d1dd</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; void(std::string_view)&gt;</type>
      <name>event_handler</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthProviderOptions.html</anchorfile>
      <anchor>ab1227eb9b1c7b7ea947c939c42731a4d</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::transport::OAuthResourceOptions</name>
    <filename>structcppmcp_1_1transport_1_1OAuthResourceOptions.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>resource</name>
      <anchorfile>structcppmcp_1_1transport_1_1OAuthResourceOptions.html</anchorfile>
      <anchor>ab6cc685863104569c5192d61cc9ba035</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>authorization_servers</name>
      <anchorfile>structcppmcp_1_1transport_1_1OAuthResourceOptions.html</anchorfile>
      <anchor>a79b96bdbea69b964500cb461253c95c7</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>scopes_supported</name>
      <anchorfile>structcppmcp_1_1transport_1_1OAuthResourceOptions.html</anchorfile>
      <anchor>a2a5e5eb6da343b40ec7e47a587ebe117</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>resource_name</name>
      <anchorfile>structcppmcp_1_1transport_1_1OAuthResourceOptions.html</anchorfile>
      <anchor>ad5bd3b2cbb3f73d67a81f3b896251e5c</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>resource_documentation</name>
      <anchorfile>structcppmcp_1_1transport_1_1OAuthResourceOptions.html</anchorfile>
      <anchor>a208ca5db68758e2a515df8d093ad6238</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>bearer_methods_supported</name>
      <anchorfile>structcppmcp_1_1transport_1_1OAuthResourceOptions.html</anchorfile>
      <anchor>ade8d8f32d12b59338cd9f1e95945bd14</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>omit_resource_metadata_parameter</name>
      <anchorfile>structcppmcp_1_1transport_1_1OAuthResourceOptions.html</anchorfile>
      <anchor>a2e7b030a65439ecb2c34a68f8604cbe7</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::seconds</type>
      <name>jwks_min_refresh</name>
      <anchorfile>structcppmcp_1_1transport_1_1OAuthResourceOptions.html</anchorfile>
      <anchor>addaabefad288921f5d81bee09df38e74</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>filter_listings</name>
      <anchorfile>structcppmcp_1_1transport_1_1OAuthResourceOptions.html</anchorfile>
      <anchor>a61394f9c88db70f0ff6d69b8104339b6</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>auth::ScopeSet</type>
      <name>required_scopes</name>
      <anchorfile>structcppmcp_1_1transport_1_1OAuthResourceOptions.html</anchorfile>
      <anchor>a3dba0b5b870dd0ff6e295468e1b83224</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>auth::ScopeHierarchy</type>
      <name>scope_hierarchy</name>
      <anchorfile>structcppmcp_1_1transport_1_1OAuthResourceOptions.html</anchorfile>
      <anchor>a802ccf65b3c844f57875424174172c49</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::client::OAuthToken</name>
    <filename>structcppmcp_1_1client_1_1OAuthToken.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>access_token</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthToken.html</anchorfile>
      <anchor>ac9dfae917c231131cca06fd6b30f1d4b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>token_type</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthToken.html</anchorfile>
      <anchor>a507968deaa7c9833cd8f04ca561ff041</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>refresh_token</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthToken.html</anchorfile>
      <anchor>a4103896dc4325991bd619985ce52dab4</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>auth::ScopeSet</type>
      <name>scopes</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthToken.html</anchorfile>
      <anchor>a7a7e00436fe6b9d3d13f292a525d5af9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::system_clock::time_point</type>
      <name>expires_at</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthToken.html</anchorfile>
      <anchor>af06062ad367981725316a8338fe64a10</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::client::OAuthTokenKey</name>
    <filename>structcppmcp_1_1client_1_1OAuthTokenKey.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>issuer</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthTokenKey.html</anchorfile>
      <anchor>a380603b4e50b41f5afd70e7e50e08e64</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>resource</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthTokenKey.html</anchorfile>
      <anchor>a14436e194ac097e1a351df773d1b69c4</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>client_id</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthTokenKey.html</anchorfile>
      <anchor>afb47c62ecb3690aff0241c94c5fead7c</anchor>
      <arglist></arglist>
    </member>
    <member kind="friend">
      <type>friend bool</type>
      <name>operator&lt;</name>
      <anchorfile>structcppmcp_1_1client_1_1OAuthTokenKey.html</anchorfile>
      <anchor>a441ed3469d2617c44ac8226e4e219fe7</anchor>
      <arglist>(const OAuthTokenKey &amp;left, const OAuthTokenKey &amp;right)</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::transport::PeerInfo</name>
    <filename>structcppmcp_1_1transport_1_1PeerInfo.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>remote_address</name>
      <anchorfile>structcppmcp_1_1transport_1_1PeerInfo.html</anchorfile>
      <anchor>af21b214de273139d510628b55ebf4daf</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::apps::PermissionsPolicy</name>
    <filename>structcppmcp_1_1apps_1_1PermissionsPolicy.html</filename>
    <member kind="variable">
      <type>bool</type>
      <name>camera</name>
      <anchorfile>structcppmcp_1_1apps_1_1PermissionsPolicy.html</anchorfile>
      <anchor>a252f1d1a2496ac20d1f62f6ceec269f9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>microphone</name>
      <anchorfile>structcppmcp_1_1apps_1_1PermissionsPolicy.html</anchorfile>
      <anchor>a7fcaf79b4edafb216c251dcf2008f5b2</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>geolocation</name>
      <anchorfile>structcppmcp_1_1apps_1_1PermissionsPolicy.html</anchorfile>
      <anchor>a84e622c33eb0673e17a3ed7e5e85a7c4</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>clipboard_write</name>
      <anchorfile>structcppmcp_1_1apps_1_1PermissionsPolicy.html</anchorfile>
      <anchor>a99af00a7116205b95481addf8485db7d</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::apps::PipeViewChannel</name>
    <filename>classcppmcp_1_1apps_1_1PipeViewChannel.html</filename>
    <base>cppmcp::apps::IViewChannel</base>
    <member kind="function">
      <type></type>
      <name>PipeViewChannel</name>
      <anchorfile>classcppmcp_1_1apps_1_1PipeViewChannel.html</anchorfile>
      <anchor>a9522f2e6e590edcfdc90a8aa086a7842</anchor>
      <arglist>(int read_fd, int write_fd)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>~PipeViewChannel</name>
      <anchorfile>classcppmcp_1_1apps_1_1PipeViewChannel.html</anchorfile>
      <anchor>adb062e83035d73bb50bb45b5675e182f</anchor>
      <arglist>() override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>send</name>
      <anchorfile>classcppmcp_1_1apps_1_1PipeViewChannel.html</anchorfile>
      <anchor>a483f78a585e41b2713f1e27539a2e226</anchor>
      <arglist>(const nlohmann::json &amp;message) override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>on_message</name>
      <anchorfile>classcppmcp_1_1apps_1_1PipeViewChannel.html</anchorfile>
      <anchor>a334cdaa717857d52e7749c681f2da0dd</anchor>
      <arglist>(std::function&lt; void(const nlohmann::json &amp;)&gt; callback) override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>close</name>
      <anchorfile>classcppmcp_1_1apps_1_1PipeViewChannel.html</anchorfile>
      <anchor>acbc1b39939374af080e54dc1ef780903</anchor>
      <arglist>() override</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::examples::PromptArgument</name>
    <filename>structcppmcp_1_1examples_1_1PromptArgument.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>name</name>
      <anchorfile>structcppmcp_1_1examples_1_1PromptArgument.html</anchorfile>
      <anchor>a3a91d1181250f3cc6c3c7e54dea6bdaa</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>description</name>
      <anchorfile>structcppmcp_1_1examples_1_1PromptArgument.html</anchorfile>
      <anchor>a21409043bbae23bc5dc768e5bd0e6334</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>required</name>
      <anchorfile>structcppmcp_1_1examples_1_1PromptArgument.html</anchorfile>
      <anchor>afc0a09d74ceed811c8c479115994db1d</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>title</name>
      <anchorfile>structcppmcp_1_1examples_1_1PromptArgument.html</anchorfile>
      <anchor>a2e63f0122d340b9559238799f79a3825</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::shared_ptr&lt; const class ICompletionProvider &gt;</type>
      <name>completion_provider</name>
      <anchorfile>structcppmcp_1_1examples_1_1PromptArgument.html</anchorfile>
      <anchor>a9c9979f2c246bfad25712fb2f782182b</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::examples::PromptBuilder</name>
    <filename>classcppmcp_1_1examples_1_1PromptBuilder.html</filename>
    <member kind="function">
      <type></type>
      <name>PromptBuilder</name>
      <anchorfile>classcppmcp_1_1examples_1_1PromptBuilder.html</anchorfile>
      <anchor>a650ad40a8a5fbed21fa134efeeb7d610</anchor>
      <arglist>(FeatureRegistry &amp;registry, std::string name)</arglist>
    </member>
    <member kind="function">
      <type>PromptBuilder &amp;</type>
      <name>title</name>
      <anchorfile>classcppmcp_1_1examples_1_1PromptBuilder.html</anchorfile>
      <anchor>a560217ce629e95fc11bf4d59a29c7a3c</anchor>
      <arglist>(std::string value)</arglist>
    </member>
    <member kind="function">
      <type>PromptBuilder &amp;</type>
      <name>description</name>
      <anchorfile>classcppmcp_1_1examples_1_1PromptBuilder.html</anchorfile>
      <anchor>a2aed57dece43430cdefb9ecae0805d8e</anchor>
      <arglist>(std::string value)</arglist>
    </member>
    <member kind="function">
      <type>PromptBuilder &amp;</type>
      <name>icons</name>
      <anchorfile>classcppmcp_1_1examples_1_1PromptBuilder.html</anchorfile>
      <anchor>a303e32e64a651caa787abf84b3834ba3</anchor>
      <arglist>(Json value)</arglist>
    </member>
    <member kind="function">
      <type>PromptBuilder &amp;</type>
      <name>requires_scopes</name>
      <anchorfile>classcppmcp_1_1examples_1_1PromptBuilder.html</anchorfile>
      <anchor>a7f139b5dc55da60871a7a27ec9fe112c</anchor>
      <arglist>(auth::ScopeSet scopes)</arglist>
    </member>
    <member kind="function">
      <type>PromptBuilder &amp;</type>
      <name>requires_scopes</name>
      <anchorfile>classcppmcp_1_1examples_1_1PromptBuilder.html</anchorfile>
      <anchor>ad6cd1c903f0572cf377b5a704044387e</anchor>
      <arglist>(auth::DynamicScopeRequirements requirements)</arglist>
    </member>
    <member kind="function">
      <type>PromptBuilder &amp;</type>
      <name>argument</name>
      <anchorfile>classcppmcp_1_1examples_1_1PromptBuilder.html</anchorfile>
      <anchor>a610a06eced51c7ad3901f89f75fdbea9</anchor>
      <arglist>(std::string name, std::string title, std::string description, bool required, std::shared_ptr&lt; const ICompletionProvider &gt; completion={})</arglist>
    </member>
    <member kind="function">
      <type>PromptBuilder &amp;</type>
      <name>handler</name>
      <anchorfile>classcppmcp_1_1examples_1_1PromptBuilder.html</anchorfile>
      <anchor>a4a2c13fd4af2385add969c0695e990c7</anchor>
      <arglist>(std::function&lt; std::variant&lt; PromptResult, InputRequired &gt;(const CallContext &amp;, const Json &amp;)&gt; callback)</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::examples::PromptDefinition</name>
    <filename>structcppmcp_1_1examples_1_1PromptDefinition.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>name</name>
      <anchorfile>structcppmcp_1_1examples_1_1PromptDefinition.html</anchorfile>
      <anchor>a2f82a03aaec53acf8aee07a920cb2288</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>title</name>
      <anchorfile>structcppmcp_1_1examples_1_1PromptDefinition.html</anchorfile>
      <anchor>a8396d382eaac52669c5d05383c52dbcd</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>description</name>
      <anchorfile>structcppmcp_1_1examples_1_1PromptDefinition.html</anchorfile>
      <anchor>ad2c536b7fc4796ba5e281250103defc8</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; PromptArgument &gt;</type>
      <name>arguments</name>
      <anchorfile>structcppmcp_1_1examples_1_1PromptDefinition.html</anchorfile>
      <anchor>a31f323da839321f36ca3704275c9a88d</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>Json</type>
      <name>icons</name>
      <anchorfile>structcppmcp_1_1examples_1_1PromptDefinition.html</anchorfile>
      <anchor>a374572905e50509dc3444b4360b222fc</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>auth::ScopeSet</type>
      <name>required_scopes</name>
      <anchorfile>structcppmcp_1_1examples_1_1PromptDefinition.html</anchorfile>
      <anchor>a1888309e4b84adb5b6e888d24adbad91</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>auth::DynamicScopeRequirements</type>
      <name>dynamic_scope_requirements</name>
      <anchorfile>structcppmcp_1_1examples_1_1PromptDefinition.html</anchorfile>
      <anchor>ad6b1ef856d4f55df51dae84ad0b2468b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; Json(const Json &amp;arguments)&gt;</type>
      <name>render</name>
      <anchorfile>structcppmcp_1_1examples_1_1PromptDefinition.html</anchorfile>
      <anchor>a73f16759b91956f24da6af3b8b7c283a</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; Json(const Json &amp;arguments, ToolContext &amp;context)&gt;</type>
      <name>context_render</name>
      <anchorfile>structcppmcp_1_1examples_1_1PromptDefinition.html</anchorfile>
      <anchor>a4d037148a53fd7e025b3dbcab6dd8902</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; std::variant&lt; PromptResult, InputRequired &gt;(const ToolContext &amp;, const Json &amp;)&gt;</type>
      <name>typed_handler</name>
      <anchorfile>structcppmcp_1_1examples_1_1PromptDefinition.html</anchorfile>
      <anchor>a1f3a8e4550b1efc08c75725435cdf2e9</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::PromptResult</name>
    <filename>structcppmcp_1_1PromptResult.html</filename>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>payload</name>
      <anchorfile>structcppmcp_1_1PromptResult.html</anchorfile>
      <anchor>a49613b7e9ba1f9c3f630d8fb204c6774</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::core::ProtocolVersion</name>
    <filename>structcppmcp_1_1core_1_1ProtocolVersion.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>value</name>
      <anchorfile>structcppmcp_1_1core_1_1ProtocolVersion.html</anchorfile>
      <anchor>ad376cea21fb54bc9787daaad2759873a</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>ProtocolEra</type>
      <name>era</name>
      <anchorfile>structcppmcp_1_1core_1_1ProtocolVersion.html</anchorfile>
      <anchor>aea575068c466b96f4ce8bb53d798ef23</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::ReadResult</name>
    <filename>structcppmcp_1_1ReadResult.html</filename>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>payload</name>
      <anchorfile>structcppmcp_1_1ReadResult.html</anchorfile>
      <anchor>aec1eae54d19ee385b6c922077bbf1ef5</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::RedactingLogger</name>
    <filename>classcppmcp_1_1RedactingLogger.html</filename>
    <base>cppmcp::ILogger</base>
    <member kind="function">
      <type></type>
      <name>RedactingLogger</name>
      <anchorfile>classcppmcp_1_1RedactingLogger.html</anchorfile>
      <anchor>afbfde29622e73a8ee761c3812583b285</anchor>
      <arglist>(std::shared_ptr&lt; ILogger &gt; delegate)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>log</name>
      <anchorfile>classcppmcp_1_1RedactingLogger.html</anchorfile>
      <anchor>a172e9fb2eb93db5f35ed068c2f33ed26</anchor>
      <arglist>(Level level, std::string_view message, const std::map&lt; std::string, std::string &gt; &amp;fields={}) override</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::core::Request</name>
    <filename>structcppmcp_1_1core_1_1Request.html</filename>
    <member kind="variable">
      <type>RequestId</type>
      <name>id</name>
      <anchorfile>structcppmcp_1_1core_1_1Request.html</anchorfile>
      <anchor>a65b5c92fc0824dbebeb0fd39ec7ffba9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>method</name>
      <anchorfile>structcppmcp_1_1core_1_1Request.html</anchorfile>
      <anchor>a08e2b508e5baa6b3fcc33f3f7e753098</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>Json</type>
      <name>params</name>
      <anchorfile>structcppmcp_1_1core_1_1Request.html</anchorfile>
      <anchor>a2afbb954cc019494e176b8a30cb2638d</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::core::RequestStateBinding</name>
    <filename>structcppmcp_1_1core_1_1RequestStateBinding.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>method</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateBinding.html</anchorfile>
      <anchor>a96419d6f2cb81d32bb97e10459451acf</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>name</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateBinding.html</anchorfile>
      <anchor>ae860f22d05e4c1866425d347a5ef3240</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>params</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateBinding.html</anchorfile>
      <anchor>a81d3642eef2d9f6d6b2430b51a5540e5</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>subject</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateBinding.html</anchorfile>
      <anchor>aec706e08f59bf84c756dcc44ac20b6ae</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>private_payload</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateBinding.html</anchorfile>
      <anchor>a01cf19f9f90cf9b85e4b7bc7ff6c918a</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>input_request_ids</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateBinding.html</anchorfile>
      <anchor>a130f9ff82867e0ccfc3c59410837bc07</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>round</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateBinding.html</anchorfile>
      <anchor>a90321840d69b1ad2e6e6f07de9bfc132</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::core::RequestStateClaims</name>
    <filename>structcppmcp_1_1core_1_1RequestStateClaims.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>method</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateClaims.html</anchorfile>
      <anchor>a38eafaf0b459aa560c4ed018ee388fb9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>name</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateClaims.html</anchorfile>
      <anchor>af8efd83a3b60f9f9480e2f013b1002e8</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>subject</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateClaims.html</anchorfile>
      <anchor>a57ed9e6ac7cd5726e18d34537683c836</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>private_payload</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateClaims.html</anchorfile>
      <anchor>a394a02f14c5dd993b08a27c44205ccc7</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>input_request_ids</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateClaims.html</anchorfile>
      <anchor>a2256f1ae8b31a0c37e34d37b94d81daa</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>round</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateClaims.html</anchorfile>
      <anchor>a2a216ca1ef035992291502eb16684fc9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::int64_t</type>
      <name>issued_at</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateClaims.html</anchorfile>
      <anchor>a8aa6981bf6d29b50f7d291287ab7cce1</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::int64_t</type>
      <name>expires_at</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateClaims.html</anchorfile>
      <anchor>a5f124c1e407a6c1be316f26cf69932fd</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::core::RequestStateKey</name>
    <filename>structcppmcp_1_1core_1_1RequestStateKey.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>id</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateKey.html</anchorfile>
      <anchor>a3d783e58873445ef7469800b065ba7c9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>secret_hex</name>
      <anchorfile>structcppmcp_1_1core_1_1RequestStateKey.html</anchorfile>
      <anchor>a8463d569d61b1869dfe74275a71a26d2</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::auth::RequestView</name>
    <filename>structcppmcp_1_1auth_1_1RequestView.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>method</name>
      <anchorfile>structcppmcp_1_1auth_1_1RequestView.html</anchorfile>
      <anchor>a76c8126347dc534235f56f39fef8f0dc</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>name</name>
      <anchorfile>structcppmcp_1_1auth_1_1RequestView.html</anchorfile>
      <anchor>a132a1a377db5043696f9db8537201df4</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>uri</name>
      <anchorfile>structcppmcp_1_1auth_1_1RequestView.html</anchorfile>
      <anchor>a4e057860c974da0fdc9fb48ef70802d5</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>arguments</name>
      <anchorfile>structcppmcp_1_1auth_1_1RequestView.html</anchorfile>
      <anchor>abcfde580c02237c79a468d04449b669d</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>params</name>
      <anchorfile>structcppmcp_1_1auth_1_1RequestView.html</anchorfile>
      <anchor>a2bcd0827cc281b38a5fd06462d56ff7d</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::examples::ResourceBuilder</name>
    <filename>classcppmcp_1_1examples_1_1ResourceBuilder.html</filename>
    <member kind="function">
      <type></type>
      <name>ResourceBuilder</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceBuilder.html</anchorfile>
      <anchor>afc53ede20bab99397c7462c9d7795177</anchor>
      <arglist>(FeatureRegistry &amp;registry, std::string uri)</arglist>
    </member>
    <member kind="function">
      <type>ResourceBuilder &amp;</type>
      <name>name</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceBuilder.html</anchorfile>
      <anchor>a011698972585595edc18f50817dc398d</anchor>
      <arglist>(std::string value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceBuilder &amp;</type>
      <name>title</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceBuilder.html</anchorfile>
      <anchor>a56555322cf72ae378927e25e4fa1e5f0</anchor>
      <arglist>(std::string value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceBuilder &amp;</type>
      <name>description</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceBuilder.html</anchorfile>
      <anchor>ad415121a1f7183f4f594ed6aec8d4947</anchor>
      <arglist>(std::string value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceBuilder &amp;</type>
      <name>mime_type</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceBuilder.html</anchorfile>
      <anchor>ac5125d3057eb06f087f24014047d12fe</anchor>
      <arglist>(std::string value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceBuilder &amp;</type>
      <name>size</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceBuilder.html</anchorfile>
      <anchor>a57c4c3bae42fc7007a3468cd538c7286</anchor>
      <arglist>(std::size_t value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceBuilder &amp;</type>
      <name>icons</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceBuilder.html</anchorfile>
      <anchor>ad7eef519c58fd26eeea7a25d22049fb6</anchor>
      <arglist>(Json value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceBuilder &amp;</type>
      <name>annotations</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceBuilder.html</anchorfile>
      <anchor>a55c314926850ea31eeedddba4d3061c1</anchor>
      <arglist>(Json value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceBuilder &amp;</type>
      <name>meta</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceBuilder.html</anchorfile>
      <anchor>a6f672b502798772296433f62c77ec908</anchor>
      <arglist>(Json value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceBuilder &amp;</type>
      <name>cache_hint</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceBuilder.html</anchorfile>
      <anchor>adc9f77fdc33bd5442f05814a26d3e664</anchor>
      <arglist>(CacheHint value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceBuilder &amp;</type>
      <name>requires_scopes</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceBuilder.html</anchorfile>
      <anchor>a46d28f2081700bdd4b3ffe38efbfe0b7</anchor>
      <arglist>(auth::ScopeSet scopes)</arglist>
    </member>
    <member kind="function">
      <type>ResourceBuilder &amp;</type>
      <name>requires_scopes</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceBuilder.html</anchorfile>
      <anchor>a640a547500702f37da116806df1c92f9</anchor>
      <arglist>(auth::DynamicScopeRequirements requirements)</arglist>
    </member>
    <member kind="function">
      <type>ResourceBuilder &amp;</type>
      <name>handler</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceBuilder.html</anchorfile>
      <anchor>ac707fbb52d088333164dd882b8f39f54</anchor>
      <arglist>(std::function&lt; std::variant&lt; ReadResult, InputRequired &gt;(const CallContext &amp;)&gt; callback)</arglist>
    </member>
    <member kind="friend" protection="private">
      <type>friend class</type>
      <name>ResourceTemplateBuilder</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceBuilder.html</anchorfile>
      <anchor>addadc3f441c5d57f4c4d5c49896e5dd5</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::examples::ResourceContent</name>
    <filename>structcppmcp_1_1examples_1_1ResourceContent.html</filename>
    <member kind="variable">
      <type>std::optional&lt; std::string &gt;</type>
      <name>text</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceContent.html</anchorfile>
      <anchor>a5bd45859ccde217c0fc9673b86ce0d71</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::optional&lt; std::string &gt;</type>
      <name>blob_base64</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceContent.html</anchorfile>
      <anchor>aec3c3cb7212f285e9089c71831af9604</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::optional&lt; std::string &gt;</type>
      <name>mime_type</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceContent.html</anchorfile>
      <anchor>a95ec304b3de5510ca2fca5f94ec3550c</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::examples::ResourceDefinition</name>
    <filename>structcppmcp_1_1examples_1_1ResourceDefinition.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>uri</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceDefinition.html</anchorfile>
      <anchor>a1648ecaccfb443b52c35761b2c0e2f6b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>name</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceDefinition.html</anchorfile>
      <anchor>ad07158655dc3e1e86ba26e8a3c9588fb</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>title</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceDefinition.html</anchorfile>
      <anchor>a5e70ba0a6d3973fa458591abe2f3a660</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>description</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceDefinition.html</anchorfile>
      <anchor>af648e4b16047b873bd4e56352159abb0</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>mime_type</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceDefinition.html</anchorfile>
      <anchor>aaa813edeb5731b74b2ebcbb8bda3f218</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; ResourceContent()&gt;</type>
      <name>read</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceDefinition.html</anchorfile>
      <anchor>a6e9d4f3ce40c6a60ac491a91465c55e5</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; Json(const std::string &amp;uri, ToolContext &amp;context)&gt;</type>
      <name>context_read</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceDefinition.html</anchorfile>
      <anchor>a5ae02ccbd39e955b3697f8db1c907ae5</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::optional&lt; std::size_t &gt;</type>
      <name>size</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceDefinition.html</anchorfile>
      <anchor>ab5963025ed6f4c88d7057445d468502e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>Json</type>
      <name>icons</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceDefinition.html</anchorfile>
      <anchor>a777a737893f232a8e5273a8d6df2c184</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>Json</type>
      <name>annotations</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceDefinition.html</anchorfile>
      <anchor>a2facd032c6849aa391b5285ec4cf64b4</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>Json</type>
      <name>meta</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceDefinition.html</anchorfile>
      <anchor>a7b5b24bb17b422c641252e7b62899bb7</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>auth::ScopeSet</type>
      <name>required_scopes</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceDefinition.html</anchorfile>
      <anchor>a49eec999f0cb01bc1d6c12c01b3667db</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>auth::DynamicScopeRequirements</type>
      <name>dynamic_scope_requirements</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceDefinition.html</anchorfile>
      <anchor>acfad4c6f128f121b16c0bfc0a75fb320</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::optional&lt; CacheHint &gt;</type>
      <name>cache_hint</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceDefinition.html</anchorfile>
      <anchor>ac09b45f457cc1c61d9c8112d5d28414a</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; std::variant&lt; ReadResult, InputRequired &gt;(ToolContext &amp;)&gt;</type>
      <name>typed_read</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceDefinition.html</anchorfile>
      <anchor>a2a1bf5140b1c098753310978228cadc3</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::examples::ResourceTemplateBuilder</name>
    <filename>classcppmcp_1_1examples_1_1ResourceTemplateBuilder.html</filename>
    <member kind="function">
      <type></type>
      <name>ResourceTemplateBuilder</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceTemplateBuilder.html</anchorfile>
      <anchor>a84ab4fb9be0aabc1425df46d08349dda</anchor>
      <arglist>(FeatureRegistry &amp;registry, std::string uri_template)</arglist>
    </member>
    <member kind="function">
      <type>ResourceTemplateBuilder &amp;</type>
      <name>name</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceTemplateBuilder.html</anchorfile>
      <anchor>a786b90316f82d88afebf28cce23cd83e</anchor>
      <arglist>(std::string value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceTemplateBuilder &amp;</type>
      <name>title</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceTemplateBuilder.html</anchorfile>
      <anchor>a64ca7665523ac04069d80a372d4b0357</anchor>
      <arglist>(std::string value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceTemplateBuilder &amp;</type>
      <name>description</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceTemplateBuilder.html</anchorfile>
      <anchor>a929c327941849cdcfff9a6b4005b4184</anchor>
      <arglist>(std::string value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceTemplateBuilder &amp;</type>
      <name>mime_type</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceTemplateBuilder.html</anchorfile>
      <anchor>ab0e552b71e5321f35b93d23a18a6dc63</anchor>
      <arglist>(std::string value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceTemplateBuilder &amp;</type>
      <name>size</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceTemplateBuilder.html</anchorfile>
      <anchor>a7711c8d04eb9fe78a2ec34f0c276df88</anchor>
      <arglist>(std::size_t value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceTemplateBuilder &amp;</type>
      <name>icons</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceTemplateBuilder.html</anchorfile>
      <anchor>a58ad877c82f7478547b7e3fe3a4dd262</anchor>
      <arglist>(Json value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceTemplateBuilder &amp;</type>
      <name>annotations</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceTemplateBuilder.html</anchorfile>
      <anchor>a6863719af14d3e2c7d22a6bb99caa8a2</anchor>
      <arglist>(Json value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceTemplateBuilder &amp;</type>
      <name>meta</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceTemplateBuilder.html</anchorfile>
      <anchor>ae2ea99089430b1512c3be4a0576bf609</anchor>
      <arglist>(Json value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceTemplateBuilder &amp;</type>
      <name>cache_hint</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceTemplateBuilder.html</anchorfile>
      <anchor>a9b6b9db2f9fd37bd138256166aa07ecb</anchor>
      <arglist>(CacheHint value)</arglist>
    </member>
    <member kind="function">
      <type>ResourceTemplateBuilder &amp;</type>
      <name>requires_scopes</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceTemplateBuilder.html</anchorfile>
      <anchor>adf254d98e45a237fe164aeba4e91adee</anchor>
      <arglist>(auth::ScopeSet scopes)</arglist>
    </member>
    <member kind="function">
      <type>ResourceTemplateBuilder &amp;</type>
      <name>requires_scopes</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceTemplateBuilder.html</anchorfile>
      <anchor>ab648833134c0ae788fbeee1b77b7e7e5</anchor>
      <arglist>(auth::DynamicScopeRequirements requirements)</arglist>
    </member>
    <member kind="function">
      <type>ResourceTemplateBuilder &amp;</type>
      <name>completion</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceTemplateBuilder.html</anchorfile>
      <anchor>a7ca7dd0f10163c9b5d1cb78c0e4226ac</anchor>
      <arglist>(std::string variable, std::shared_ptr&lt; const ICompletionProvider &gt; provider)</arglist>
    </member>
    <member kind="function">
      <type>ResourceTemplateBuilder &amp;</type>
      <name>handler</name>
      <anchorfile>classcppmcp_1_1examples_1_1ResourceTemplateBuilder.html</anchorfile>
      <anchor>aacc6de794818126ee0bb5f5d2085e4eb</anchor>
      <arglist>(std::function&lt; std::variant&lt; ReadResult, InputRequired &gt;(const CallContext &amp;, const core::UriTemplate::Variables &amp;)&gt; callback)</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::examples::ResourceTemplateDefinition</name>
    <filename>structcppmcp_1_1examples_1_1ResourceTemplateDefinition.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>uri_template</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceTemplateDefinition.html</anchorfile>
      <anchor>a966b200708084f63cc1e7510aa573970</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>name</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceTemplateDefinition.html</anchorfile>
      <anchor>a0d87c24b460f64fd52f58c3f5cae9d26</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>title</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceTemplateDefinition.html</anchorfile>
      <anchor>aa16669ccb222d85c6df9f57524f71163</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>description</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceTemplateDefinition.html</anchorfile>
      <anchor>ae08a11e7e2138ba4ed325103d448b58f</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>mime_type</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceTemplateDefinition.html</anchorfile>
      <anchor>a3945c4882986406e646607e8e9a1984e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; std::optional&lt; ResourceContent &gt;(const core::UriTemplate::Variables &amp;)&gt;</type>
      <name>read</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceTemplateDefinition.html</anchorfile>
      <anchor>af11e7a63687c0a23c0fae731770b9e3c</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::optional&lt; std::size_t &gt;</type>
      <name>size</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceTemplateDefinition.html</anchorfile>
      <anchor>a5dc3c83ac19bec2186ff86c00e265f1a</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>Json</type>
      <name>icons</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceTemplateDefinition.html</anchorfile>
      <anchor>a265d5b7fe7a48eb3ecc501dab0de61bf</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>Json</type>
      <name>annotations</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceTemplateDefinition.html</anchorfile>
      <anchor>af218b815471a37d4cc406ea68b9e5149</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>Json</type>
      <name>meta</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceTemplateDefinition.html</anchorfile>
      <anchor>ad043c171a7270910fad22a2d9b5f4329</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>auth::ScopeSet</type>
      <name>required_scopes</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceTemplateDefinition.html</anchorfile>
      <anchor>aca3f53c8915655238347313f69133c99</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>auth::DynamicScopeRequirements</type>
      <name>dynamic_scope_requirements</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceTemplateDefinition.html</anchorfile>
      <anchor>a002cfa5e822a9f151e9a9cb766ff1cea</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::optional&lt; CacheHint &gt;</type>
      <name>cache_hint</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceTemplateDefinition.html</anchorfile>
      <anchor>a52ea626afc9410068d1836fac94b334b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; std::variant&lt; ReadResult, InputRequired &gt;(ToolContext &amp;, const core::UriTemplate::Variables &amp;)&gt;</type>
      <name>typed_read</name>
      <anchorfile>structcppmcp_1_1examples_1_1ResourceTemplateDefinition.html</anchorfile>
      <anchor>a74019d24f5b3edc448cae4453d9406ad</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::core::ResultResponse</name>
    <filename>structcppmcp_1_1core_1_1ResultResponse.html</filename>
    <member kind="variable">
      <type>RequestId</type>
      <name>id</name>
      <anchorfile>structcppmcp_1_1core_1_1ResultResponse.html</anchorfile>
      <anchor>aa224e62e1211dae4d3ee8961e7e2c37c</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>Json</type>
      <name>result</name>
      <anchorfile>structcppmcp_1_1core_1_1ResultResponse.html</anchorfile>
      <anchor>a48f58db651e758092c7eaa7d77ee6e26</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::Root</name>
    <filename>structcppmcp_1_1Root.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>uri</name>
      <anchorfile>structcppmcp_1_1Root.html</anchorfile>
      <anchor>a46a429254b365ce47090449e0cb7ead5</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::optional&lt; std::string &gt;</type>
      <name>name</name>
      <anchorfile>structcppmcp_1_1Root.html</anchorfile>
      <anchor>aa8dbe40ad83331e496ee90af86fe09b5</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::core::RpcError</name>
    <filename>structcppmcp_1_1core_1_1RpcError.html</filename>
    <member kind="variable">
      <type>std::int32_t</type>
      <name>code</name>
      <anchorfile>structcppmcp_1_1core_1_1RpcError.html</anchorfile>
      <anchor>a69a5d9dbea292f1cede192dbdc9cc2b9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>message</name>
      <anchorfile>structcppmcp_1_1core_1_1RpcError.html</anchorfile>
      <anchor>a50de0b7ae9a93ce6eba0b4d00164898a</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::optional&lt; Json &gt;</type>
      <name>data</name>
      <anchorfile>structcppmcp_1_1core_1_1RpcError.html</anchorfile>
      <anchor>a691ab42decaf846123aa668ed64705f2</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::SamplingLimits</name>
    <filename>structcppmcp_1_1SamplingLimits.html</filename>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_tokens</name>
      <anchorfile>structcppmcp_1_1SamplingLimits.html</anchorfile>
      <anchor>ae9f9d82e39fbfec58cb17b64384286e8</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_messages</name>
      <anchorfile>structcppmcp_1_1SamplingLimits.html</anchorfile>
      <anchor>a668f3286f0c2ecddfe80d83b189bed81</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_message_bytes</name>
      <anchorfile>structcppmcp_1_1SamplingLimits.html</anchorfile>
      <anchor>a21a6d4ac282512b3f4e536418d3386a0</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>requests_per_minute</name>
      <anchorfile>structcppmcp_1_1SamplingLimits.html</anchorfile>
      <anchor>afa0fd47c8a02451535028c128dba86b9</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::SamplingRequest</name>
    <filename>structcppmcp_1_1SamplingRequest.html</filename>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>params</name>
      <anchorfile>structcppmcp_1_1SamplingRequest.html</anchorfile>
      <anchor>a77bd1709ffbea31f5f0373b05e03d17c</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::SamplingResult</name>
    <filename>structcppmcp_1_1SamplingResult.html</filename>
    <member kind="function" static="yes">
      <type>static SamplingResult</type>
      <name>text</name>
      <anchorfile>structcppmcp_1_1SamplingResult.html</anchorfile>
      <anchor>a81bab7b3406ffd39206d9af46b2bf16c</anchor>
      <arglist>(std::string text, std::string model, std::string stop_reason=&quot;endTurn&quot;)</arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>value</name>
      <anchorfile>structcppmcp_1_1SamplingResult.html</anchorfile>
      <anchor>a19b62153aec5cbfc3769c45439d5b946</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::core::SchemaValidationError</name>
    <filename>structcppmcp_1_1core_1_1SchemaValidationError.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>instance_path</name>
      <anchorfile>structcppmcp_1_1core_1_1SchemaValidationError.html</anchorfile>
      <anchor>a8264a78e84e959674cfd1e2d9d2d1888</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>message</name>
      <anchorfile>structcppmcp_1_1core_1_1SchemaValidationError.html</anchorfile>
      <anchor>aff1945cd805bfaa611c96bce6e561c60</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::core::SchemaValidationLimits</name>
    <filename>structcppmcp_1_1core_1_1SchemaValidationLimits.html</filename>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_schema_bytes</name>
      <anchorfile>structcppmcp_1_1core_1_1SchemaValidationLimits.html</anchorfile>
      <anchor>a96f84d85f37318719a11d63903a5d918</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_schema_depth</name>
      <anchorfile>structcppmcp_1_1core_1_1SchemaValidationLimits.html</anchorfile>
      <anchor>a715296d14dfeecd80bb8e646e7ffc056</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_reference_depth</name>
      <anchorfile>structcppmcp_1_1core_1_1SchemaValidationLimits.html</anchorfile>
      <anchor>a339a26ee0fbc3cc5eb475504a39461ab</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_instance_bytes</name>
      <anchorfile>structcppmcp_1_1core_1_1SchemaValidationLimits.html</anchorfile>
      <anchor>a27edda520b25a48de916b56d42f12b66</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_instance_depth</name>
      <anchorfile>structcppmcp_1_1core_1_1SchemaValidationLimits.html</anchorfile>
      <anchor>a6bc93380d2d1a377363f6d254c497885</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_pattern_bytes</name>
      <anchorfile>structcppmcp_1_1core_1_1SchemaValidationLimits.html</anchorfile>
      <anchor>afeb7a4ea82b9c0dde24a01871bffcc30</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_pattern_input_bytes</name>
      <anchorfile>structcppmcp_1_1core_1_1SchemaValidationLimits.html</anchorfile>
      <anchor>a61fc52bb5591d93a035cd0c78a116181</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::auth::ScopeHierarchy</name>
    <filename>classcppmcp_1_1auth_1_1ScopeHierarchy.html</filename>
    <member kind="function">
      <type>void</type>
      <name>add_implication</name>
      <anchorfile>classcppmcp_1_1auth_1_1ScopeHierarchy.html</anchorfile>
      <anchor>a68fb4566fdf47ab4dcd0d62aebf09acd</anchor>
      <arglist>(std::string broader, std::string narrower)</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>satisfies</name>
      <anchorfile>classcppmcp_1_1auth_1_1ScopeHierarchy.html</anchorfile>
      <anchor>aa3bd3299e4c4b75255cc176401737d8d</anchor>
      <arglist>(const ScopeSet &amp;granted, std::string_view required) const</arglist>
    </member>
    <member kind="function">
      <type>ScopeSet</type>
      <name>missing</name>
      <anchorfile>classcppmcp_1_1auth_1_1ScopeHierarchy.html</anchorfile>
      <anchor>a3fb0e6dcac072f38017a6df898d464d0</anchor>
      <arglist>(const ScopeSet &amp;granted, const ScopeSet &amp;required) const</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::client::SecretServiceTokenStore</name>
    <filename>classcppmcp_1_1client_1_1SecretServiceTokenStore.html</filename>
    <base>cppmcp::client::ITokenStore</base>
    <member kind="function">
      <type></type>
      <name>SecretServiceTokenStore</name>
      <anchorfile>classcppmcp_1_1client_1_1SecretServiceTokenStore.html</anchorfile>
      <anchor>a417583d3cbafabb29cacad80fc41823c</anchor>
      <arglist>(std::string service=&quot;cppmcp&quot;)</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; OAuthToken &gt;</type>
      <name>get</name>
      <anchorfile>classcppmcp_1_1client_1_1SecretServiceTokenStore.html</anchorfile>
      <anchor>a6eab356f65bbc32457152fc9ab59ecbe</anchor>
      <arglist>(const OAuthTokenKey &amp;key) const override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>put</name>
      <anchorfile>classcppmcp_1_1client_1_1SecretServiceTokenStore.html</anchorfile>
      <anchor>a0360f27ea0b9da48b7bf26128e320cd5</anchor>
      <arglist>(const OAuthTokenKey &amp;key, const OAuthToken &amp;token) override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>erase</name>
      <anchorfile>classcppmcp_1_1client_1_1SecretServiceTokenStore.html</anchorfile>
      <anchor>ae465a8279c167a356fdfd367b33752a5</anchor>
      <arglist>(const OAuthTokenKey &amp;key) override</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; OAuthClientRegistration &gt;</type>
      <name>get_registration</name>
      <anchorfile>classcppmcp_1_1client_1_1SecretServiceTokenStore.html</anchorfile>
      <anchor>a24e52631e4720001c49573e8bb17759f</anchor>
      <arglist>(std::string_view issuer) const override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>put_registration</name>
      <anchorfile>classcppmcp_1_1client_1_1SecretServiceTokenStore.html</anchorfile>
      <anchor>a37493e589123f26cfdef91cbb2bf636f</anchor>
      <arglist>(std::string issuer, OAuthClientRegistration registration) override</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::Server</name>
    <filename>classcppmcp_1_1Server.html</filename>
    <member kind="function">
      <type></type>
      <name>Server</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>aed9964dba14ac267764ef7ba9e9bf6a7</anchor>
      <arglist>(ServerInfo info={&quot;cppmcp&quot;, &quot;cppmcp&quot;, &quot;0.1.0&quot;}, core::SchemaValidationLimits schema_limits={})</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>Server</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a9baa959fe124d570da665ee4255af8d0</anchor>
      <arglist>(ServerInfo info, ServerOptions options)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>~Server</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a489b189dbaec03ebffdee320c35ce8d3</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>add_tool</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>afacca3c6218c008bd19ed1851ae0f90e</anchor>
      <arglist>(ToolDefinition tool)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>add_tool</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a0da6244cf6606860c3f0fb2257b28577</anchor>
      <arglist>(ToolDefinition tool, ContextToolHandler context_handler)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>add_tool</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a606506c93a40f526b869d2446d575c7c</anchor>
      <arglist>(ToolBuilder tool)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>add_tool</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>af8df95ea5e929221587741f170670fb1</anchor>
      <arglist>(ToolBuilder tool, ContextToolHandler context_handler)</arglist>
    </member>
    <member kind="function">
      <type>examples::PromptBuilder</type>
      <name>prompt</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a9a56750d611a2df0447084396224162b</anchor>
      <arglist>(std::string name)</arglist>
    </member>
    <member kind="function">
      <type>examples::ResourceBuilder</type>
      <name>resource</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>afdae62a9dfab8833c443934d5e36e42e</anchor>
      <arglist>(std::string uri)</arglist>
    </member>
    <member kind="function">
      <type>examples::ResourceTemplateBuilder</type>
      <name>resource_template</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a239560f703431610bcc26fbb89dd9b16</anchor>
      <arglist>(std::string uri_template)</arglist>
    </member>
    <member kind="function">
      <type>AppBuilder</type>
      <name>app</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a7c50034bbf18a6c5ba21dbd29fed2544</anchor>
      <arglist>(std::string uri)</arglist>
    </member>
    <member kind="function">
      <type>ToolBuilder</type>
      <name>app_tool</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a8a0605eea8388d13efc24c56ecdf1344</anchor>
      <arglist>(std::string name)</arglist>
    </member>
    <member kind="function">
      <type>examples::FeatureRegistry &amp;</type>
      <name>features</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a83b8d0472779c119fbf7f0193d78004a</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>add_request_handler</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>ab0d444d1972371254550447c6ae6da71</anchor>
      <arglist>(std::string method, RequestHandler handler)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_validate_output</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a1a76fa1f04b65515182644d681c9dd9a</anchor>
      <arglist>(bool enabled) noexcept</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>has_tool</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a6feea6f7dee656237ed3d5ad99d8f538</anchor>
      <arglist>(const std::string &amp;name) const</arglist>
    </member>
    <member kind="function">
      <type>std::vector&lt; ToolDefinition &gt;</type>
      <name>tools</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>ae816434214e6f153165add3e74df1477</anchor>
      <arglist>() const</arglist>
    </member>
    <member kind="function">
      <type>std::vector&lt; HeaderParamDefinition &gt;</type>
      <name>tool_header_params</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>ad92ea144ddf535c2d61591b192559517</anchor>
      <arglist>(const std::string &amp;name) const</arglist>
    </member>
    <member kind="function">
      <type>auth::ScopeSet</type>
      <name>required_tool_scopes</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>af1e7f7cf5c607c38a239bffee675aff1</anchor>
      <arglist>(std::string_view name, const auth::RequestView &amp;request) const</arglist>
    </member>
    <member kind="function">
      <type>std::vector&lt; std::pair&lt; std::string, auth::ScopeSet &gt; &gt;</type>
      <name>tool_scope_requirements</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a4d87dc2e988a55258f55471ec172e12c</anchor>
      <arglist>() const</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>discover</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a0752dd5bce72b68523794f4429226e7a</anchor>
      <arglist>() const</arglist>
    </member>
    <member kind="function">
      <type>core::Message</type>
      <name>handle_message</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a975803992dd3a53f40f1dbbf86beb6e7</anchor>
      <arglist>(const core::Message &amp;message, ToolContext *context=nullptr)</arglist>
    </member>
    <member kind="function">
      <type>core::Message</type>
      <name>handle_request</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a4c4d7c185f1547541f1cdebd2a44c38d</anchor>
      <arglist>(const core::Request &amp;request, ToolContext *context=nullptr)</arglist>
    </member>
    <member kind="function">
      <type>core::Message</type>
      <name>handle_notification</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a24ca88ec2454d94377901155bdbcf2fb</anchor>
      <arglist>(const core::Notification &amp;notification)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>notify_tools_list_changed</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a3849feff711603c6b6760027405366ed</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>notify_prompts_list_changed</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>ae74db7bd9504f4febb85c4d4887ff682</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>notify_resources_list_changed</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a7a05daa993b46bd483b8469162797b8c</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>notify_resource_updated</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>ad2bea9c0c748a9fa235977bef736c773</anchor>
      <arglist>(std::string uri)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>run_http</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>ae5bedec1c00ad1355f37ef05797bb066</anchor>
      <arglist>(const transport::HttpOptions &amp;options)</arglist>
    </member>
    <member kind="function">
      <type>std::unique_ptr&lt; transport::HttpServerHandle &gt;</type>
      <name>start_http</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a6625cbcdf78c5e2c25a0b2607c7f2085</anchor>
      <arglist>(const transport::HttpOptions &amp;options)</arglist>
    </member>
    <member kind="friend">
      <type>friend class</type>
      <name>transport::McpHttpHandler</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>a692981bf3806dfa4dedc2cd137e32ad2</anchor>
      <arglist></arglist>
    </member>
    <member kind="friend" protection="private">
      <type>friend class</type>
      <name>AppBuilder</name>
      <anchorfile>classcppmcp_1_1Server.html</anchorfile>
      <anchor>aa861356572d1a968519235c24844d7b2</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::ServerInfo</name>
    <filename>structcppmcp_1_1ServerInfo.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>name</name>
      <anchorfile>structcppmcp_1_1ServerInfo.html</anchorfile>
      <anchor>a66a7d3c97c33255be4eaac87cb45fa6a</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>title</name>
      <anchorfile>structcppmcp_1_1ServerInfo.html</anchorfile>
      <anchor>a6bb65840a2a85bdb46cfa377e766690c</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>version</name>
      <anchorfile>structcppmcp_1_1ServerInfo.html</anchorfile>
      <anchor>a2e16aaa45cf3f76c2ab7f4fd2f9a05b8</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::ServerLimits</name>
    <filename>structcppmcp_1_1ServerLimits.html</filename>
    <member kind="function" static="yes">
      <type>static ServerLimits</type>
      <name>strict</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a7c26a79878fb87f4fc63b639bba772fd</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function" static="yes">
      <type>static ServerLimits</type>
      <name>permissive</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a177ad5ca6ad6cc50637b05939651df2a</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_http_header_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a0ea9f9f922cd3597e075956a7d9863be</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_http_body_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a15a7e670ee729c57e06050532fb8339f</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_http_target_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>aea2622b26baf583b72dda2689cc33a0b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>http_header_timeout</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a06c64d79844ed184d3795e16effc1f4c</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>http_body_timeout</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>af18bacabd6c041ce12da4e95b7603991</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>http_idle_timeout</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>ae47dc53d69fbd684d3e4ad98e48ca875</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_connections</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>aebba84c5e66e9d83bc010b30d7a3196c</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_sessions</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a2f62d71f2fca8abde2bc080938a64222</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>sse_queue_max_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a65fbf320845961dc0ad03844f6f0d4d8</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>sse_max_streams</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>abc6c3478060acf740eab5549ccc49f89</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_subscriptions</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>af129cb6ac803b0919ad2fd78c85b8df5</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_subscription_selectors</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a61a553847bc09d89bb30fa1b88c731e2</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>task_max_per_principal</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a320afb0ef4fff313a573821724133adc</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>task_max_global</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a6f26ebeb2b8c283c13f926094cfa7cf2</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>task_ttl</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a9565a37493cafbc3308f3e1b65aeb051</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>task_max_result_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a6a102142c35ba9833e5b29fd013f366b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>task_max_status_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>aefa16627a9697bf1dd1f296c72db8092</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>schema_max_size_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>ab953a707f81a851a5478bad912ed6613</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>schema_max_depth</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>aa0adb7b58ae9454a98841ad952039183</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>schema_max_ref_depth</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>afdadb875ae1505db261e11a8a762ddc9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>regex_max_input_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a0af9f1b1185940a4daad359620bbbf0e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>uri_template_max_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>adc3cb6de3763df53cceaebfa585225df</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>cursor_max_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a96119b258e9e5acbf9e04ca6ac7d9d86</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>request_state_max_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a980d771d0be78dfae60b8090284492ca</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>resource_read_max_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>aa1bb9cf06aa618d44f3814a883fc5096</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>jwks_cache_max_entries</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a12553f25663dc38107464f0955938cdb</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>introspection_cache_max_entries</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a3826c7ce9800af0017c2a503e78951e3</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>jwt_max_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>aa3cb762e3bd2c49ad5d6a2fb35a1aefa</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>message_max_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>ab361be37a0364741b9b07344fb38e863</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>sampling_max_requests</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a9c3b964ff78bdd919901b99a5a25299d</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>roots_max_entries</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>aa5f95c3e26b9d7ff6f96448d918f71fa</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>appbridge_message_max_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>aee69a0a819e2b69595cfa1610cdeac58</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>appbridge_rate_limit</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>aaca93931568540d89f634032d75dde25</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>legacy_sse_max_sessions</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a4b0e5a06cdeb01fbe85879ba438906e1</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>legacy_sse_queue_max_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a00fe2e591ae02102bf5f2715487538c2</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>legacy_sse_max_streams</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a2fe104f3398d1d6cbd335e62a98325e2</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>legacy_sse_max_message_bytes</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>acaa69a9f998402b1e68af5702b87675b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>notifications_max_per_request</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>aae9593a77191e2de59f6a3ccebcc5f6a</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>request_state_ttl</name>
      <anchorfile>structcppmcp_1_1ServerLimits.html</anchorfile>
      <anchor>a4f37fbec19de6baa8e8546c517b4735b</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::ServerOptions</name>
    <filename>structcppmcp_1_1ServerOptions.html</filename>
    <member kind="enumeration">
      <type></type>
      <name>AppsListing</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>a539fafc1d5a02fc63e1221b1df276770</anchor>
      <arglist></arglist>
      <enumvalue file="structcppmcp_1_1ServerOptions.html" anchor="a539fafc1d5a02fc63e1221b1df276770af9f90eeaf400d228facde6bc48da5cfb">always</enumvalue>
      <enumvalue file="structcppmcp_1_1ServerOptions.html" anchor="a539fafc1d5a02fc63e1221b1df276770af11c177ae0a31aa44b0a2aa47abf6110">supported_only</enumvalue>
    </member>
    <member kind="variable">
      <type>ServerLimits</type>
      <name>limits</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>ab33cbd13449129da576505ca5ba26930</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>core::SchemaValidationLimits</type>
      <name>schema_limits</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>a90b7043c29b458556f7937c38365c0f6</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; core::RequestStateKey &gt;</type>
      <name>request_state_keys</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>a8154f11e5e68bfa285f27b94b9651594</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::seconds</type>
      <name>request_state_ttl</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>af1508e0b35bffba96b3c7e8f903b0aa7</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_request_state_bytes</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>a8a7719532cc83fc76031972631158777</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_mrtr_rounds</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>af288b7daa17b25b9b22fbf02ec03aa8d</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::shared_ptr&lt; ITaskStore &gt;</type>
      <name>task_store</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>ae8bcf6ef547e3b076ff5aafcb8e2e832</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>task_ttl</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>ab79d1044253f7e6f99a432f290d847ae</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>task_max_per_principal</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>a769bf1b298db61842235fa0ad441d7e1</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>task_max_global</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>a10bf46e8fab1d7f866523c230cc810cf</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>task_max_result_bytes</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>aaa06b67d367033814804eae64c450027</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>task_max_status_message_bytes</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>a22d4fb62c0ed7e90a13da432a5939c94</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>task_poll_interval</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>a54d20c6c87bc7af0b0550f00e48ebe12</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::size_t</type>
      <name>max_sampling_tool_iterations</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>a2e53d7b5ecaf8ddcddd1ff0113c1b740</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::shared_ptr&lt; const core::IRequestStateCodec &gt;</type>
      <name>request_state_codec</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>a4b8993d4ee9ea048237df154a8a3a65e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::shared_ptr&lt; const IRequestStateSubjectProvider &gt;</type>
      <name>subject_provider</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>a33a56c5dadda6b042e3fde64038e1151</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>AppsListing</type>
      <name>apps_listing</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>a5dec4407455ceb91164a5087985adc22</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>apps_emit_flat_alias</name>
      <anchorfile>structcppmcp_1_1ServerOptions.html</anchorfile>
      <anchor>a414f33d52e4a502b69c0deceff4ae206</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::transport::SseEvent</name>
    <filename>structcppmcp_1_1transport_1_1SseEvent.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>event</name>
      <anchorfile>structcppmcp_1_1transport_1_1SseEvent.html</anchorfile>
      <anchor>aeb264dadde6dc4e07c9c1ab46d2c87f5</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>data</name>
      <anchorfile>structcppmcp_1_1transport_1_1SseEvent.html</anchorfile>
      <anchor>a84913dacc5d9084e995befd3c607639a</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>last_event_id</name>
      <anchorfile>structcppmcp_1_1transport_1_1SseEvent.html</anchorfile>
      <anchor>a6222885e994c8c559f6e12c618502dda</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::optional&lt; std::chrono::milliseconds &gt;</type>
      <name>retry</name>
      <anchorfile>structcppmcp_1_1transport_1_1SseEvent.html</anchorfile>
      <anchor>aa903cc4536c5167719006312dc4140c9</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::transport::SseParser</name>
    <filename>classcppmcp_1_1transport_1_1SseParser.html</filename>
    <member kind="function">
      <type></type>
      <name>SseParser</name>
      <anchorfile>classcppmcp_1_1transport_1_1SseParser.html</anchorfile>
      <anchor>a06c9cecf53aa403e20bfac152356b1fa</anchor>
      <arglist>(std::size_t max_event_bytes=1024 *1024)</arglist>
    </member>
    <member kind="function">
      <type>std::vector&lt; SseEvent &gt;</type>
      <name>feed</name>
      <anchorfile>classcppmcp_1_1transport_1_1SseParser.html</anchorfile>
      <anchor>aba012c3cc27cc7740c97be14d87115b4</anchor>
      <arglist>(std::string_view bytes)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>reset</name>
      <anchorfile>classcppmcp_1_1transport_1_1SseParser.html</anchorfile>
      <anchor>a190b490582df73ac4cef440cf58e5f85</anchor>
      <arglist>()</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::transport::SseStream</name>
    <filename>classcppmcp_1_1transport_1_1SseStream.html</filename>
    <member kind="function" virtualness="virtual">
      <type>virtual</type>
      <name>~SseStream</name>
      <anchorfile>classcppmcp_1_1transport_1_1SseStream.html</anchorfile>
      <anchor>a8f1f93a117189cbc84d32f06afe0a9c8</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>write_event</name>
      <anchorfile>classcppmcp_1_1transport_1_1SseStream.html</anchorfile>
      <anchor>a5062f7959dfb80ffbf369663f42d4149</anchor>
      <arglist>(std::string_view data)=0</arglist>
    </member>
    <member kind="function" virtualness="virtual">
      <type>virtual void</type>
      <name>write_named_event</name>
      <anchorfile>classcppmcp_1_1transport_1_1SseStream.html</anchorfile>
      <anchor>ab5e03403ec7a0534dfc139745b62131b</anchor>
      <arglist>(std::string_view event, std::string_view data)</arglist>
    </member>
    <member kind="function" virtualness="virtual">
      <type>virtual void</type>
      <name>write_comment</name>
      <anchorfile>classcppmcp_1_1transport_1_1SseStream.html</anchorfile>
      <anchor>a65d512b25aab9a02e67d6f6e8ed89727</anchor>
      <arglist>(std::string_view)</arglist>
    </member>
    <member kind="function" virtualness="pure">
      <type>virtual void</type>
      <name>close</name>
      <anchorfile>classcppmcp_1_1transport_1_1SseStream.html</anchorfile>
      <anchor>a1bcedd508c6b90d9799e2f245f6e7afa</anchor>
      <arglist>()=0</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::core::log::detail::State</name>
    <filename>structcppmcp_1_1core_1_1log_1_1detail_1_1State.html</filename>
    <member kind="function">
      <type></type>
      <name>State</name>
      <anchorfile>structcppmcp_1_1core_1_1log_1_1detail_1_1State.html</anchorfile>
      <anchor>a4877864a75cfbadf7f260a296a330b06</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>~State</name>
      <anchorfile>structcppmcp_1_1core_1_1log_1_1detail_1_1State.html</anchorfile>
      <anchor>aba82f741d7a98f228a99164594c59eaf</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>open_file</name>
      <anchorfile>structcppmcp_1_1core_1_1log_1_1detail_1_1State.html</anchorfile>
      <anchor>a0f60c4705500c91010b8a453d1f29375</anchor>
      <arglist>(const char *path)</arglist>
    </member>
    <member kind="variable">
      <type>std::mutex</type>
      <name>mutex</name>
      <anchorfile>structcppmcp_1_1core_1_1log_1_1detail_1_1State.html</anchorfile>
      <anchor>a2ff681bf38fa6ec0ebb2ec6f670eede2</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::atomic&lt; int &gt;</type>
      <name>level</name>
      <anchorfile>structcppmcp_1_1core_1_1log_1_1detail_1_1State.html</anchorfile>
      <anchor>a9e517d821b9cbcc6533790b60b3085e6</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::FILE *</type>
      <name>sink</name>
      <anchorfile>structcppmcp_1_1core_1_1log_1_1detail_1_1State.html</anchorfile>
      <anchor>a7f346a544e7cc812a77f75942a004fc3</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>owns_sink</name>
      <anchorfile>structcppmcp_1_1core_1_1log_1_1detail_1_1State.html</anchorfile>
      <anchor>ab7cc391b284f48e01fb35b58f326265a</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::auth::StaticBearerAuthenticator</name>
    <filename>classcppmcp_1_1auth_1_1StaticBearerAuthenticator.html</filename>
    <base>cppmcp::auth::ITokenVerifier</base>
    <member kind="function">
      <type></type>
      <name>StaticBearerAuthenticator</name>
      <anchorfile>classcppmcp_1_1auth_1_1StaticBearerAuthenticator.html</anchorfile>
      <anchor>ae321160422c9899f10a08c3db860ff27</anchor>
      <arglist>(std::string token, AuthContext context)</arglist>
    </member>
    <member kind="function">
      <type>AuthContext</type>
      <name>verify</name>
      <anchorfile>classcppmcp_1_1auth_1_1StaticBearerAuthenticator.html</anchorfile>
      <anchor>add8ac0fa0db4ecb3d0a9750cf2d61581</anchor>
      <arglist>(std::string_view token, std::string_view resource) const override</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::StaticBearerProvider</name>
    <filename>classcppmcp_1_1StaticBearerProvider.html</filename>
    <base>cppmcp::IAuthProvider</base>
    <member kind="function">
      <type></type>
      <name>StaticBearerProvider</name>
      <anchorfile>classcppmcp_1_1StaticBearerProvider.html</anchorfile>
      <anchor>accbc0b9a797eea842ee0c6b8f22a6d74</anchor>
      <arglist>(std::string token)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>apply</name>
      <anchorfile>classcppmcp_1_1StaticBearerProvider.html</anchorfile>
      <anchor>a8476563aaa2ef1138ce98d9c0bd57041</anchor>
      <arglist>(transport::Headers &amp;headers) override</arglist>
    </member>
    <member kind="function">
      <type>AuthAction</type>
      <name>on_challenge</name>
      <anchorfile>classcppmcp_1_1StaticBearerProvider.html</anchorfile>
      <anchor>aa04a044965cecf075ad9cf9a599f9c88</anchor>
      <arglist>(const AuthChallenge &amp;) override</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::transport::StdioClientTransport</name>
    <filename>classcppmcp_1_1transport_1_1StdioClientTransport.html</filename>
    <base>cppmcp::core::ITransport</base>
    <member kind="typedef">
      <type>std::function&lt; void(std::string)&gt;</type>
      <name>ErrorCallback</name>
      <anchorfile>classcppmcp_1_1transport_1_1StdioClientTransport.html</anchorfile>
      <anchor>a9a727a632b489e40b59ee33dda045d44</anchor>
      <arglist></arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>StdioClientTransport</name>
      <anchorfile>classcppmcp_1_1transport_1_1StdioClientTransport.html</anchorfile>
      <anchor>a71eedd46624756abdb1397cb688aa24e</anchor>
      <arglist>(StdioProcessSpec spec, std::chrono::milliseconds shutdown_grace=std::chrono::milliseconds{2000}, ErrorCallback error_callback={})</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>~StdioClientTransport</name>
      <anchorfile>classcppmcp_1_1transport_1_1StdioClientTransport.html</anchorfile>
      <anchor>ae4bbef23f72489921796de84ff2442c1</anchor>
      <arglist>() override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>start</name>
      <anchorfile>classcppmcp_1_1transport_1_1StdioClientTransport.html</anchorfile>
      <anchor>a6767003aec06d36dcbccc51346841d28</anchor>
      <arglist>() override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>send</name>
      <anchorfile>classcppmcp_1_1transport_1_1StdioClientTransport.html</anchorfile>
      <anchor>aed71cbbb99f95b0dc55e805538a545b3</anchor>
      <arglist>(const cppmcp::core::Message &amp;message) override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>close</name>
      <anchorfile>classcppmcp_1_1transport_1_1StdioClientTransport.html</anchorfile>
      <anchor>acceb6026f9acfc6e3cada3b23c4c8e9e</anchor>
      <arglist>() override</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>running</name>
      <anchorfile>classcppmcp_1_1transport_1_1StdioClientTransport.html</anchorfile>
      <anchor>a785201478fbffd8dca1e5936e39c622f</anchor>
      <arglist>() const</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::transport::StdioProcessSpec</name>
    <filename>structcppmcp_1_1transport_1_1StdioProcessSpec.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>command</name>
      <anchorfile>structcppmcp_1_1transport_1_1StdioProcessSpec.html</anchorfile>
      <anchor>a927730b4165e3ea2d9aac2cba77b9886</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>args</name>
      <anchorfile>structcppmcp_1_1transport_1_1StdioProcessSpec.html</anchorfile>
      <anchor>a383c2dc8f360a33e16a3b567d92a48af</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>env</name>
      <anchorfile>structcppmcp_1_1transport_1_1StdioProcessSpec.html</anchorfile>
      <anchor>a6a9c9adc1b7dc7960eec45321a26d49d</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>cwd</name>
      <anchorfile>structcppmcp_1_1transport_1_1StdioProcessSpec.html</anchorfile>
      <anchor>a89e4df7da552c0a5cb9aaf43c78cb797</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::transport::StdioServerTransport</name>
    <filename>classcppmcp_1_1transport_1_1StdioServerTransport.html</filename>
    <base>cppmcp::core::ITransport</base>
    <member kind="function">
      <type></type>
      <name>StdioServerTransport</name>
      <anchorfile>classcppmcp_1_1transport_1_1StdioServerTransport.html</anchorfile>
      <anchor>af8edeb7f7ed4c7709da5798a1a27e271</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>StdioServerTransport</name>
      <anchorfile>classcppmcp_1_1transport_1_1StdioServerTransport.html</anchorfile>
      <anchor>ad36664d9c775ea3db9e4953a9be5ac6d</anchor>
      <arglist>(std::size_t max_line_length)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>~StdioServerTransport</name>
      <anchorfile>classcppmcp_1_1transport_1_1StdioServerTransport.html</anchorfile>
      <anchor>ad7f56ecd0fd0c3c366516cca5360c32c</anchor>
      <arglist>() override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>start</name>
      <anchorfile>classcppmcp_1_1transport_1_1StdioServerTransport.html</anchorfile>
      <anchor>a9697fb63e4f8b9a4a7bdd7fce36a8831</anchor>
      <arglist>() override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>send</name>
      <anchorfile>classcppmcp_1_1transport_1_1StdioServerTransport.html</anchorfile>
      <anchor>aeecb4e8d30fbf2d823f5a7e9f009d317</anchor>
      <arglist>(const cppmcp::core::Message &amp;message) override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>close</name>
      <anchorfile>classcppmcp_1_1transport_1_1StdioServerTransport.html</anchorfile>
      <anchor>a5d17db520c5f52dd549ec0f14c8f9fad</anchor>
      <arglist>() override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_stdout_guard</name>
      <anchorfile>classcppmcp_1_1transport_1_1StdioServerTransport.html</anchorfile>
      <anchor>ad6c21dd5885f3b52a7df6b8fbd4960c6</anchor>
      <arglist>(bool enabled)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_max_line_length</name>
      <anchorfile>classcppmcp_1_1transport_1_1StdioServerTransport.html</anchorfile>
      <anchor>ae5e34d591f566d4c58d4cb154f8a2662</anchor>
      <arglist>(std::size_t max_line_length)</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::transport::SubscriptionFilter</name>
    <filename>structcppmcp_1_1transport_1_1SubscriptionFilter.html</filename>
    <member kind="variable">
      <type>bool</type>
      <name>tools_list_changed</name>
      <anchorfile>structcppmcp_1_1transport_1_1SubscriptionFilter.html</anchorfile>
      <anchor>a3d7d29226a85f6ca0e69608fd8e80d11</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>prompts_list_changed</name>
      <anchorfile>structcppmcp_1_1transport_1_1SubscriptionFilter.html</anchorfile>
      <anchor>ad587a2ed8f8e3c60b4816ae325177c74</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>resources_list_changed</name>
      <anchorfile>structcppmcp_1_1transport_1_1SubscriptionFilter.html</anchorfile>
      <anchor>afa812dc3f4b41a36204177211a5f1414</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>resource_subscriptions</name>
      <anchorfile>structcppmcp_1_1transport_1_1SubscriptionFilter.html</anchorfile>
      <anchor>a7742900fb741bbe55d60a909bd4d2247</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>task_ids</name>
      <anchorfile>structcppmcp_1_1transport_1_1SubscriptionFilter.html</anchorfile>
      <anchor>a67024a4c40e6be6f339448ce017510c0</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::transport::SubscriptionLimitError</name>
    <filename>classcppmcp_1_1transport_1_1SubscriptionLimitError.html</filename>
  </compound>
  <compound kind="class">
    <name>cppmcp::transport::SubscriptionRegistry</name>
    <filename>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</filename>
    <member kind="function">
      <type></type>
      <name>SubscriptionRegistry</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>aabbbffe24bb9924b511544170baf7aeb</anchor>
      <arglist>(std::size_t global_limit=1024, std::size_t per_peer_limit=32, std::size_t queue_max_bytes=1024 *1024)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>~SubscriptionRegistry</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>ae9ad8efadb082cd988d7216864256b5f</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>SubscriptionRegistry</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>a3cb45bddc193f64927609e9d0826bcd6</anchor>
      <arglist>(const SubscriptionRegistry &amp;)=delete</arglist>
    </member>
    <member kind="function">
      <type>SubscriptionRegistry &amp;</type>
      <name>operator=</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>a92e01936beef5da34df2ef3a875e7956</anchor>
      <arglist>(const SubscriptionRegistry &amp;)=delete</arglist>
    </member>
    <member kind="function">
      <type>std::uint64_t</type>
      <name>subscribe</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>ac25bba59abf2fa225dc3dd6f83d27ab5</anchor>
      <arglist>(std::string peer, nlohmann::json subscription_id, SubscriptionFilter filter)</arglist>
    </member>
    <member kind="function">
      <type>SubscriptionReadStatus</type>
      <name>next</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>af162427604b0146d7e880f5cfe75798c</anchor>
      <arglist>(std::uint64_t subscriber_id, nlohmann::json &amp;event, std::chrono::milliseconds timeout)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>unsubscribe</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>a804742f4240634dd4288a25aa552dbd9</anchor>
      <arglist>(std::uint64_t subscriber_id)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>notify_tools_list_changed</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>a5f36a29f0cc67700f5ef657902439abe</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>notify_prompts_list_changed</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>a9898e8fe3383d58e81de3632bb78856d</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>notify_resources_list_changed</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>a5a543c9943876c5bc48bd87cd0ac1a67</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>notify_resource_updated</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>a86ae5aecc66e36de0362e513de52d82e</anchor>
      <arglist>(std::string_view uri)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>notify_task_updated</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>a55a868498340c590e0e4b53c984d5a88</anchor>
      <arglist>(const nlohmann::json &amp;task)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>register_legacy_session</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>ab9e0988c09abdd84be20bd248746dbd0</anchor>
      <arglist>(std::string session_id, bool tools_list_changed, bool prompts_list_changed=false, bool resources_list_changed=false)</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>subscribe_legacy_resource</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>a7bd0b1f87f8100328d765dae1c4137ec</anchor>
      <arglist>(std::string_view session_id, std::string uri, bool on)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>remove_legacy_session</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>aac621d9305bfe7073d58bff5a8e0efcf</anchor>
      <arglist>(std::string_view session_id)</arglist>
    </member>
    <member kind="function">
      <type>LegacyStreamToken</type>
      <name>open_legacy_stream</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>a3c0c6fb0d1b40eda29dabdb2d24d8063</anchor>
      <arglist>(std::string_view session_id)</arglist>
    </member>
    <member kind="function">
      <type>SubscriptionReadStatus</type>
      <name>next_legacy_stream</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>a074cbf14d86823766c703224254ee727</anchor>
      <arglist>(const LegacyStreamToken &amp;token, nlohmann::json &amp;event, std::chrono::milliseconds timeout)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>close_legacy_stream</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>aa058368c3e17d709fca1c9ab4b42c170</anchor>
      <arglist>(const LegacyStreamToken &amp;token)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>close_all</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>a239e1c704f35f36963bb956d28ca3823</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>std::size_t</type>
      <name>size</name>
      <anchorfile>classcppmcp_1_1transport_1_1SubscriptionRegistry.html</anchorfile>
      <anchor>a15e35158f17fab2110d548804ab20333</anchor>
      <arglist>() const</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::TaskHandle</name>
    <filename>classcppmcp_1_1TaskHandle.html</filename>
    <member kind="typedef">
      <type>std::function&lt; nlohmann::json(const std::string &amp;, const nlohmann::json &amp;)&gt;</type>
      <name>Request</name>
      <anchorfile>classcppmcp_1_1TaskHandle.html</anchorfile>
      <anchor>a41f5038417bd596b078bf1dd71ec836b</anchor>
      <arglist></arglist>
    </member>
    <member kind="typedef">
      <type>std::function&lt; nlohmann::json(const std::string &amp;, const nlohmann::json &amp;)&gt;</type>
      <name>InputHandler</name>
      <anchorfile>classcppmcp_1_1TaskHandle.html</anchorfile>
      <anchor>a8887c70d8398e1aeed31b625c3f6bf6d</anchor>
      <arglist></arglist>
    </member>
    <member kind="function">
      <type>const std::string &amp;</type>
      <name>id</name>
      <anchorfile>classcppmcp_1_1TaskHandle.html</anchorfile>
      <anchor>aaf3c9e3dfbaf0682880a1ba99924267e</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>poll</name>
      <anchorfile>classcppmcp_1_1TaskHandle.html</anchorfile>
      <anchor>a96118fd76d0d2ae6ccba3b5e6f8a98f4</anchor>
      <arglist>() const</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>wait</name>
      <anchorfile>classcppmcp_1_1TaskHandle.html</anchorfile>
      <anchor>aa7a7317eae7daa820d7805896984bad9</anchor>
      <arglist>(std::chrono::milliseconds timeout) const</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>update</name>
      <anchorfile>classcppmcp_1_1TaskHandle.html</anchorfile>
      <anchor>a0d98af91229e308b3d6fa6bc9e3f3f23</anchor>
      <arglist>(const nlohmann::json &amp;input_responses) const</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>cancel</name>
      <anchorfile>classcppmcp_1_1TaskHandle.html</anchorfile>
      <anchor>af2f2af1dcec643a817c414c5b29bb6f7</anchor>
      <arglist>() const</arglist>
    </member>
    <member kind="friend" protection="private">
      <type>friend class</type>
      <name>Client</name>
      <anchorfile>classcppmcp_1_1TaskHandle.html</anchorfile>
      <anchor>a5db1c99e2c94b26278f3838c85cdb618</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::TaskRecord</name>
    <filename>structcppmcp_1_1TaskRecord.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>task_id</name>
      <anchorfile>structcppmcp_1_1TaskRecord.html</anchorfile>
      <anchor>acee2beabb5f3bb4b602bd3a73f80b8f8</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>principal</name>
      <anchorfile>structcppmcp_1_1TaskRecord.html</anchorfile>
      <anchor>aa9f1714b4b8fad5bd0d7c33fff46e521</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>TaskStatus</type>
      <name>status</name>
      <anchorfile>structcppmcp_1_1TaskRecord.html</anchorfile>
      <anchor>a85a624ed5f0aa123fa578f167a32633b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::optional&lt; std::string &gt;</type>
      <name>status_message</name>
      <anchorfile>structcppmcp_1_1TaskRecord.html</anchorfile>
      <anchor>a9851bb7a7eb53e08ad0ebc114a5329ae</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>created_at</name>
      <anchorfile>structcppmcp_1_1TaskRecord.html</anchorfile>
      <anchor>aeac7cd2aa3cf6b61a861b0a8dc89fbb1</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>last_updated_at</name>
      <anchorfile>structcppmcp_1_1TaskRecord.html</anchorfile>
      <anchor>abcdbb4ee98242a57bfb7dbc1129e31f9</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::optional&lt; std::int64_t &gt;</type>
      <name>ttl_ms</name>
      <anchorfile>structcppmcp_1_1TaskRecord.html</anchorfile>
      <anchor>a7bb3f8550c04609f40cf08af90611bf3</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::steady_clock::time_point</type>
      <name>expires_at</name>
      <anchorfile>structcppmcp_1_1TaskRecord.html</anchorfile>
      <anchor>aed472a9245e8c4f9ee8513e1dd2bc5dd</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::chrono::milliseconds</type>
      <name>poll_interval</name>
      <anchorfile>structcppmcp_1_1TaskRecord.html</anchorfile>
      <anchor>a513cbe69d944f04f843acfdca7adc54e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>input_requests</name>
      <anchorfile>structcppmcp_1_1TaskRecord.html</anchorfile>
      <anchor>aa32e22ac237263563f721124fae22f9b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>result</name>
      <anchorfile>structcppmcp_1_1TaskRecord.html</anchorfile>
      <anchor>acee8ea7d0cf2dd8f65c73782efee28d3</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>error</name>
      <anchorfile>structcppmcp_1_1TaskRecord.html</anchorfile>
      <anchor>a297751d51e0837b66b64596b8475497c</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::core::ThreadPoolExecutor</name>
    <filename>classcppmcp_1_1core_1_1ThreadPoolExecutor.html</filename>
    <base>cppmcp::core::IExecutor</base>
    <member kind="function">
      <type></type>
      <name>ThreadPoolExecutor</name>
      <anchorfile>classcppmcp_1_1core_1_1ThreadPoolExecutor.html</anchorfile>
      <anchor>a1386b21d99f21d7a5ee819f70fe6aeb7</anchor>
      <arglist>(std::size_t workers=2)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>~ThreadPoolExecutor</name>
      <anchorfile>classcppmcp_1_1core_1_1ThreadPoolExecutor.html</anchorfile>
      <anchor>a43486e7a93a37f83f240880715ea151d</anchor>
      <arglist>() override</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>post</name>
      <anchorfile>classcppmcp_1_1core_1_1ThreadPoolExecutor.html</anchorfile>
      <anchor>a20def2041159c3e513d511d73416b231</anchor>
      <arglist>(std::function&lt; void()&gt; task) override</arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::auth::TokenVerificationError</name>
    <filename>classcppmcp_1_1auth_1_1TokenVerificationError.html</filename>
  </compound>
  <compound kind="struct">
    <name>cppmcp::ToolAnnotation</name>
    <filename>structcppmcp_1_1ToolAnnotation.html</filename>
    <member kind="variable">
      <type>bool</type>
      <name>read_only_hint</name>
      <anchorfile>structcppmcp_1_1ToolAnnotation.html</anchorfile>
      <anchor>aa1079d1c98dbff64ceebb092d8ccc3c5</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>destructive_hint</name>
      <anchorfile>structcppmcp_1_1ToolAnnotation.html</anchorfile>
      <anchor>afd547ff75b4b1410422567d2fc32061f</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>idempotent_hint</name>
      <anchorfile>structcppmcp_1_1ToolAnnotation.html</anchorfile>
      <anchor>a0cc34400731ac4870172f8f46114cc6b</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>open_world_hint</name>
      <anchorfile>structcppmcp_1_1ToolAnnotation.html</anchorfile>
      <anchor>aac741fc092b05130b615cf03d8d47379</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::ToolBuilder</name>
    <filename>classcppmcp_1_1ToolBuilder.html</filename>
    <member kind="function">
      <type></type>
      <name>ToolBuilder</name>
      <anchorfile>classcppmcp_1_1ToolBuilder.html</anchorfile>
      <anchor>a71e12627041fbf3ce8ae8d4b60b6057e</anchor>
      <arglist>(ToolDefinition tool)</arglist>
    </member>
    <member kind="function">
      <type>ToolBuilder &amp;</type>
      <name>header_param</name>
      <anchorfile>classcppmcp_1_1ToolBuilder.html</anchorfile>
      <anchor>a86ad09b56ab256e24bbcf286d91af340</anchor>
      <arglist>(std::string name, bool required=true)</arglist>
    </member>
    <member kind="function">
      <type>ToolBuilder &amp;</type>
      <name>requires_scopes</name>
      <anchorfile>classcppmcp_1_1ToolBuilder.html</anchorfile>
      <anchor>a762501325fea4015c4593aea08a85c8a</anchor>
      <arglist>(auth::ScopeSet scopes)</arglist>
    </member>
    <member kind="function">
      <type>ToolBuilder &amp;</type>
      <name>requires_scopes</name>
      <anchorfile>classcppmcp_1_1ToolBuilder.html</anchorfile>
      <anchor>abbe3bde27796701a52a6245f95cabd56</anchor>
      <arglist>(auth::DynamicScopeRequirements requirements)</arglist>
    </member>
    <member kind="function">
      <type>ToolBuilder &amp;</type>
      <name>ui</name>
      <anchorfile>classcppmcp_1_1ToolBuilder.html</anchorfile>
      <anchor>a109c1cc75e93a10aaac0518828de2c59</anchor>
      <arglist>(std::string resource_uri)</arglist>
    </member>
    <member kind="function">
      <type>ToolBuilder &amp;</type>
      <name>visibility</name>
      <anchorfile>classcppmcp_1_1ToolBuilder.html</anchorfile>
      <anchor>aced7cf93928d5e666b0d96839288ffc4</anchor>
      <arglist>(std::vector&lt; std::string &gt; values)</arglist>
    </member>
    <member kind="function">
      <type>ToolBuilder &amp;</type>
      <name>task_mode</name>
      <anchorfile>classcppmcp_1_1ToolBuilder.html</anchorfile>
      <anchor>a3a73657273405f88739c2072475de812</anchor>
      <arglist>(ToolTaskMode mode)</arglist>
    </member>
    <member kind="friend" protection="private">
      <type>friend class</type>
      <name>Server</name>
      <anchorfile>classcppmcp_1_1ToolBuilder.html</anchorfile>
      <anchor>ac2055578ac48afabe5af487878450f68</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::ToolContext</name>
    <filename>classcppmcp_1_1ToolContext.html</filename>
    <member kind="function">
      <type></type>
      <name>ToolContext</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a48aaa5c706638bb0840e29ba855e6166</anchor>
      <arglist>()=default</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>ToolContext</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a04f99a6db0d345efec1372087fed2035</anchor>
      <arglist>(std::stop_token cancellation, std::function&lt; void(nlohmann::json)&gt; emitter, const nlohmann::json &amp;request_params=nlohmann::json::object(), std::chrono::milliseconds minimum_notification_interval=std::chrono::milliseconds(0), std::size_t maximum_notifications=100, nlohmann::json client_capabilities=nlohmann::json::object())</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>emit</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a6ec13870344e1cf2020f9edf3669fc0d</anchor>
      <arglist>(nlohmann::json event) const</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>report_progress</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a59f61253d4f2135c470ddcc1f6c2442a</anchor>
      <arglist>(double progress, std::optional&lt; double &gt; total=std::nullopt, std::optional&lt; std::string &gt; message=std::nullopt) const</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>log</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a17d84b793efb4da1dbd670e17b971cf1</anchor>
      <arglist>(std::string_view level, std::string logger_name, nlohmann::json data) const</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_log_level</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>ae67cd10ac7f500db03441dd97bfe9a88</anchor>
      <arglist>(std::string level)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>finish</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a7dfb0dab928066b9b1307c21e2e15039</anchor>
      <arglist>() noexcept</arglist>
    </member>
    <member kind="function">
      <type>const nlohmann::json &amp;</type>
      <name>input_responses</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>af0fdca1e3d99c9a732d2e6ffa5d424de</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_input_responses</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a99042a09b1ebdca0851cd31f447683d7</anchor>
      <arglist>(nlohmann::json responses)</arglist>
    </member>
    <member kind="function">
      <type>const std::string &amp;</type>
      <name>request_state</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a44f976a91ac638da0033f630269b8a7c</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_request_state</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>acd9d37651aeed55c373f8664373f257b</anchor>
      <arglist>(std::string state)</arglist>
    </member>
    <member kind="function">
      <type>const nlohmann::json &amp;</type>
      <name>state</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a6f1c016576de86807c6b00c1c0cd8974</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_state</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a670fb38f7fdb9c2a48a5c05ba42bc472</anchor>
      <arglist>(nlohmann::json state)</arglist>
    </member>
    <member kind="function">
      <type>const nlohmann::json &amp;</type>
      <name>client_capabilities</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a42fbcdd8f4d38382159eb14612a750d7</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_client_capabilities</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a3598c31008e11c57e873e0c13b7d5826</anchor>
      <arglist>(nlohmann::json capabilities)</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>client_supports_ui</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a6073573bdcfc79f4133a87efd5bce4a5</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_input_request_handler</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>abff5b87823d6adbc7932d9d5ec0e16fe</anchor>
      <arglist>(std::function&lt; nlohmann::json(const nlohmann::json &amp;)&gt; handler)</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>request_input</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>acdf591b6d0d7fa3ccbf9c5674f9a9953</anchor>
      <arglist>(const nlohmann::json &amp;request) const</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>can_request_input</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a410f12213fa4326067b500166b66e35c</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_request_subject</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a9e9f14de82b3d88b5d89ad3f6e18ea6d</anchor>
      <arglist>(std::string subject)</arglist>
    </member>
    <member kind="function">
      <type>const std::string &amp;</type>
      <name>request_subject</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>afe7cb28d2b041cfd7032dbece5af29c7</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_auth_context</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a484267ddbd07581970c632b59f6a31a8</anchor>
      <arglist>(auth::AuthContext context)</arglist>
    </member>
    <member kind="function">
      <type>const auth::AuthContext *</type>
      <name>auth</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a3f48e776fbdb40696f766f90d1632e5d</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>cancelled</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a0d5c77afe341100a37ee2de341a13c55</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="function">
      <type>std::stop_token</type>
      <name>cancellation_token</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a8ded89fb95117d3cb2edbeec4934a5aa</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>update_status</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a5141c6c4bc67c75e53992b4a36727fc3</anchor>
      <arglist>(std::string message) const</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>progress</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a6529cf82760ce9ff7f8004501b659ca5</anchor>
      <arglist>(double value, std::optional&lt; double &gt; total=std::nullopt, std::optional&lt; std::string &gt; message=std::nullopt) const</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>run_as_task</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a4c2225d9fea2fbb19bc753e1da303b6b</anchor>
      <arglist>() noexcept</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>requested_task</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>aa92151e9f3f89a454abc0fd877e24fd5</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>is_task</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a39172522cb3111535fcd40347830bf7e</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>is_cancelled</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>ae1908e0c2fd93403f4279c0dffb0aa97</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>complete</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>aa2ac09c67062028408746515fa82b4d6</anchor>
      <arglist>(ToolResult result) const</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>fail</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a694ec183992f9d2c67ad2ff99f6e9b7f</anchor>
      <arglist>(nlohmann::json error) const</arglist>
    </member>
    <member kind="function">
      <type>SamplingResult</type>
      <name>create_message</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>aedbd9cb429e892f5776a7913dcee33fd</anchor>
      <arglist>(const SamplingRequest &amp;request)</arglist>
    </member>
    <member kind="function">
      <type>std::vector&lt; Root &gt;</type>
      <name>list_roots</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>a27d3348a28cf4624d04ed933c102d965</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="friend" protection="private">
      <type>friend class</type>
      <name>Server</name>
      <anchorfile>classcppmcp_1_1ToolContext.html</anchorfile>
      <anchor>ac2055578ac48afabe5af487878450f68</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::ToolDefinition</name>
    <filename>structcppmcp_1_1ToolDefinition.html</filename>
    <member kind="function">
      <type>ToolBuilder</type>
      <name>header_param</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>aa28153c0cbdd6fd67df0ff5777387656</anchor>
      <arglist>(std::string name, bool required=true) &amp;</arglist>
    </member>
    <member kind="function">
      <type>ToolBuilder</type>
      <name>header_param</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>a12bfad79692775f5a3ddbc7020494f26</anchor>
      <arglist>(std::string name, bool required=true) &amp;&amp;</arglist>
    </member>
    <member kind="function">
      <type>ToolBuilder</type>
      <name>requires_scopes</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>aa08d2d42d1a224e0498f52e32ee4bff6</anchor>
      <arglist>(auth::ScopeSet scopes) &amp;</arglist>
    </member>
    <member kind="function">
      <type>ToolBuilder</type>
      <name>requires_scopes</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>afba4a95508413855401040e8e8afcfd5</anchor>
      <arglist>(auth::ScopeSet scopes) &amp;&amp;</arglist>
    </member>
    <member kind="function">
      <type>ToolBuilder</type>
      <name>requires_scopes</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>aca8e4def5b249ce080bd8446a4b4a055</anchor>
      <arglist>(auth::DynamicScopeRequirements requirements) &amp;</arglist>
    </member>
    <member kind="function">
      <type>ToolBuilder</type>
      <name>requires_scopes</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>a13d18da16155494c4ce333ef388b2f80</anchor>
      <arglist>(auth::DynamicScopeRequirements requirements) &amp;&amp;</arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>name</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>a54cd4da766f2b843894e3ed7f29016f7</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>title</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>a153d66612314ee1c965ee23a1c710fc6</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>description</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>a62adf0a59708ef7b845d14957006aaa7</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>input_schema</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>a1cbaa1b2c245c45fedc4e95d4f106332</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>output_schema</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>ac502cfbdef7072a2c9c5ca9233e5e7aa</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>ToolAnnotation</type>
      <name>annotations</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>a1ca5ede1633b1cb350a3b1ca41786921</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>meta</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>aaaa71362a7976d70c80be65b0fcfed1f</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>auth::ScopeSet</type>
      <name>required_scopes</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>afcef1ec515ec33a13347b58b59b9b1b1</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>auth::DynamicScopeRequirements</type>
      <name>dynamic_scope_requirements</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>ac70121dcdfb0362b90ae2b0890ca00bc</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>ToolTaskMode</type>
      <name>task_mode</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>af3a7712334a4aae988865175360f5541</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::function&lt; ToolHandlerResult(const nlohmann::json &amp;, const nlohmann::json &amp;)&gt;</type>
      <name>handler</name>
      <anchorfile>structcppmcp_1_1ToolDefinition.html</anchorfile>
      <anchor>a57ffa45e96ae9e59834f85c5031ad437</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::ToolResult</name>
    <filename>structcppmcp_1_1ToolResult.html</filename>
    <member kind="function" static="yes">
      <type>static ToolResult</type>
      <name>text</name>
      <anchorfile>structcppmcp_1_1ToolResult.html</anchorfile>
      <anchor>af6bd6b66a4c708f3f04598683ff78a34</anchor>
      <arglist>(std::string text)</arglist>
    </member>
    <member kind="function" static="yes">
      <type>static ToolResult</type>
      <name>structured</name>
      <anchorfile>structcppmcp_1_1ToolResult.html</anchorfile>
      <anchor>a4013de4d3ed062f60dad67acec923d9d</anchor>
      <arglist>(nlohmann::json value, bool also_text=true)</arglist>
    </member>
    <member kind="function" static="yes">
      <type>static ToolResult</type>
      <name>error_text</name>
      <anchorfile>structcppmcp_1_1ToolResult.html</anchorfile>
      <anchor>a2a982e66729807a086c3806c08109dd2</anchor>
      <arglist>(std::string error)</arglist>
    </member>
    <member kind="function" static="yes">
      <type>static InputRequired</type>
      <name>input_required</name>
      <anchorfile>structcppmcp_1_1ToolResult.html</anchorfile>
      <anchor>a4f9dfe5b9ea4f5a3545a4bd42b69029f</anchor>
      <arglist>(nlohmann::json input_requests, nlohmann::json private_state=nlohmann::json::object())</arglist>
    </member>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>payload</name>
      <anchorfile>structcppmcp_1_1ToolResult.html</anchorfile>
      <anchor>a478adefdff3df1a0addf93c087a89d54</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>is_error</name>
      <anchorfile>structcppmcp_1_1ToolResult.html</anchorfile>
      <anchor>aeb83674e04cf5580d82c6bc6eb4910a1</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::apps::ToolUiMeta</name>
    <filename>structcppmcp_1_1apps_1_1ToolUiMeta.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>resource_uri</name>
      <anchorfile>structcppmcp_1_1apps_1_1ToolUiMeta.html</anchorfile>
      <anchor>ae2b941b2d007576722aaa4e443167806</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>visibility</name>
      <anchorfile>structcppmcp_1_1apps_1_1ToolUiMeta.html</anchorfile>
      <anchor>ace21d702556d484a0416c98ad4e7ad37</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::TraceContext</name>
    <filename>structcppmcp_1_1TraceContext.html</filename>
    <member kind="variable">
      <type>std::string</type>
      <name>traceparent</name>
      <anchorfile>structcppmcp_1_1TraceContext.html</anchorfile>
      <anchor>a17000a8790d5d95f78a1a1de047a1788</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>tracestate</name>
      <anchorfile>structcppmcp_1_1TraceContext.html</anchorfile>
      <anchor>a58b97cd411cf3997cd271e67e1cefeec</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>baggage</name>
      <anchorfile>structcppmcp_1_1TraceContext.html</anchorfile>
      <anchor>a26cdf76c3a51e2483b2224ac45b36cd9</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::apps::UiLaunch</name>
    <filename>structcppmcp_1_1apps_1_1UiLaunch.html</filename>
    <member kind="variable">
      <type>nlohmann::json</type>
      <name>tool</name>
      <anchorfile>structcppmcp_1_1apps_1_1UiLaunch.html</anchorfile>
      <anchor>a532d46a360add199b3fc4b6a03033d9d</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>resource_uri</name>
      <anchorfile>structcppmcp_1_1apps_1_1UiLaunch.html</anchorfile>
      <anchor>a55f9f332cabb6638ecc50141ca87f395</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>html</name>
      <anchorfile>structcppmcp_1_1apps_1_1UiLaunch.html</anchorfile>
      <anchor>ad4a5b80269269bfe104065e7f7310825</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>UiResourceMeta</type>
      <name>ui_meta</name>
      <anchorfile>structcppmcp_1_1apps_1_1UiLaunch.html</anchorfile>
      <anchor>a765838e7034086370dbf063b24974f12</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>effective_csp</name>
      <anchorfile>structcppmcp_1_1apps_1_1UiLaunch.html</anchorfile>
      <anchor>a33d88092a07c268ff567ca3bc2d59548</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>visibility</name>
      <anchorfile>structcppmcp_1_1apps_1_1UiLaunch.html</anchorfile>
      <anchor>a95a66b964d640a12c99e1a476994505a</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::apps::UiResourceMeta</name>
    <filename>structcppmcp_1_1apps_1_1UiResourceMeta.html</filename>
    <member kind="variable">
      <type>CspPolicy</type>
      <name>csp</name>
      <anchorfile>structcppmcp_1_1apps_1_1UiResourceMeta.html</anchorfile>
      <anchor>aee6b40ef60fb1a55868272939215e89e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>PermissionsPolicy</type>
      <name>permissions</name>
      <anchorfile>structcppmcp_1_1apps_1_1UiResourceMeta.html</anchorfile>
      <anchor>a9dc8cd34f5b2bba61056199504b886c2</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>domain</name>
      <anchorfile>structcppmcp_1_1apps_1_1UiResourceMeta.html</anchorfile>
      <anchor>aa028af5136853876f5f566b9f2b48005</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>bool</type>
      <name>prefers_border</name>
      <anchorfile>structcppmcp_1_1apps_1_1UiResourceMeta.html</anchorfile>
      <anchor>a1165bc93bde979a3f89b410c43e6bb79</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="class">
    <name>cppmcp::core::UriTemplate</name>
    <filename>classcppmcp_1_1core_1_1UriTemplate.html</filename>
    <member kind="typedef">
      <type>std::map&lt; std::string, nlohmann::json &gt;</type>
      <name>Variables</name>
      <anchorfile>classcppmcp_1_1core_1_1UriTemplate.html</anchorfile>
      <anchor>af841694a98950bb2e0d0ac215d0749df</anchor>
      <arglist></arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>expand</name>
      <anchorfile>classcppmcp_1_1core_1_1UriTemplate.html</anchorfile>
      <anchor>a518fa7f971a802aa8119b49f63fabe6e</anchor>
      <arglist>(const nlohmann::json &amp;variables) const</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; Variables &gt;</type>
      <name>match</name>
      <anchorfile>classcppmcp_1_1core_1_1UriTemplate.html</anchorfile>
      <anchor>a568e2fee1be764b54da4e3976b20df16</anchor>
      <arglist>(std::string_view uri) const</arglist>
    </member>
    <member kind="function">
      <type>const std::string &amp;</type>
      <name>source</name>
      <anchorfile>classcppmcp_1_1core_1_1UriTemplate.html</anchorfile>
      <anchor>a9b4d05c06e51f59672befab3b828f934</anchor>
      <arglist>() const noexcept</arglist>
    </member>
    <member kind="function" static="yes">
      <type>static UriTemplate</type>
      <name>parse</name>
      <anchorfile>classcppmcp_1_1core_1_1UriTemplate.html</anchorfile>
      <anchor>ae9d8ca270cd1d2ba798cfed73ad26676</anchor>
      <arglist>(std::string value)</arglist>
    </member>
  </compound>
  <compound kind="struct">
    <name>cppmcp::core::VersionNegotiation</name>
    <filename>structcppmcp_1_1core_1_1VersionNegotiation.html</filename>
    <member kind="variable">
      <type>std::optional&lt; ProtocolVersion &gt;</type>
      <name>selected</name>
      <anchorfile>structcppmcp_1_1core_1_1VersionNegotiation.html</anchorfile>
      <anchor>a8d1bf7f74e0740a16335c80a70698f5e</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::vector&lt; std::string &gt;</type>
      <name>supported</name>
      <anchorfile>structcppmcp_1_1core_1_1VersionNegotiation.html</anchorfile>
      <anchor>a728f6d69681b8f84e8d0f6976c4c3382</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>std::string</type>
      <name>requested</name>
      <anchorfile>structcppmcp_1_1core_1_1VersionNegotiation.html</anchorfile>
      <anchor>ad7e9477adbc253a6fbbab47c6cd6772b</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="namespace">
    <name>cppmcp</name>
    <filename>namespacecppmcp.html</filename>
    <namespace>cppmcp::apps</namespace>
    <namespace>cppmcp::auth</namespace>
    <namespace>cppmcp::client</namespace>
    <namespace>cppmcp::core</namespace>
    <namespace>cppmcp::examples</namespace>
    <namespace>cppmcp::net</namespace>
    <namespace>cppmcp::transport</namespace>
    <class kind="class">cppmcp::AppBuilder</class>
    <class kind="struct">cppmcp::AppSpec</class>
    <class kind="struct">cppmcp::AuthChallenge</class>
    <class kind="class">cppmcp::AuthRequired</class>
    <class kind="class">cppmcp::Client</class>
    <class kind="class">cppmcp::ClientCache</class>
    <class kind="struct">cppmcp::ClientInfo</class>
    <class kind="struct">cppmcp::ClientOptions</class>
    <class kind="struct">cppmcp::HeaderParamDefinition</class>
    <class kind="struct">cppmcp::HttpClientOptions</class>
    <class kind="class">cppmcp::IAuthProvider</class>
    <class kind="class">cppmcp::ILogger</class>
    <class kind="class">cppmcp::IMetricsSink</class>
    <class kind="class">cppmcp::InMemoryTaskStore</class>
    <class kind="struct">cppmcp::InputRequired</class>
    <class kind="class">cppmcp::InsufficientScope</class>
    <class kind="class">cppmcp::IRequestStateSubjectProvider</class>
    <class kind="class">cppmcp::ISamplingApprover</class>
    <class kind="class">cppmcp::ITaskStore</class>
    <class kind="class">cppmcp::ITracer</class>
    <class kind="struct">cppmcp::PromptResult</class>
    <class kind="struct">cppmcp::ReadResult</class>
    <class kind="class">cppmcp::RedactingLogger</class>
    <class kind="struct">cppmcp::Root</class>
    <class kind="struct">cppmcp::SamplingLimits</class>
    <class kind="struct">cppmcp::SamplingRequest</class>
    <class kind="struct">cppmcp::SamplingResult</class>
    <class kind="class">cppmcp::Server</class>
    <class kind="struct">cppmcp::ServerInfo</class>
    <class kind="struct">cppmcp::ServerLimits</class>
    <class kind="struct">cppmcp::ServerOptions</class>
    <class kind="class">cppmcp::StaticBearerProvider</class>
    <class kind="class">cppmcp::TaskHandle</class>
    <class kind="struct">cppmcp::TaskRecord</class>
    <class kind="struct">cppmcp::ToolAnnotation</class>
    <class kind="class">cppmcp::ToolBuilder</class>
    <class kind="class">cppmcp::ToolContext</class>
    <class kind="struct">cppmcp::ToolDefinition</class>
    <class kind="struct">cppmcp::ToolResult</class>
    <class kind="struct">cppmcp::TraceContext</class>
    <member kind="typedef">
      <type>std::variant&lt; nlohmann::json, TaskHandle &gt;</type>
      <name>ToolOutcome</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>aaa24ca30b2edbe3dbb2007c62a3ab6bb</anchor>
      <arglist></arglist>
    </member>
    <member kind="typedef">
      <type>std::function&lt; SamplingResult(const SamplingRequest &amp;)&gt;</type>
      <name>SamplingHandler</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>a415f84faf59ee36bb9468e232358ce2e</anchor>
      <arglist></arglist>
    </member>
    <member kind="typedef">
      <type>std::function&lt; std::vector&lt; Root &gt;()&gt;</type>
      <name>RootsProvider</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>a8bb8b8f565c351e9a06f791c88a6876f</anchor>
      <arglist></arglist>
    </member>
    <member kind="typedef">
      <type>std::variant&lt; nlohmann::json, ToolResult, InputRequired &gt;</type>
      <name>ToolHandlerResult</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>a83dbf185a1d1324b516c01a475d39196</anchor>
      <arglist></arglist>
    </member>
    <member kind="typedef">
      <type>ToolContext</type>
      <name>TaskContext</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>acf57338dacffb19c4b037899d80c7947</anchor>
      <arglist></arglist>
    </member>
    <member kind="typedef">
      <type>std::function&lt; ToolHandlerResult(const nlohmann::json &amp;, const nlohmann::json &amp;, ToolContext &amp;)&gt;</type>
      <name>ContextToolHandler</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>a4f2307d5aca2eb028a5d1872a2af74ce</anchor>
      <arglist></arglist>
    </member>
    <member kind="typedef">
      <type>std::function&lt; core::Message(const core::Request &amp;, ToolContext &amp;)&gt;</type>
      <name>RequestHandler</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>a40ed43280bf5564f1953c183f4956bfd</anchor>
      <arglist></arglist>
    </member>
    <member kind="typedef">
      <type>examples::FileResourceProvider</type>
      <name>FileResourceProvider</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>af0d1002c75d65292e01b0b7b6443b448</anchor>
      <arglist></arglist>
    </member>
    <member kind="enumeration">
      <type></type>
      <name>AppsListing</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>ac22e24e38fb7aa4020409b1bb83a3840</anchor>
      <arglist></arglist>
      <enumvalue file="namespacecppmcp.html" anchor="ac22e24e38fb7aa4020409b1bb83a3840af9f90eeaf400d228facde6bc48da5cfb">always</enumvalue>
      <enumvalue file="namespacecppmcp.html" anchor="ac22e24e38fb7aa4020409b1bb83a3840af11c177ae0a31aa44b0a2aa47abf6110">supported_only</enumvalue>
    </member>
    <member kind="enumeration">
      <type></type>
      <name>TaskStatus</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>a406b2174bb7652dc6f13c24d84e19032</anchor>
      <arglist></arglist>
      <enumvalue file="namespacecppmcp.html" anchor="a406b2174bb7652dc6f13c24d84e19032ac327b49efdca2668f28cd7b4beee54b3">working</enumvalue>
      <enumvalue file="namespacecppmcp.html" anchor="a406b2174bb7652dc6f13c24d84e19032aa55a779459b90b9615269089d3114bfb">input_required</enumvalue>
      <enumvalue file="namespacecppmcp.html" anchor="a406b2174bb7652dc6f13c24d84e19032aaa8fb77e57d1ca18d593e909729871fe">completed</enumvalue>
      <enumvalue file="namespacecppmcp.html" anchor="a406b2174bb7652dc6f13c24d84e19032a26934eb377001f66e37289a5c93fe284">failed</enumvalue>
      <enumvalue file="namespacecppmcp.html" anchor="a406b2174bb7652dc6f13c24d84e19032a38881e0a24039dc2621e1d6f86cb71f7">cancelled</enumvalue>
    </member>
    <member kind="enumeration">
      <type></type>
      <name>ToolTaskMode</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>a90679602063fdf21e6981ba2dd478525</anchor>
      <arglist></arglist>
      <enumvalue file="namespacecppmcp.html" anchor="a90679602063fdf21e6981ba2dd478525ac7561db7a418dd39b2201dfe110ab4a4">never</enumvalue>
      <enumvalue file="namespacecppmcp.html" anchor="a90679602063fdf21e6981ba2dd478525ad57c24f3fe52d16e7169b912dd647f0d">optional</enumvalue>
      <enumvalue file="namespacecppmcp.html" anchor="a90679602063fdf21e6981ba2dd478525af9f90eeaf400d228facde6bc48da5cfb">always</enumvalue>
    </member>
    <member kind="enumeration">
      <type></type>
      <name>NegotiationPolicy</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>ae895b807ad0d50337977ecb91fbc8666</anchor>
      <arglist></arglist>
      <enumvalue file="namespacecppmcp.html" anchor="ae895b807ad0d50337977ecb91fbc8666ad16d0d3f2f5a998e91538e1ea2ca6392">prefer_modern</enumvalue>
      <enumvalue file="namespacecppmcp.html" anchor="ae895b807ad0d50337977ecb91fbc8666a3d440ba9c8015b8dd09e81949647b480">modern_only</enumvalue>
      <enumvalue file="namespacecppmcp.html" anchor="ae895b807ad0d50337977ecb91fbc8666a5b4d65e6158da2f415921e86a46d951d">legacy_only</enumvalue>
      <enumvalue file="namespacecppmcp.html" anchor="ae895b807ad0d50337977ecb91fbc8666a7a0380387fa84206af337020486dc8d4">legacy_sse_only</enumvalue>
    </member>
    <member kind="enumeration">
      <type></type>
      <name>AuthAction</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>a358c59360e284886a44a6d333951f21c</anchor>
      <arglist></arglist>
      <enumvalue file="namespacecppmcp.html" anchor="a358c59360e284886a44a6d333951f21ca165e6d21e0a2cc9ebb32ca05f90e0fa7">retry</enumvalue>
      <enumvalue file="namespacecppmcp.html" anchor="a358c59360e284886a44a6d333951f21cae11185b6e35c1b767174dc988aa0f179">fail</enumvalue>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>redact_secrets</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>a3b1b012e8336a126daf1a1c9d1f9c916</anchor>
      <arglist>(std::string_view text)</arglist>
    </member>
    <member kind="function">
      <type>SamplingResult</type>
      <name>validate_sampling_result</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>a2ac7f1d782dce5c071ada6ac639bfcdb</anchor>
      <arglist>(const nlohmann::json &amp;value, std::size_t max_bytes=1024 *1024)</arglist>
    </member>
    <member kind="function">
      <type>std::vector&lt; Root &gt;</type>
      <name>validate_roots_result</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>a89b2c66928605a18405f91731fa90666</anchor>
      <arglist>(const nlohmann::json &amp;value, std::size_t max_roots=64, std::size_t max_uri_bytes=4096)</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>roots_to_json</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>abbcb0da27195ca5bb90a1fa051961db8</anchor>
      <arglist>(const std::vector&lt; Root &gt; &amp;roots)</arglist>
    </member>
    <member kind="function">
      <type>ToolBuilder &amp;</type>
      <name>operator_ui</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>acf2f210e03d0de37cebcbaee2e57213c</anchor>
      <arglist>(ToolBuilder &amp;builder, std::string resource_uri)</arglist>
    </member>
    <member kind="function">
      <type>const char *</type>
      <name>task_status_name</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>a517d453f3716dcd51695cc87d7eaceef</anchor>
      <arglist>(TaskStatus status) noexcept</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>task_timestamp_now</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>a7b6069b4d2b8e77b15c600618c6b6f7e</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>task_record_json</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>a20ae5505e4b1afdbf352c679f19dd90f</anchor>
      <arglist>(const TaskRecord &amp;task, bool include_result=true)</arglist>
    </member>
    <member kind="function">
      <type>std::vector&lt; AuthChallenge &gt;</type>
      <name>parse_www_authenticate</name>
      <anchorfile>namespacecppmcp.html</anchorfile>
      <anchor>a72881bdb8ec4a30f622c73879d29cc0f</anchor>
      <arglist>(const std::vector&lt; std::string &gt; &amp;values)</arglist>
    </member>
  </compound>
  <compound kind="namespace">
    <name>cppmcp::apps</name>
    <filename>namespacecppmcp_1_1apps.html</filename>
    <class kind="class">cppmcp::apps::AppBridge</class>
    <class kind="struct">cppmcp::apps::CspPolicy</class>
    <class kind="struct">cppmcp::apps::HostContext</class>
    <class kind="class">cppmcp::apps::HostContextProvider</class>
    <class kind="struct">cppmcp::apps::HostPolicy</class>
    <class kind="class">cppmcp::apps::IHostActions</class>
    <class kind="class">cppmcp::apps::InMemoryViewChannel</class>
    <class kind="class">cppmcp::apps::IUiResourceReviewer</class>
    <class kind="class">cppmcp::apps::IViewChannel</class>
    <class kind="class">cppmcp::apps::LintUiResourceReviewer</class>
    <class kind="struct">cppmcp::apps::PermissionsPolicy</class>
    <class kind="class">cppmcp::apps::PipeViewChannel</class>
    <class kind="struct">cppmcp::apps::ToolUiMeta</class>
    <class kind="struct">cppmcp::apps::UiLaunch</class>
    <class kind="struct">cppmcp::apps::UiResourceMeta</class>
    <member kind="function">
      <type>bool</type>
      <name>validate_csp_domain</name>
      <anchorfile>namespacecppmcp_1_1apps.html</anchorfile>
      <anchor>abcaa4df2cebebc11134cc069115b4d3a</anchor>
      <arglist>(std::string_view domain)</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>validate_csp</name>
      <anchorfile>namespacecppmcp_1_1apps.html</anchorfile>
      <anchor>adbd5495c5cb168b8525403f15fd512d6</anchor>
      <arglist>(const CspPolicy &amp;csp)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>validate_ui_resource_meta</name>
      <anchorfile>namespacecppmcp_1_1apps.html</anchorfile>
      <anchor>a999af32e866187f464f0f72c6759942b</anchor>
      <arglist>(const UiResourceMeta &amp;meta)</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>build_csp</name>
      <anchorfile>namespacecppmcp_1_1apps.html</anchorfile>
      <anchor>a04c0a1d898b64f23b89e2030f0e2a319</anchor>
      <arglist>(const UiResourceMeta &amp;meta)</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>build_permissions_allow</name>
      <anchorfile>namespacecppmcp_1_1apps.html</anchorfile>
      <anchor>a1cd826c94b7316a76e84e90794cbe705</anchor>
      <arglist>(const PermissionsPolicy &amp;permissions)</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>tool_ui_meta_to_json</name>
      <anchorfile>namespacecppmcp_1_1apps.html</anchorfile>
      <anchor>a2ec60539d2fecc6c4b87e88094f9339c</anchor>
      <arglist>(const ToolUiMeta &amp;meta)</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; ToolUiMeta &gt;</type>
      <name>tool_ui_meta_from_json</name>
      <anchorfile>namespacecppmcp_1_1apps.html</anchorfile>
      <anchor>aeb303f05bfc8f5dbb98782a7d0b9d600</anchor>
      <arglist>(const nlohmann::json &amp;value)</arglist>
    </member>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>ui_resource_meta_to_json</name>
      <anchorfile>namespacecppmcp_1_1apps.html</anchorfile>
      <anchor>ab90c803e5bba2ee47ea9af196ba507ba</anchor>
      <arglist>(const UiResourceMeta &amp;meta)</arglist>
    </member>
    <member kind="function">
      <type>UiResourceMeta</type>
      <name>ui_resource_meta_from_json</name>
      <anchorfile>namespacecppmcp_1_1apps.html</anchorfile>
      <anchor>a31b9103058ac9986f4dacfe2762fa27a</anchor>
      <arglist>(const nlohmann::json &amp;value)</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>client_supports_ui</name>
      <anchorfile>namespacecppmcp_1_1apps.html</anchorfile>
      <anchor>adfc0d689606c12ef38e271dd14bf2424</anchor>
      <arglist>(const nlohmann::json &amp;capabilities)</arglist>
    </member>
    <member kind="function">
      <type>std::vector&lt; std::string &gt;</type>
      <name>lint_app_html</name>
      <anchorfile>namespacecppmcp_1_1apps.html</anchorfile>
      <anchor>a1c7ffe23c81f83d088b2a39c1ad49ccd</anchor>
      <arglist>(std::string_view html)</arglist>
    </member>
    <member kind="variable">
      <type>constexpr const char *</type>
      <name>kUiExtensionId</name>
      <anchorfile>namespacecppmcp_1_1apps.html</anchorfile>
      <anchor>af37ebf6c6765ee088a0942653b0bd5dd</anchor>
      <arglist></arglist>
    </member>
    <member kind="variable">
      <type>constexpr const char *</type>
      <name>kAppMimeType</name>
      <anchorfile>namespacecppmcp_1_1apps.html</anchorfile>
      <anchor>a53b945737de10c44d7f9bc1782420459</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="namespace">
    <name>cppmcp::auth</name>
    <filename>namespacecppmcp_1_1auth.html</filename>
    <class kind="struct">cppmcp::auth::AuthContext</class>
    <class kind="struct">cppmcp::auth::ExchangedToken</class>
    <class kind="class">cppmcp::auth::IntrospectionVerifier</class>
    <class kind="struct">cppmcp::auth::IntrospectionVerifierOptions</class>
    <class kind="class">cppmcp::auth::IRateLimiter</class>
    <class kind="class">cppmcp::auth::ITokenExchanger</class>
    <class kind="class">cppmcp::auth::ITokenVerifier</class>
    <class kind="class">cppmcp::auth::JwtVerifier</class>
    <class kind="struct">cppmcp::auth::JwtVerifierOptions</class>
    <class kind="struct">cppmcp::auth::RequestView</class>
    <class kind="class">cppmcp::auth::ScopeHierarchy</class>
    <class kind="class">cppmcp::auth::StaticBearerAuthenticator</class>
    <class kind="class">cppmcp::auth::TokenVerificationError</class>
    <member kind="typedef">
      <type>std::set&lt; std::string &gt;</type>
      <name>ScopeSet</name>
      <anchorfile>namespacecppmcp_1_1auth.html</anchorfile>
      <anchor>ac91628a034d869e04eb86c2b37ef7b13</anchor>
      <arglist></arglist>
    </member>
    <member kind="typedef">
      <type>std::function&lt; ScopeSet(const RequestView &amp;)&gt;</type>
      <name>DynamicScopeRequirements</name>
      <anchorfile>namespacecppmcp_1_1auth.html</anchorfile>
      <anchor>adf1eca7b1cab07af7f0f30ed96c2d7f0</anchor>
      <arglist></arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>valid_scope_token</name>
      <anchorfile>namespacecppmcp_1_1auth.html</anchorfile>
      <anchor>ac6ac4b87e7453c609de8f200f2e22e4f</anchor>
      <arglist>(std::string_view scope) noexcept</arglist>
    </member>
    <member kind="function">
      <type>ScopeSet</type>
      <name>parse_scope_set</name>
      <anchorfile>namespacecppmcp_1_1auth.html</anchorfile>
      <anchor>a277689918a83cac2052d419bd5ba0b3f</anchor>
      <arglist>(std::string_view value)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>validate_scope_set</name>
      <anchorfile>namespacecppmcp_1_1auth.html</anchorfile>
      <anchor>aa002c152aa9b1c8919edff71f7fa399a</anchor>
      <arglist>(const ScopeSet &amp;scopes)</arglist>
    </member>
  </compound>
  <compound kind="namespace">
    <name>cppmcp::client</name>
    <filename>namespacecppmcp_1_1client.html</filename>
    <class kind="class">cppmcp::client::ClientRegistrationStore</class>
    <class kind="class">cppmcp::client::CredentialManagerTokenStore</class>
    <class kind="class">cppmcp::client::FileTokenStore</class>
    <class kind="class">cppmcp::client::IClientInfoPrompt</class>
    <class kind="class">cppmcp::client::ITokenStore</class>
    <class kind="class">cppmcp::client::IUserAgentLauncher</class>
    <class kind="class">cppmcp::client::KeychainTokenStore</class>
    <class kind="class">cppmcp::client::MemoryTokenStore</class>
    <class kind="struct">cppmcp::client::OAuthClientRegistration</class>
    <class kind="class">cppmcp::client::OAuthError</class>
    <class kind="class">cppmcp::client::OAuthProvider</class>
    <class kind="struct">cppmcp::client::OAuthProviderOptions</class>
    <class kind="struct">cppmcp::client::OAuthToken</class>
    <class kind="struct">cppmcp::client::OAuthTokenKey</class>
    <class kind="class">cppmcp::client::SecretServiceTokenStore</class>
    <member kind="function">
      <type>nlohmann::json</type>
      <name>parse_oauth_metadata_document</name>
      <anchorfile>namespacecppmcp_1_1client.html</anchorfile>
      <anchor>a294d3be0ebf42dc894b12b1ea6d73dcd</anchor>
      <arglist>(std::string_view document)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>CPPMCP_OAUTH_ERROR</name>
      <anchorfile>namespacecppmcp_1_1client.html</anchorfile>
      <anchor>a58cffd23dbd077c8e695c068e820ea19</anchor>
      <arglist>(PkceUnsupported, &quot;pkce_unsupported&quot;)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>CPPMCP_OAUTH_ERROR</name>
      <anchorfile>namespacecppmcp_1_1client.html</anchorfile>
      <anchor>a000d6db2183c0280462f614a371b8fae</anchor>
      <arglist>(IssuerMismatch, &quot;issuer_mismatch&quot;)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>CPPMCP_OAUTH_ERROR</name>
      <anchorfile>namespacecppmcp_1_1client.html</anchorfile>
      <anchor>abd5d74d7477a7a048d76d092888d17af</anchor>
      <arglist>(IssMismatch, &quot;iss_mismatch&quot;)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>CPPMCP_OAUTH_ERROR</name>
      <anchorfile>namespacecppmcp_1_1client.html</anchorfile>
      <anchor>a9499d9d3a1e2b62c8656309cb6ddedc2</anchor>
      <arglist>(IssMissing, &quot;iss_missing&quot;)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>CPPMCP_OAUTH_ERROR</name>
      <anchorfile>namespacecppmcp_1_1client.html</anchorfile>
      <anchor>af56b65939bc5b2cc2d8cbeca6c62c679</anchor>
      <arglist>(StateMismatch, &quot;state_mismatch&quot;)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>CPPMCP_OAUTH_ERROR</name>
      <anchorfile>namespacecppmcp_1_1client.html</anchorfile>
      <anchor>acd444ee816bc4f0fe9241c8c512c1c54</anchor>
      <arglist>(ResourceMismatch, &quot;resource_mismatch&quot;)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>CPPMCP_OAUTH_ERROR</name>
      <anchorfile>namespacecppmcp_1_1client.html</anchorfile>
      <anchor>a6298bed4365151207bbdf72b8b9c5ccf</anchor>
      <arglist>(NoRegistrationMethod, &quot;no_registration&quot;)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>CPPMCP_OAUTH_ERROR</name>
      <anchorfile>namespacecppmcp_1_1client.html</anchorfile>
      <anchor>aa48a386c62fc8284cf35c933b5444474</anchor>
      <arglist>(StepUpLimitExceeded, &quot;stepup_limit&quot;)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>CPPMCP_OAUTH_ERROR</name>
      <anchorfile>namespacecppmcp_1_1client.html</anchorfile>
      <anchor>a7ccdde05c00c3d9e95e6992ca1e2ae04</anchor>
      <arglist>(PrmMissing, &quot;prm_missing&quot;)</arglist>
    </member>
    <member kind="function">
      <type></type>
      <name>CPPMCP_OAUTH_ERROR</name>
      <anchorfile>namespacecppmcp_1_1client.html</anchorfile>
      <anchor>a2182acbac92f9665178af0c6f90e1be5</anchor>
      <arglist>(UserCancelled, &quot;user_cancelled&quot;)</arglist>
    </member>
  </compound>
  <compound kind="namespace">
    <name>cppmcp::core</name>
    <filename>namespacecppmcp_1_1core.html</filename>
    <namespace>cppmcp::core::log</namespace>
    <namespace>cppmcp::core::meta</namespace>
    <class kind="class">cppmcp::core::Connection</class>
    <class kind="struct">cppmcp::core::ErrorResponse</class>
    <class kind="class">cppmcp::core::HmacRequestStateCodec</class>
    <class kind="class">cppmcp::core::ICompiledSchema</class>
    <class kind="class">cppmcp::core::IExecutor</class>
    <class kind="class">cppmcp::core::IRequestStateCodec</class>
    <class kind="class">cppmcp::core::ISchemaValidator</class>
    <class kind="class">cppmcp::core::ITransport</class>
    <class kind="class">cppmcp::core::MemoryTransport</class>
    <class kind="struct">cppmcp::core::Notification</class>
    <class kind="struct">cppmcp::core::ProtocolVersion</class>
    <class kind="struct">cppmcp::core::Request</class>
    <class kind="struct">cppmcp::core::RequestStateBinding</class>
    <class kind="struct">cppmcp::core::RequestStateClaims</class>
    <class kind="struct">cppmcp::core::RequestStateKey</class>
    <class kind="struct">cppmcp::core::ResultResponse</class>
    <class kind="struct">cppmcp::core::RpcError</class>
    <class kind="struct">cppmcp::core::SchemaValidationError</class>
    <class kind="struct">cppmcp::core::SchemaValidationLimits</class>
    <class kind="class">cppmcp::core::ThreadPoolExecutor</class>
    <class kind="class">cppmcp::core::UriTemplate</class>
    <class kind="struct">cppmcp::core::VersionNegotiation</class>
    <member kind="typedef">
      <type>nlohmann::json</type>
      <name>Json</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>a2014fc76c835e8e30f9d9e662b7b938d</anchor>
      <arglist></arglist>
    </member>
    <member kind="typedef">
      <type>std::variant&lt; std::string, std::int64_t &gt;</type>
      <name>RequestId</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>a2a5e901b2c769e802c3473cfe4b8c757</anchor>
      <arglist></arglist>
    </member>
    <member kind="typedef">
      <type>std::variant&lt; Request, Notification, ResultResponse, ErrorResponse &gt;</type>
      <name>Message</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>ae8bc918b02db5e6957d11dab9f8690d3</anchor>
      <arglist></arglist>
    </member>
    <member kind="typedef">
      <type>std::variant&lt; Message, RpcError &gt;</type>
      <name>ParseOutcome</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>a0ffc135c5452564cf1ca37d025dbd151</anchor>
      <arglist></arglist>
    </member>
    <member kind="enumeration">
      <type></type>
      <name>ErrorCode</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>a268cd0288fcbf5ba879c85cb0079ba71</anchor>
      <arglist></arglist>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="a268cd0288fcbf5ba879c85cb0079ba71a456e19aeafa334241c7ff3f589547f9d">parse_error</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="a268cd0288fcbf5ba879c85cb0079ba71a75e1a290623918967656121b50d5322b">invalid_request</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="a268cd0288fcbf5ba879c85cb0079ba71a42775ee0e814d0e076ff1988abfa29d7">method_not_found</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="a268cd0288fcbf5ba879c85cb0079ba71a3d1d7ba267a30a2329cc2ed969610bb6">invalid_params</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="a268cd0288fcbf5ba879c85cb0079ba71a3d9fd48f8a61d2ef1bcabffb3e2c2336">internal_error</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="a268cd0288fcbf5ba879c85cb0079ba71a5f243e236d9e6559dc01ba7b4107a2e2">header_mismatch</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="a268cd0288fcbf5ba879c85cb0079ba71a88bd75d10faf169ec0137dced7fea2e0">missing_required_client_capability</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="a268cd0288fcbf5ba879c85cb0079ba71a2bbaf48a16a288cf5d683a6db0d6c972">unsupported_protocol_version</enumvalue>
    </member>
    <member kind="enumeration">
      <type></type>
      <name>CloseReason</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>ae2ffe45fb26ebdfbe27c995c25ca7a3a</anchor>
      <arglist></arglist>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="ae2ffe45fb26ebdfbe27c995c25ca7a3aafea087517c26fadd409bd4b9dc642555">normal</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="ae2ffe45fb26ebdfbe27c995c25ca7a3aa2e51b1ab42e8a4a67f3445174be5191b">eof</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="ae2ffe45fb26ebdfbe27c995c25ca7a3aa456e19aeafa334241c7ff3f589547f9d">parse_error</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="ae2ffe45fb26ebdfbe27c995c25ca7a3aa90272dda245ae1fb3cf197e91a8689dc">timeout</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="ae2ffe45fb26ebdfbe27c995c25ca7a3aacb5e100e5a9a3e7f6d1fd97512215282">error</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="ae2ffe45fb26ebdfbe27c995c25ca7a3aa6e5f4ffd160af47032bf328609b57d8b">child_exit</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="ae2ffe45fb26ebdfbe27c995c25ca7a3aa5924f03a95ee6f7277e5bdd1e81b8fdc">shutdown</enumvalue>
    </member>
    <member kind="enumeration">
      <type></type>
      <name>CancellationStrategy</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>a16c4e52f15d1deaa9da2a75d0ae841be</anchor>
      <arglist></arglist>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="a16c4e52f15d1deaa9da2a75d0ae841bea0cfd653d5d3e1e9fdbb644523d77971d">notification</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="a16c4e52f15d1deaa9da2a75d0ae841bea625f40d6af4cf7a5952b2840befb139d">abort_stream</enumvalue>
    </member>
    <member kind="enumeration">
      <type></type>
      <name>ProtocolEra</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>acc0dcd9cb06796f84da017390b563039</anchor>
      <arglist></arglist>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="acc0dcd9cb06796f84da017390b563039aae74ea4e2e865ed3fd60c18a06e69c65">modern</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core.html" anchor="acc0dcd9cb06796f84da017390b563039a228c70bfc5589c58c044e03fff0e17eb">legacy</enumvalue>
    </member>
    <member kind="function">
      <type>ParseOutcome</type>
      <name>parse_message</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>a3cbb14dc871565a8582715e84945e7c1</anchor>
      <arglist>(std::string_view input, bool allow_batch=false) noexcept</arglist>
    </member>
    <member kind="function">
      <type>Json</type>
      <name>to_json</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>ae7bff8acb418d4d7fd193ffac573c7ad</anchor>
      <arglist>(const Message &amp;message)</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>serialize_message</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>ad6343e4fc350bf196ad43e2aa70253c1</anchor>
      <arglist>(const Message &amp;message)</arglist>
    </member>
    <member kind="function">
      <type>Json</type>
      <name>error_response</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>a3a1cd7bd41d49ca8b59186d8a3b9ef1d</anchor>
      <arglist>(const RpcError &amp;error, std::optional&lt; RequestId &gt; id=std::nullopt)</arglist>
    </member>
    <member kind="function">
      <type>RpcError</type>
      <name>protocol_error</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>aa1dee462d4b14c4b2257c3b8d5798cca</anchor>
      <arglist>(ErrorCode code, std::string message, std::optional&lt; Json &gt; data=std::nullopt)</arglist>
    </member>
    <member kind="function">
      <type>std::shared_ptr&lt; ISchemaValidator &gt;</type>
      <name>make_json_schema_validator</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>aa10c88741347386410b85c1a5465e626</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>validate_elicitation_form_schema</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>a5fbfadd297b043c678084aab2d3dac38</anchor>
      <arglist>(const nlohmann::json &amp;schema)</arglist>
    </member>
    <member kind="function">
      <type>std::pair&lt; std::shared_ptr&lt; MemoryTransport &gt;, std::shared_ptr&lt; MemoryTransport &gt; &gt;</type>
      <name>make_memory_transport_pair</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>a8833c7c94e229ea0c3fa087242698486</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>const std::vector&lt; ProtocolVersion &gt; &amp;</type>
      <name>known_protocol_versions</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>aea5ea598f4c6bc6672330cd87158d366</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; ProtocolVersion &gt;</type>
      <name>highest_common_version</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>ab8935d824a3844d542181709b69f1295</anchor>
      <arglist>(const std::vector&lt; std::string &gt; &amp;client_versions, const std::vector&lt; std::string &gt; &amp;server_versions)</arglist>
    </member>
    <member kind="function">
      <type>VersionNegotiation</type>
      <name>negotiate_version</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>a2f6982731cd9e8830e4ac76f1fc933c8</anchor>
      <arglist>(std::string requested, const std::vector&lt; std::string &gt; &amp;server_versions)</arglist>
    </member>
    <member kind="function">
      <type>RpcError</type>
      <name>unsupported_protocol_version_error</name>
      <anchorfile>namespacecppmcp_1_1core.html</anchorfile>
      <anchor>a156f94745cfd479e6c71c2f3ef8a39e5</anchor>
      <arglist>(std::string requested, const std::vector&lt; std::string &gt; &amp;supported)</arglist>
    </member>
  </compound>
  <compound kind="namespace">
    <name>cppmcp::core::log</name>
    <filename>namespacecppmcp_1_1core_1_1log.html</filename>
    <namespace>cppmcp::core::log::detail</namespace>
    <member kind="enumeration">
      <type></type>
      <name>Level</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log.html</anchorfile>
      <anchor>a93ced710ebe9db69dd1cbee6d554237c</anchor>
      <arglist></arglist>
      <enumvalue file="namespacecppmcp_1_1core_1_1log.html" anchor="a93ced710ebe9db69dd1cbee6d554237ca04a75036e9d520bb983c5ed03b8d0182">trace</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core_1_1log.html" anchor="a93ced710ebe9db69dd1cbee6d554237caad42f6697b035b7580e4fef93be20b4d">debug</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core_1_1log.html" anchor="a93ced710ebe9db69dd1cbee6d554237cacaf9b6b99962bf5c2264824231d7a40c">info</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core_1_1log.html" anchor="a93ced710ebe9db69dd1cbee6d554237ca1ea4c3ab05ee0c6d4de30740443769cb">warn</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core_1_1log.html" anchor="a93ced710ebe9db69dd1cbee6d554237cacb5e100e5a9a3e7f6d1fd97512215282">error</enumvalue>
      <enumvalue file="namespacecppmcp_1_1core_1_1log.html" anchor="a93ced710ebe9db69dd1cbee6d554237ca3262d48df5d75e3452f0f16b313b7808">off</enumvalue>
    </member>
    <member kind="function">
      <type>const char *</type>
      <name>level_name</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log.html</anchorfile>
      <anchor>a1c63e7b87717e19970e4bb834631bb93</anchor>
      <arglist>(Level level)</arglist>
    </member>
    <member kind="function">
      <type>Level</type>
      <name>parse_level</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log.html</anchorfile>
      <anchor>a5f1b66cf3599f38165b46f57f2144088</anchor>
      <arglist>(std::string_view text, Level fallback)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>configure</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log.html</anchorfile>
      <anchor>afec5206209106c565d7e287eec83d282</anchor>
      <arglist>(Level default_level)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>set_level</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log.html</anchorfile>
      <anchor>a8a81f81de1880ce68ae4cacfc5659b6d</anchor>
      <arglist>(Level level)</arglist>
    </member>
    <member kind="function">
      <type>Level</type>
      <name>level</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log.html</anchorfile>
      <anchor>af6fe642f203d94c68ae9bdfae32f68a6</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>enabled</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log.html</anchorfile>
      <anchor>ac72a05fc82e5c2f01b49f7424a876ed2</anchor>
      <arglist>(Level candidate)</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>set_file</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log.html</anchorfile>
      <anchor>a3c21f607e6f969437cd6f5c42647678a</anchor>
      <arglist>(const std::string &amp;path)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>write</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log.html</anchorfile>
      <anchor>a46cb7b7e88d01c7ffd0b225ee8c4a28f</anchor>
      <arglist>(Level level_value, const char *file, int line, const char *function, std::string_view message)</arglist>
    </member>
  </compound>
  <compound kind="namespace">
    <name>cppmcp::core::log::detail</name>
    <filename>namespacecppmcp_1_1core_1_1log_1_1detail.html</filename>
    <class kind="struct">cppmcp::core::log::detail::State</class>
    <member kind="function">
      <type>Level</type>
      <name>level_from_env</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log_1_1detail.html</anchorfile>
      <anchor>a30b0f75830b63d27911ab6292e4ff150</anchor>
      <arglist>(Level fallback)</arglist>
    </member>
    <member kind="function">
      <type>State &amp;</type>
      <name>state</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log_1_1detail.html</anchorfile>
      <anchor>a29af8a45762b44deddae29203398718f</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>int</type>
      <name>process_id</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log_1_1detail.html</anchorfile>
      <anchor>ab00f4b370e8fd96425a59a056fab7359</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>int</type>
      <name>thread_number</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log_1_1detail.html</anchorfile>
      <anchor>a1771aeef0a88e44cc8896c5abe7a77ff</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>timestamp_now</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log_1_1detail.html</anchorfile>
      <anchor>a80ead566ab299c318339706a6686f599</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>std::string_view</type>
      <name>base_name</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log_1_1detail.html</anchorfile>
      <anchor>ad7349ee7e8c9d06901660237d08aee92</anchor>
      <arglist>(std::string_view path)</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>short_function_name</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log_1_1detail.html</anchorfile>
      <anchor>a5204e4a4b924bdd44404dd70f6f02f7f</anchor>
      <arglist>(std::string_view pretty)</arglist>
    </member>
    <member kind="variable">
      <type>constexpr std::size_t</type>
      <name>kMaxMessageBytes</name>
      <anchorfile>namespacecppmcp_1_1core_1_1log_1_1detail.html</anchorfile>
      <anchor>ae1190d34ddf51356fe08620d58e7f200</anchor>
      <arglist></arglist>
    </member>
  </compound>
  <compound kind="namespace">
    <name>cppmcp::core::meta</name>
    <filename>namespacecppmcp_1_1core_1_1meta.html</filename>
    <member kind="function">
      <type>std::optional&lt; Json &gt;</type>
      <name>get_optional</name>
      <anchorfile>namespacecppmcp_1_1core_1_1meta.html</anchorfile>
      <anchor>a58733ef73b24f8f6057545e11e095cf8</anchor>
      <arglist>(const Json &amp;params, std::string_view key)</arglist>
    </member>
    <member kind="function">
      <type>Json</type>
      <name>get</name>
      <anchorfile>namespacecppmcp_1_1core_1_1meta.html</anchorfile>
      <anchor>a7868c905e0098750bac94388751e98dd</anchor>
      <arglist>(const Json &amp;params, std::string_view key, const Json &amp;fallback=Json())</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>get_string</name>
      <anchorfile>namespacecppmcp_1_1core_1_1meta.html</anchorfile>
      <anchor>a6d2c2f29079c04863229f5ed4f61a926</anchor>
      <arglist>(const Json &amp;params, std::string_view key, std::string_view fallback=&quot;&quot;)</arglist>
    </member>
    <member kind="function">
      <type>Json</type>
      <name>get_meta</name>
      <anchorfile>namespacecppmcp_1_1core_1_1meta.html</anchorfile>
      <anchor>a6a09dc502dacb937ffe3c215b2b7603c</anchor>
      <arglist>(const Json &amp;params)</arglist>
    </member>
    <member kind="function">
      <type>Json</type>
      <name>get_meta_value</name>
      <anchorfile>namespacecppmcp_1_1core_1_1meta.html</anchorfile>
      <anchor>a88d8c35bc811ba15b67c8ac624a4c905</anchor>
      <arglist>(const Json &amp;params, std::string_view key, const Json &amp;fallback=Json())</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; Json &gt;</type>
      <name>get_meta_optional</name>
      <anchorfile>namespacecppmcp_1_1core_1_1meta.html</anchorfile>
      <anchor>a9e28959775689e91683725786b119518</anchor>
      <arglist>(const Json &amp;params, std::string_view key)</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>protocol_version</name>
      <anchorfile>namespacecppmcp_1_1core_1_1meta.html</anchorfile>
      <anchor>a3cb39febf44b47a7476752604503918c</anchor>
      <arglist>(const Json &amp;params, std::string_view fallback=&quot;&quot;)</arglist>
    </member>
    <member kind="function">
      <type>Json</type>
      <name>client_capabilities</name>
      <anchorfile>namespacecppmcp_1_1core_1_1meta.html</anchorfile>
      <anchor>acaf5c40b8d1427036c2064607b8f1249</anchor>
      <arglist>(const Json &amp;params)</arglist>
    </member>
    <member kind="function">
      <type>Json</type>
      <name>client_info</name>
      <anchorfile>namespacecppmcp_1_1core_1_1meta.html</anchorfile>
      <anchor>ae4171a6ed27ad22b6fca71650ab904f9</anchor>
      <arglist>(const Json &amp;params)</arglist>
    </member>
    <member kind="function">
      <type>Json</type>
      <name>log_level</name>
      <anchorfile>namespacecppmcp_1_1core_1_1meta.html</anchorfile>
      <anchor>ac68a412e13b4b7ec60fb38eff613694a</anchor>
      <arglist>(const Json &amp;params)</arglist>
    </member>
    <member kind="function">
      <type>Json</type>
      <name>server_info</name>
      <anchorfile>namespacecppmcp_1_1core_1_1meta.html</anchorfile>
      <anchor>a676ef72d4fcd4f5b54570e615ccf4c58</anchor>
      <arglist>(const Json &amp;params)</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>progress_token</name>
      <anchorfile>namespacecppmcp_1_1core_1_1meta.html</anchorfile>
      <anchor>a3ec740aa5f157e1a8ef47d7e4527d294</anchor>
      <arglist>(const Json &amp;params, std::string_view fallback=&quot;&quot;)</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>traceparent</name>
      <anchorfile>namespacecppmcp_1_1core_1_1meta.html</anchorfile>
      <anchor>a5730947fa413d8847428d7101eda2a53</anchor>
      <arglist>(const Json &amp;params, std::string_view fallback=&quot;&quot;)</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>tracestate</name>
      <anchorfile>namespacecppmcp_1_1core_1_1meta.html</anchorfile>
      <anchor>a7ee302ed07bbbfbbf6f29bb2ed6851fa</anchor>
      <arglist>(const Json &amp;params, std::string_view fallback=&quot;&quot;)</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>baggage</name>
      <anchorfile>namespacecppmcp_1_1core_1_1meta.html</anchorfile>
      <anchor>ae0132ee1a05c139d420c6f5e7593371a</anchor>
      <arglist>(const Json &amp;params, std::string_view fallback=&quot;&quot;)</arglist>
    </member>
  </compound>
  <compound kind="namespace">
    <name>cppmcp::examples</name>
    <filename>namespacecppmcp_1_1examples.html</filename>
    <namespace>cppmcp::examples::detail</namespace>
    <class kind="struct">cppmcp::examples::CacheHint</class>
    <class kind="struct">cppmcp::examples::FeatureOptions</class>
    <class kind="class">cppmcp::examples::FeatureRegistry</class>
    <class kind="class">cppmcp::examples::FileResourceProvider</class>
    <class kind="class">cppmcp::examples::ICompletionProvider</class>
    <class kind="struct">cppmcp::examples::PromptArgument</class>
    <class kind="class">cppmcp::examples::PromptBuilder</class>
    <class kind="struct">cppmcp::examples::PromptDefinition</class>
    <class kind="class">cppmcp::examples::ResourceBuilder</class>
    <class kind="struct">cppmcp::examples::ResourceContent</class>
    <class kind="struct">cppmcp::examples::ResourceDefinition</class>
    <class kind="class">cppmcp::examples::ResourceTemplateBuilder</class>
    <class kind="struct">cppmcp::examples::ResourceTemplateDefinition</class>
    <member kind="typedef">
      <type>nlohmann::json</type>
      <name>Json</name>
      <anchorfile>namespacecppmcp_1_1examples.html</anchorfile>
      <anchor>a2889388927e10ed371a59031aaa60c07</anchor>
      <arglist></arglist>
    </member>
    <member kind="typedef">
      <type>std::function&lt; std::vector&lt; std::string &gt;(const std::string &amp;value, const Json &amp;context)&gt;</type>
      <name>CompletionFn</name>
      <anchorfile>namespacecppmcp_1_1examples.html</anchorfile>
      <anchor>a6cae7baca316e0b4a9c760987370c372</anchor>
      <arglist></arglist>
    </member>
    <member kind="typedef">
      <type>ToolContext</type>
      <name>CallContext</name>
      <anchorfile>namespacecppmcp_1_1examples.html</anchorfile>
      <anchor>a6cf26c43c1d56e0c7c1e237a1edd7b04</anchor>
      <arglist></arglist>
    </member>
    <member kind="function">
      <type>std::shared_ptr&lt; const ICompletionProvider &gt;</type>
      <name>prefix_provider</name>
      <anchorfile>namespacecppmcp_1_1examples.html</anchorfile>
      <anchor>a7576267afe41aeca94ed8c7a9219835a</anchor>
      <arglist>(std::vector&lt; std::string &gt; values)</arglist>
    </member>
    <member kind="function">
      <type>FeatureRegistry::ToolExecutor</type>
      <name>make_tool_executor</name>
      <anchorfile>namespacecppmcp_1_1examples.html</anchorfile>
      <anchor>a4c28a01ba9dfa385260b1aca743ef88f</anchor>
      <arglist>(Server &amp;server)</arglist>
    </member>
  </compound>
  <compound kind="namespace">
    <name>cppmcp::examples::detail</name>
    <filename>namespacecppmcp_1_1examples_1_1detail.html</filename>
    <member kind="function">
      <type>std::string</type>
      <name>iso8601</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>a2644f82e93a48d4cce48881e2ae41022</anchor>
      <arglist>(std::chrono::system_clock::time_point tp)</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>lower</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>a7c8b5b88ebaf1043252c8ff0b87fa53a</anchor>
      <arglist>(std::string value)</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>percent_decode</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>a8eb2a4b0c81923b2cb6633b6ffe08280</anchor>
      <arglist>(std::string_view in)</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; std::map&lt; std::string, std::string &gt; &gt;</type>
      <name>match_uri_template</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>a8e17657ebd896a0a51d2ff02693746f7</anchor>
      <arglist>(std::string_view tmpl, std::string_view uri)</arglist>
    </member>
    <member kind="function">
      <type>core::Message</type>
      <name>ok</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>a85a01b3c08cad6ee220b42da23ba0817</anchor>
      <arglist>(const core::Request &amp;request, Json result)</arglist>
    </member>
    <member kind="function">
      <type>core::Message</type>
      <name>fail</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>ae49e68c1ffb8425b1b14a9a4f5db92a1</anchor>
      <arglist>(const core::Request &amp;request, std::int32_t code, std::string message, std::optional&lt; Json &gt; data=std::nullopt)</arglist>
    </member>
    <member kind="function">
      <type>core::Message</type>
      <name>invalid_params</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>a4eb1321f01707fe42c8cc03bbe1d25a2</anchor>
      <arglist>(const core::Request &amp;request, std::string message)</arglist>
    </member>
    <member kind="function">
      <type>core::Message</type>
      <name>internal_error</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>a851a73c90697af1e8f72a86f323e5bf9</anchor>
      <arglist>(const core::Request &amp;request, std::string message)</arglist>
    </member>
    <member kind="function">
      <type>std::uint64_t</type>
      <name>next_cursor_namespace</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>aaab94bb03d2a42626096ff77a016fc2b</anchor>
      <arglist>()</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>base64url_encode</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>a20c19e12d809620f5d5f312ec8b1991f</anchor>
      <arglist>(std::string_view input)</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; std::string &gt;</type>
      <name>base64url_decode</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>ad99fc119a46e43e7c3f1c23effbdb559</anchor>
      <arglist>(std::string_view input)</arglist>
    </member>
    <member kind="function">
      <type>std::uint32_t</type>
      <name>cursor_checksum</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>aad3bf77902b3f15ede1b1d238c1d94ff</anchor>
      <arglist>(std::string_view value)</arglist>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>encode_cursor</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>aded9817a47bc0d254add3973662e6cba</anchor>
      <arglist>(std::uint64_t cursor_namespace, std::string_view kind, std::uint64_t sequence)</arglist>
    </member>
    <member kind="function">
      <type>std::optional&lt; std::uint64_t &gt;</type>
      <name>parse_cursor</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>a0c0dd6725771664b9394d95b6749c319</anchor>
      <arglist>(const Json &amp;params, std::uint64_t cursor_namespace, std::string_view expected_kind)</arglist>
    </member>
    <member kind="function">
      <type>Json</type>
      <name>page</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>a636ad07b47bfc706128da7c9bc132ea8</anchor>
      <arglist>(const std::vector&lt; Json &gt; &amp;items, const std::vector&lt; std::uint64_t &gt; &amp;sequences, std::uint64_t after_sequence, std::size_t page_size, const char *key, const char *cursor_kind, std::uint64_t cursor_namespace)</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>modern_request</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>a2d6f40e43e0de879877d484a2c1aa177</anchor>
      <arglist>(const Json &amp;params)</arglist>
    </member>
    <member kind="function">
      <type>Json</type>
      <name>complete_result</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>a1e234464a167b7f3ed48006f9f03edb2</anchor>
      <arglist>(const core::Request &amp;request, Json result, std::optional&lt; std::int64_t &gt; ttl_ms=std::nullopt, std::string cache_scope=&quot;public&quot;)</arglist>
    </member>
    <member kind="function">
      <type>void</type>
      <name>put_if</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>a8b91bb76fdc6a857f04c42836a6d0b39</anchor>
      <arglist>(Json &amp;target, const char *key, const std::string &amp;value)</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>is_terminal</name>
      <anchorfile>namespacecppmcp_1_1examples_1_1detail.html</anchorfile>
      <anchor>a6db3c575fcd9263f140050fe3c084579</anchor>
      <arglist>(const std::string &amp;status)</arglist>
    </member>
  </compound>
  <compound kind="namespace">
    <name>cppmcp::net</name>
    <filename>namespacecppmcp_1_1net.html</filename>
    <class kind="class">cppmcp::net::BlockedAddress</class>
    <class kind="struct">cppmcp::net::HttpResponse</class>
    <class kind="struct">cppmcp::net::NetworkPolicy</class>
    <member kind="function">
      <type>HttpResponse</type>
      <name>fetch_http</name>
      <anchorfile>namespacecppmcp_1_1net.html</anchorfile>
      <anchor>a420eb5030d4d75b5e6e44c65d2dcd48b</anchor>
      <arglist>(const std::string &amp;url, const NetworkPolicy &amp;policy, std::string method=&quot;GET&quot;, std::map&lt; std::string, std::string &gt; headers={}, std::string body={})</arglist>
    </member>
  </compound>
  <compound kind="namespace">
    <name>cppmcp::transport</name>
    <filename>namespacecppmcp_1_1transport.html</filename>
    <class kind="class">cppmcp::transport::AsioExecutor</class>
    <class kind="struct">cppmcp::transport::HttpHandlerOptions</class>
    <class kind="struct">cppmcp::transport::HttpOptions</class>
    <class kind="struct">cppmcp::transport::HttpRequest</class>
    <class kind="class">cppmcp::transport::HttpServerHandle</class>
    <class kind="struct">cppmcp::transport::HttpTlsOptions</class>
    <class kind="class">cppmcp::transport::IHttpExchange</class>
    <class kind="struct">cppmcp::transport::LegacyStreamToken</class>
    <class kind="class">cppmcp::transport::McpHttpHandler</class>
    <class kind="struct">cppmcp::transport::OAuthResourceOptions</class>
    <class kind="struct">cppmcp::transport::PeerInfo</class>
    <class kind="struct">cppmcp::transport::SseEvent</class>
    <class kind="class">cppmcp::transport::SseParser</class>
    <class kind="class">cppmcp::transport::SseStream</class>
    <class kind="class">cppmcp::transport::StdioClientTransport</class>
    <class kind="struct">cppmcp::transport::StdioProcessSpec</class>
    <class kind="class">cppmcp::transport::StdioServerTransport</class>
    <class kind="struct">cppmcp::transport::SubscriptionFilter</class>
    <class kind="class">cppmcp::transport::SubscriptionLimitError</class>
    <class kind="class">cppmcp::transport::SubscriptionRegistry</class>
    <member kind="typedef">
      <type>std::vector&lt; std::pair&lt; std::string, std::string &gt; &gt;</type>
      <name>Headers</name>
      <anchorfile>namespacecppmcp_1_1transport.html</anchorfile>
      <anchor>a853fe35a74b189886a5dc99091d207a4</anchor>
      <arglist></arglist>
    </member>
    <member kind="enumeration">
      <type></type>
      <name>HttpResponseMode</name>
      <anchorfile>namespacecppmcp_1_1transport.html</anchorfile>
      <anchor>a6de7b17645f5d6e7c80f06c7ccb7112b</anchor>
      <arglist></arglist>
      <enumvalue file="namespacecppmcp_1_1transport.html" anchor="a6de7b17645f5d6e7c80f06c7ccb7112ba2bd9c0ed00116be1258e0cc66617d7c8">automatic</enumvalue>
      <enumvalue file="namespacecppmcp_1_1transport.html" anchor="a6de7b17645f5d6e7c80f06c7ccb7112ba16f959d6a3c19f3cacfdea6ce6187a15">json_only</enumvalue>
      <enumvalue file="namespacecppmcp_1_1transport.html" anchor="a6de7b17645f5d6e7c80f06c7ccb7112ba952411a75c086e012e3ca75f55b44422">sse_only</enumvalue>
    </member>
    <member kind="enumeration">
      <type></type>
      <name>HttpMode</name>
      <anchorfile>namespacecppmcp_1_1transport.html</anchorfile>
      <anchor>a28f84363433ead0d73520a83901cd701</anchor>
      <arglist></arglist>
      <enumvalue file="namespacecppmcp_1_1transport.html" anchor="a28f84363433ead0d73520a83901cd701aae74ea4e2e865ed3fd60c18a06e69c65">modern</enumvalue>
      <enumvalue file="namespacecppmcp_1_1transport.html" anchor="a28f84363433ead0d73520a83901cd701a228c70bfc5589c58c044e03fff0e17eb">legacy</enumvalue>
      <enumvalue file="namespacecppmcp_1_1transport.html" anchor="a28f84363433ead0d73520a83901cd701a58ea30808cddb9aabed5fa82e95aac8b">dual</enumvalue>
    </member>
    <member kind="enumeration">
      <type></type>
      <name>TlsVersion</name>
      <anchorfile>namespacecppmcp_1_1transport.html</anchorfile>
      <anchor>a30edf4632e2e5883e58251a11d48e160</anchor>
      <arglist></arglist>
      <enumvalue file="namespacecppmcp_1_1transport.html" anchor="a30edf4632e2e5883e58251a11d48e160a19640bc085d73d380771b141df331ae6">tls_1_2</enumvalue>
      <enumvalue file="namespacecppmcp_1_1transport.html" anchor="a30edf4632e2e5883e58251a11d48e160a87cd21d060bf206574ffc329085fa024">tls_1_3</enumvalue>
    </member>
    <member kind="enumeration">
      <type></type>
      <name>SubscriptionReadStatus</name>
      <anchorfile>namespacecppmcp_1_1transport.html</anchorfile>
      <anchor>a226331c5ed2ad0877f2eadb98ff1d23f</anchor>
      <arglist></arglist>
      <enumvalue file="namespacecppmcp_1_1transport.html" anchor="a226331c5ed2ad0877f2eadb98ff1d23fa4119639092e62c55ea8be348e4d9260d">event</enumvalue>
      <enumvalue file="namespacecppmcp_1_1transport.html" anchor="a226331c5ed2ad0877f2eadb98ff1d23fa90272dda245ae1fb3cf197e91a8689dc">timeout</enumvalue>
      <enumvalue file="namespacecppmcp_1_1transport.html" anchor="a226331c5ed2ad0877f2eadb98ff1d23fa3a561116f0c9675a3c83d21fa365050d">disconnected</enumvalue>
      <enumvalue file="namespacecppmcp_1_1transport.html" anchor="a226331c5ed2ad0877f2eadb98ff1d23fa5924f03a95ee6f7277e5bdd1e81b8fdc">shutdown</enumvalue>
      <enumvalue file="namespacecppmcp_1_1transport.html" anchor="a226331c5ed2ad0877f2eadb98ff1d23fa0bd9f6dd716003f3818d15d2e211ee73">overflow</enumvalue>
    </member>
    <member kind="function">
      <type>std::string</type>
      <name>encode_mirrored_header_value</name>
      <anchorfile>namespacecppmcp_1_1transport.html</anchorfile>
      <anchor>ad0168f6f50a1e4ca9a132aba2ff9494e</anchor>
      <arglist>(std::string_view value)</arglist>
    </member>
    <member kind="function">
      <type>bool</type>
      <name>decode_mirrored_header_value</name>
      <anchorfile>namespacecppmcp_1_1transport.html</anchorfile>
      <anchor>aa9b853ae1b3711e0529bba59d90670de</anchor>
      <arglist>(std::string_view value, std::string &amp;decoded)</arglist>
    </member>
  </compound>
</tagfile>
