// SPDX-License-Identifier: MIT
#pragma once

#include <cstdint>
#include <optional>
#include <string>
#include <string_view>
#include <variant>

#include <nlohmann/json.hpp>

namespace cppmcp::core {

using Json = nlohmann::json;
using RequestId = std::variant<std::string, std::int64_t>;

/// A JSON-RPC error payload.
struct RpcError {
    /// Standard or SDK-specific JSON-RPC error code.
    std::int32_t code;
    /// Human-readable diagnostic that must not contain secrets.
    std::string message;
    /// Optional protocol-defined error detail.
    std::optional<Json> data;
};

/// JSON-RPC and cppmcp protocol error codes.
enum class ErrorCode : std::int32_t {
    parse_error = -32700,
    invalid_request = -32600,
    method_not_found = -32601,
    invalid_params = -32602,
    internal_error = -32603,
    header_mismatch = -32020,
    missing_required_client_capability = -32021,
    unsupported_protocol_version = -32022,
};

struct Request {
    /// Request identifier echoed in its response.
    RequestId id;
    /// Requested JSON-RPC method.
    std::string method;
    /// Method parameters; defaults to an empty object.
    Json params = Json::object();
};

struct Notification {
    /// Notification method; notifications have no request identifier.
    std::string method;
    /// Notification parameters; defaults to an empty object.
    Json params = Json::object();
};

struct ResultResponse {
    /// Identifier of the request being answered.
    RequestId id;
    /// JSON-RPC result value.
    Json result = Json::object();
};

struct ErrorResponse {
    /// Request identifier, or null when the request could not be identified.
    std::optional<RequestId> id;
    /// Structured error information.
    RpcError error;
};

/// One parsed JSON-RPC message variant.
using Message = std::variant<Request, Notification, ResultResponse, ErrorResponse>;
/// The result of parsing: either a message or a structured parse error.
using ParseOutcome = std::variant<Message, RpcError>;

/**
 * @brief Parse one JSON-RPC message.
 * @param input UTF-8 encoded JSON text; the input is not retained.
 * @param allow_batch Whether a JSON-RPC batch may be accepted.
 * @return A parsed message or an RpcError describing invalid input.
 * @note Thread safety: independent calls are safe; this function has no shared
 * mutable state. Ownership: the returned value owns its strings and JSON data.
 * Error behavior: malformed JSON, invalid envelopes, null IDs, and batches
 * (unless enabled) are represented by RpcError; this function does not throw.
 */
[[nodiscard]] ParseOutcome parse_message(std::string_view input,
                                         bool allow_batch = false) noexcept;
/**
 * @brief Convert a typed JSON-RPC message to JSON.
 * @param message Message to serialize.
 * @return A JSON object or array representing the message.
 * @note Thread safety: safe for independent calls. Ownership: the returned
 * JSON value owns its contents; the input is not modified.
 * Error behavior: allocation or JSON library exceptions may propagate.
 */
[[nodiscard]] Json to_json(const Message& message);
/**
 * @brief Serialize one typed JSON-RPC message.
 * @param message Message to serialize.
 * @return UTF-8 JSON text owned by the caller.
 * @note Thread safety: safe for independent calls. Ownership: returns a new
 * string and does not retain references to the message.
 * Error behavior: allocation or JSON library exceptions may propagate.
 */
[[nodiscard]] std::string serialize_message(const Message& message);
/**
 * @brief Create a JSON-RPC error response object.
 * @param error Error payload to include.
 * @param id Request identifier, or null when no valid identifier is known.
 * @return JSON suitable for a JSON-RPC error response.
 * @note Thread safety: safe for independent calls. Ownership: returned JSON
 * is independent of the supplied error and identifier.
 * Error behavior: allocation or JSON library exceptions may propagate.
 */
[[nodiscard]] Json error_response(const RpcError& error,
                                  std::optional<RequestId> id = std::nullopt);
/**
 * @brief Construct an RpcError from a protocol error code and message.
 * @param code JSON-RPC or cppmcp protocol error code.
 * @param message Human-readable explanation.
 * @param data Optional structured error detail.
 * @return A value-owned RpcError.
 * @note Thread safety: safe for independent calls. Ownership: strings and
 * JSON data are copied or moved into the result.
 * Error behavior: this helper does not validate whether the code is
 * appropriate for a particular request.
 */
[[nodiscard]] RpcError protocol_error(ErrorCode code, std::string message,
                                      std::optional<Json> data = std::nullopt);

}  // namespace cppmcp::core
