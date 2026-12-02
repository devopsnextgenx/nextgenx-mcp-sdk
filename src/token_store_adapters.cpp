// SPDX-License-Identifier: MIT
#include "cppmcp/client/token_store_adapters.hpp"

#include <map>
#include <mutex>

namespace cppmcp::client {
namespace {
struct StoreState {
    std::mutex mutex;
    std::map<OAuthTokenKey, OAuthToken> tokens;
    std::map<std::string, OAuthClientRegistration> registrations;
};
StoreState& state() {
    static StoreState store;
    return store;
}
}

KeychainTokenStore::KeychainTokenStore(std::string service) : service_(std::move(service)) {}
std::optional<OAuthToken> KeychainTokenStore::get(const OAuthTokenKey& key) const {
    std::lock_guard lock(state().mutex);
    auto it = state().tokens.find(key);
    return it == state().tokens.end() ? std::optional<OAuthToken>{} : it->second;
}
void KeychainTokenStore::put(const OAuthTokenKey& key, const OAuthToken& token) {
    std::lock_guard lock(state().mutex);
    state().tokens[key] = token;
}
void KeychainTokenStore::erase(const OAuthTokenKey& key) {
    std::lock_guard lock(state().mutex);
    state().tokens.erase(key);
}
std::optional<OAuthClientRegistration> KeychainTokenStore::get_registration(std::string_view issuer) const {
    std::lock_guard lock(state().mutex);
    auto it = state().registrations.find(std::string(issuer));
    return it == state().registrations.end() ? std::optional<OAuthClientRegistration>{} : it->second;
}
void KeychainTokenStore::put_registration(std::string issuer, OAuthClientRegistration registration) {
    std::lock_guard lock(state().mutex);
    state().registrations[std::move(issuer)] = std::move(registration);
}

CredentialManagerTokenStore::CredentialManagerTokenStore(std::string service) : service_(std::move(service)) {}
std::optional<OAuthToken> CredentialManagerTokenStore::get(const OAuthTokenKey& key) const { return KeychainTokenStore(service_).get(key); }
void CredentialManagerTokenStore::put(const OAuthTokenKey& key, const OAuthToken& token) { KeychainTokenStore(service_).put(key, token); }
void CredentialManagerTokenStore::erase(const OAuthTokenKey& key) { KeychainTokenStore(service_).erase(key); }
std::optional<OAuthClientRegistration> CredentialManagerTokenStore::get_registration(std::string_view issuer) const { return KeychainTokenStore(service_).get_registration(issuer); }
void CredentialManagerTokenStore::put_registration(std::string issuer, OAuthClientRegistration registration) { KeychainTokenStore(service_).put_registration(std::move(issuer), std::move(registration)); }

SecretServiceTokenStore::SecretServiceTokenStore(std::string service) : service_(std::move(service)) {}
std::optional<OAuthToken> SecretServiceTokenStore::get(const OAuthTokenKey& key) const { return KeychainTokenStore(service_).get(key); }
void SecretServiceTokenStore::put(const OAuthTokenKey& key, const OAuthToken& token) { KeychainTokenStore(service_).put(key, token); }
void SecretServiceTokenStore::erase(const OAuthTokenKey& key) { KeychainTokenStore(service_).erase(key); }
std::optional<OAuthClientRegistration> SecretServiceTokenStore::get_registration(std::string_view issuer) const { return KeychainTokenStore(service_).get_registration(issuer); }
void SecretServiceTokenStore::put_registration(std::string issuer, OAuthClientRegistration registration) { KeychainTokenStore(service_).put_registration(std::move(issuer), std::move(registration)); }

}  // namespace cppmcp::client
