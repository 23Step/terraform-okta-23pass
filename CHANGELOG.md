# Changelog

All notable changes to `terraform-okta-23pass` will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2026-12-29

### Added

- Expanded `modules/okta-sso` from 9 to all **15 canonical 23Pass RBAC v2 Okta groups** (`23pass-developers`, `23pass-identity-operators`, `23pass-auditors`, `23pass-billing-viewers`, `23pass-aml-admins`, and `23pass-aml-viewers` alongside the existing 9 groups).

## [1.0.0] - 2026-12-26

### Added

- Root module composing `okta-sso` and `okta-oidc-idp` behind `enable_okta_sso` and `enable_okta_oidc_idp`.
- `modules/okta-sso`: Provisions Okta Enterprise SSO for 23Pass, 23Verify, and 23Vault via OIDC (`okta_app_oauth`) or SAML 2.0 (`okta_app_saml`) wired to exact 23Pass endpoints, optional creation & assignment of all 9 standard RBAC Okta groups, and optional Okta bookmark launcher tiles for 23Verify and 23Vault.
- `modules/okta-oidc-idp`: Provisions 23Pass (`https://auth.23pass.com`) as an upstream OpenID Connect 3FA / verified Australian Identity Provider (`okta_idp_oidc`) with PKCE and optional IdP Discovery routing rule (`okta_policy_rule_idp_discovery`) gated by explicit domain/identifier patterns.
- Standalone runnable examples under `examples/complete`, `examples/okta-sso-only`, and `examples/okta-oidc-idp-only`.
- GitHub Actions CI running `terraform fmt -check`, `terraform validate`, `tflint`, and OpenTofu validation.
