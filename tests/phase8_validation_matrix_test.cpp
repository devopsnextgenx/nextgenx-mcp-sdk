#include "cppmcp/sampling.hpp"
#include "cppmcp/server/tasks.hpp"

#include <chrono>
#include <iostream>
#include <stdexcept>
#include <string>
#include <string_view>

namespace {

using Json = nlohmann::json;

void require(bool value, const char* message) {
    if (!value) throw std::runtime_error(message);
}

Json valid_sampling() {
    return {{"role", "assistant"},
            {"content", {{"type", "text"}, {"text", "ok"}}},
            {"model", "test"}, {"stopReason", "endTurn"}};
}

Json invalid_sampling_case(std::string_view name) {
    auto value = valid_sampling();
    if (name == "missing_role") value.erase("role");
    else if (name == "wrong_role") value["role"] = "user";
    else if (name == "missing_model") value.erase("model");
    else if (name == "nonstring_model") value["model"] = 1;
    else if (name == "empty_model") value["model"] = "";
    else if (name == "oversized_model") value["model"] = std::string(257, 'm');
    else if (name == "missing_stop_reason") value.erase("stopReason");
    else if (name == "nonstring_stop_reason") value["stopReason"] = 7;
    else if (name == "invalid_stop_reason") value["stopReason"] = "unknown";
    else if (name == "missing_content") value.erase("content");
    else if (name == "null_content") value["content"] = nullptr;
    else if (name == "unknown_content_type") value["content"] = {{"type", "video"}};
    else if (name == "missing_text") value["content"] = {{"type", "text"}};
    else if (name == "bad_text_type") value["content"] = {
        {"type", "text"}, {"text", 1}};
    else if (name == "missing_image_data") value["content"] = {
        {"type", "image"}, {"mimeType", "image/png"}};
    else if (name == "bad_audio_mime") value["content"] = {
        {"type", "audio"}, {"data", "YQ=="}, {"mimeType", 1}};
    else if (name == "malformed_tool_use") value["content"] = {
        {"type", "tool_use"}, {"id", "id"}, {"name", "tool"},
        {"input", Json::array()}};
    else if (name == "empty_content_array") value["content"] = Json::array();
    else if (name == "invalid_content_array_item") value["content"] = Json::array({
        {{"type", "text"}, {"text", "ok"}}, {{"type", "video"}}});
    else if (name == "oversized_result") {
        value["content"]["text"] = std::string(100, 'x');
    }
    return value;
}

void test_sampling_case(std::string_view name) {
    const auto value = invalid_sampling_case(name);
    bool rejected = false;
    try {
        (void)cppmcp::validate_sampling_result(
            value, name == "oversized_result" ? 64 : 1024 * 1024);
    } catch (const std::exception&) {
        rejected = true;
    }
    require(rejected, "invalid sampling response was accepted");
}

Json invalid_roots_case(std::string_view name) {
    Json value{{"roots", Json::array({{{"uri", "file:///tmp/project"}}})}};
    if (name == "missing_roots") value.erase("roots");
    else if (name == "roots_not_array") value["roots"] = "root";
    else if (name == "too_many_roots") {
        value["roots"] = Json::array({{{"uri", "file:///a"}},
                                      {{"uri", "file:///b"}}});
    } else if (name == "scalar_entry") value["roots"] = Json::array({1});
    else if (name == "missing_uri") value["roots"][0] = Json::object();
    else if (name == "nonstring_uri") value["roots"][0]["uri"] = 4;
    else if (name == "http_uri") value["roots"][0]["uri"] = "https://host/path";
    else if (name == "empty_authority") value["roots"][0]["uri"] = "file://";
    else if (name == "query_uri") value["roots"][0]["uri"] = "file://host/path?q";
    else if (name == "fragment_uri") value["roots"][0]["uri"] = "file://host/path#f";
    else if (name == "space_uri") value["roots"][0]["uri"] = "file://host/a b";
    else if (name == "control_uri") value["roots"][0]["uri"] = "file://host/a\nb";
    else if (name == "bad_percent_uri") value["roots"][0]["uri"] = "file://host/%2";
    else if (name == "dotdot_uri") value["roots"][0]["uri"] = "file://host/a/../b";
    else if (name == "encoded_dotdot_uri") {
        value["roots"][0]["uri"] = "file://host/a/%2e%2e/b";
    } else if (name == "oversized_uri") {
        value["roots"][0]["uri"] = "file://host/" + std::string(128, 'x');
    } else if (name == "nonstring_name") {
        value["roots"][0]["name"] = false;
    } else if (name == "oversized_name") {
        value["roots"][0]["name"] = std::string(257, 'n');
    } else if (name == "missing_path") value["roots"][0]["uri"] = "file://host";
    else if (name == "empty_uri") value["roots"][0]["uri"] = "";
    return value;
}

void test_roots_case(std::string_view name) {
    const auto value = invalid_roots_case(name);
    bool rejected = false;
    try {
        (void)cppmcp::validate_roots_result(value, 1, 64);
    } catch (const std::exception&) {
        rejected = true;
    }
    require(rejected, "invalid roots response was accepted");
}

cppmcp::TaskRecord task(std::string id, std::string principal = "alice",
                        cppmcp::TaskStatus status = cppmcp::TaskStatus::working) {
    cppmcp::TaskRecord value;
    value.task_id = std::move(id);
    value.principal = std::move(principal);
    value.status = status;
    value.expires_at = std::chrono::steady_clock::now() + std::chrono::hours(1);
    return value;
}

void test_task_case(std::string_view name) {
    cppmcp::InMemoryTaskStore store;
    if (name == "create_working") {
        require(store.create(task("a"), 4, 2), "working task was not created");
    } else if (name == "duplicate_id") {
        require(store.create(task("a"), 4, 2), "initial task was not created");
        require(!store.create(task("a"), 4, 2), "duplicate task id was accepted");
    } else if (name == "working_update") {
        require(store.create(task("a"), 4, 2), "task was not created");
        require(store.update("a", "alice", cppmcp::TaskStatus::working, "progress"),
                "working update failed");
    } else if (name == "working_to_input") {
        require(store.create(task("a"), 4, 2), "task was not created");
        require(store.update("a", "alice", cppmcp::TaskStatus::input_required,
                             {}, Json{{"x", Json::object()}}),
                "input-required transition failed");
    } else if (name == "input_to_working") {
        require(store.create(task("a"), 4, 2), "task was not created");
        require(store.update("a", "alice", cppmcp::TaskStatus::input_required,
                             {}, Json{{"x", Json::object()}}),
                "input-required transition failed");
        require(store.update("a", "alice", cppmcp::TaskStatus::working),
                "input response did not resume task");
        require(store.get("a", "alice")->input_requests.empty(),
                "input requests were not cleared");
    } else if (name == "working_to_completed") {
        require(store.create(task("a"), 4, 2), "task was not created");
        require(store.update("a", "alice", cppmcp::TaskStatus::completed,
                             {}, {}, Json{{"ok", true}}),
                "completion failed");
        require(store.get("a", "alice")->result == Json{{"ok", true}},
                "completed result was not retained");
    } else if (name == "working_to_failed") {
        require(store.create(task("a"), 4, 2), "task was not created");
        require(store.update("a", "alice", cppmcp::TaskStatus::failed,
                             {}, {}, {}, Json{{"code", -1}}),
                "failure transition failed");
        require(store.get("a", "alice")->error == Json{{"code", -1}},
                "failure details were not retained");
    } else if (name == "cancel_working") {
        require(store.create(task("a"), 4, 2), "task was not created");
        require(store.cancel("a", "alice"), "working task cancellation failed");
        require(store.get("a", "alice")->status == cppmcp::TaskStatus::cancelled,
                "working task was not cancelled");
    } else if (name == "cancel_input_required") {
        require(store.create(task("a"), 4, 2), "task was not created");
        require(store.update("a", "alice", cppmcp::TaskStatus::input_required),
                "input-required transition failed");
        require(store.cancel("a", "alice"), "input task cancellation failed");
        require(store.get("a", "alice")->status == cppmcp::TaskStatus::cancelled,
                "input task was not cancelled");
    } else if (name == "cancel_completed") {
        require(store.create(task("a"), 4, 2), "task was not created");
        require(store.update("a", "alice", cppmcp::TaskStatus::completed),
                "completion failed");
        require(store.cancel("a", "alice"), "terminal cancel was not idempotent");
        require(store.get("a", "alice")->status == cppmcp::TaskStatus::completed,
                "terminal cancel changed status");
    } else if (name == "cancel_failed") {
        require(store.create(task("a"), 4, 2), "task was not created");
        require(store.update("a", "alice", cppmcp::TaskStatus::failed),
                "failure transition failed");
        require(store.cancel("a", "alice"), "failed-task cancel was not idempotent");
    } else if (name == "cancel_unknown") {
        require(!store.cancel("unknown", "alice"), "unknown task was cancelled");
    } else if (name == "get_wrong_owner") {
        require(store.create(task("a"), 4, 2), "task was not created");
        require(!store.get("a", "bob"), "foreign owner read task");
    } else if (name == "update_wrong_owner") {
        require(store.create(task("a"), 4, 2), "task was not created");
        require(!store.update("a", "bob", cppmcp::TaskStatus::completed),
                "foreign owner updated task");
    } else if (name == "update_unknown") {
        require(!store.update("missing", "alice", cppmcp::TaskStatus::completed),
                "unknown task updated");
    } else if (name == "principal_quota") {
        require(store.create(task("a"), 4, 1), "first task was rejected");
        require(!store.create(task("b"), 4, 1), "principal quota was not enforced");
        require(store.create(task("c", "bob"), 4, 1),
                "another principal could not create task");
    } else if (name == "global_quota") {
        require(store.create(task("a"), 1, 4), "first task was rejected");
        require(!store.create(task("b", "bob"), 1, 4), "global quota was not enforced");
    } else if (name == "terminal_releases_active_quota") {
        require(store.create(task("a"), 3, 1), "first task was rejected");
        require(store.update("a", "alice", cppmcp::TaskStatus::completed),
                "completion failed");
        require(store.create(task("b"), 3, 1), "terminal task consumed active quota");
    } else if (name == "expired_task_hidden") {
        auto expired = task("a");
        expired.expires_at = std::chrono::steady_clock::now() -
                             std::chrono::milliseconds(1);
        require(store.create(std::move(expired), 4, 2), "task was not created");
        require(!store.get("a", "alice"), "expired task was visible");
    }
}

}  // namespace

int main(int argc, char** argv) {
    try {
        if (argc != 2) throw std::invalid_argument("test case name required");
        const std::string_view name(argv[1]);
        if (name.starts_with("sampling_")) test_sampling_case(name.substr(9));
        else if (name.starts_with("roots_")) test_roots_case(name.substr(6));
        else if (name.starts_with("task_")) test_task_case(name.substr(5));
        else throw std::invalid_argument("unknown validation test");
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
