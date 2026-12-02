// SPDX-License-Identifier: MIT
#pragma once

#include "cppmcp/client/oauth_provider.hpp"

namespace cppmcp::client {

class KeychainTokenStore final : public ITokenStore {
public:
    explicit KeychainTokenStore(std::string service = "cppmcp");
    [[nodiscard]] std::optional<OAuthToken> get(const OAuthTokenKey& key) const override;
    void put(const OAuthTokenKey& key, const OAuthToken& token) override;
    void erase(const OAuthTokenKey& key) override;
    [[nodiscard]] std::optional<OAuthClientRegistration> get_registration(
        std::string_view issuer) const override;
    void put_registration(std::string issuer,
                          OAuthClientRegistration registration) override;
private:
    std::string service_;
};

class CredentialManagerTokenStore final : public ITokenStore {
public:
    explicit CredentialManagerTokenStore(std::string service = "cppmcp");
    [[nodiscard]] std::optional<OAuthToken> get(const OAuthTokenKey& key) const override;
    void put(const OAuthTokenKey& key, const OAuthToken& token) override;
    void erase(const OAuthTokenKey& key) override;
    [[nodiscard]] std::optional<OAuthClientRegistration> get_registration(
        std::string_view issuer) const override;
    void put_registration(std::string issuer,
                          OAuthClientRegistration registration) override;
private:
    std::string service_;
};

class SecretServiceTokenStore final : public ITokenStore {
public:
    explicit SecretServiceTokenStore(std::string service = "cppmcp");
    [[nodiscard]] std::optional<OAuthToken> get(const OAuthTokenKey& key) const override;
    void put(const OAuthTokenKey& key, const OAuthToken& token) override;
    void erase(const OAuthTokenKey& key) override;
    [[nodiscard]] std::optional<OAuthClientRegistration> get_registration(
        std::string_view issuer) const override;
    void put_registration(std::string issuer,
                          OAuthClientRegistration registration) override;
private:
    std::string service_;
};

}  // namespace cppmcp::client
