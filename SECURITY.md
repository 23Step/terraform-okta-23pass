# Security Policy

## Reporting a Vulnerability

If you discover a security issue in `terraform-okta-23pass`, please report it privately rather than opening a public GitHub issue:

- **Email**: security@23step.com
- **Security Advisory**: Use GitHub's private vulnerability reporting on `23Step/terraform-okta-23pass`

Please include reproduction steps, affected module path/version, and potential impact. We aim to acknowledge reports within 2 business days.

## Security Design Principles

- **Signed SAML & PKCE OIDC**: `modules/okta-sso` enforces `pkce_required = true` on OIDC web apps and `response_signed = true`, `assertion_signed = true`, `RSA_SHA256`, and `SHA256` on SAML 2.0 apps (Australian ISM / Essential Eight compliant).
- **Sensitive secret outputs**: OIDC `client_secret` inputs and outputs are marked `sensitive = true`.
- **Safe IdP routing guardrails**: `modules/okta-oidc-idp` defaults `create_routing_rule = false`, defaults `provisioning_action = "DISABLED"` (preventing unintended JIT account creation), enables `pkce_required = true`, and refuses creating an IdP Discovery routing rule without explicit `routing_user_identifier_patterns` to prevent accidental break-glass admin lockout.
- **Least-privilege RBAC groups**: Creates all 9 scoped 23Pass, 23Verify, and 23Vault RBAC Okta groups and scopes optional 23Verify/23Vault bookmark tile assignments to their respective product groups.

## Testing & CI Security

- **Zero-secret fork-safe CI (`.github/workflows/ci.yml`)**: Runs exclusively on `push` (`main` / `v*` tags) and `pull_request` (never `pull_request_target`) with `permissions: { contents: read }`, `persist-credentials: false`, and zero Okta credentials. Executes `terraform fmt`, `terraform validate`, `tflint`, `terraform test`, and `tofu test` across OIDC SSO, SAML 2.0 SSO, all 9 RBAC groups, bookmark tiles, upstream OIDC IdP, and anti-lockout `expect_failures` guardrails.
- **Maintainer-only live Okta sandbox E2E (`.github/workflows/e2e-live.yml`)**: Triggered strictly via `workflow_dispatch` with `choice` inputs, guarded to `23Step` `refs/heads/main`, isolated inside the protected `e2e-sandbox` GitHub Environment, and guaranteed to tear down ephemeral `e2e-<run_id>` Okta resources via `if: always()`.
- **Supply-chain hardening**: Every GitHub Action in `.github/workflows/` is pinned to an immutable full commit SHA, and no untrusted `${{ ... }}` expressions are interpolated inside shell `run:` blocks.
