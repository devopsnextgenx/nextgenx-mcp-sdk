#pragma once

#include "cppmcp/server.hpp"

namespace cppmcp::examples {

#if defined(__GNUC__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wdeprecated-declarations"
#endif

inline void add_sampling_roots_tools(cppmcp::Server& server) {
    cppmcp::ToolDefinition summarize;
    summarize.name = "summarize_with_llm";
    summarize.title = "Summarize with an LLM";
    summarize.description = "Ask the connected client to summarize text.";
    summarize.input_schema = {
        {"type", "object"},
        {"properties", {{"text", {{"type", "string"}}}}},
        {"required", nlohmann::json::array({"text"})},
        {"additionalProperties", false}};
    server.add_tool(std::move(summarize),
        [](const nlohmann::json& args, const nlohmann::json&,
           cppmcp::ToolContext& context) -> cppmcp::ToolHandlerResult {
            const auto response = context.create_message(cppmcp::SamplingRequest{{
                {"messages", nlohmann::json::array({
                    {{"role", "user"},
                     {"content", {{"type", "text"}, {"text", args.at("text")}}}}})},
                {"maxTokens", 1000},
            }});
            const auto& content = response.value.at("content");
            if (content.is_object() && content.value("type", std::string{}) == "text") {
                return cppmcp::ToolResult::text(
                    "Summary: " + content.at("text").get<std::string>());
            }
            if (content.is_array()) {
                for (const auto& block : content) {
                    if (block.value("type", std::string{}) == "text") {
                        return cppmcp::ToolResult::text(
                            "Summary: " + block.at("text").get<std::string>());
                    }
                }
            }
            return cppmcp::ToolResult::error_text(
                "The sampling response did not contain text");
        });

    cppmcp::ToolDefinition list_roots;
    list_roots.name = "list_my_roots";
    list_roots.title = "List my roots";
    list_roots.description = "List roots provided by the connected client.";
    list_roots.input_schema = {
        {"type", "object"}, {"additionalProperties", false}};
    server.add_tool(std::move(list_roots),
        [](const nlohmann::json&, const nlohmann::json&,
           cppmcp::ToolContext& context) {
            const auto roots = context.list_roots();
            std::string output;
            for (const auto& root : roots) {
                if (!output.empty()) output.push_back('\n');
                output += root.uri;
            }
            return cppmcp::ToolResult::text(std::move(output));
        });
}

#if defined(__GNUC__)
#pragma GCC diagnostic pop
#endif

}  // namespace cppmcp::examples
