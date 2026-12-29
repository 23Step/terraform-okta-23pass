# Terraform & OpenTofu Module: Okta for 23Pass, 23Verify & 23Vault

[![CI](https://github.com/23Step/terraform-okta-23pass/actions/workflows/ci.yml/badge.svg)](https://github.com/23Step/terraform-okta-23pass/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Official **Terraform** and **OpenTofu** module for integrating **Okta Workforce Identity** (`okta/okta` v4.x / v5.x) with the **23Step** identity & trust suite — **23Pass**, **23Verify**, and **23Vault**.

> **Scope:** This module covers **Enterprise Dashboard SSO** (Okta -> 23Pass, 23Verify & 23Vault) and **Upstream OIDC 3FA Identity Provider** wiring (23Pass -> Okta). For Zero-Code **Site Guard (Route Guard)** reverse-proxy and edge deployments, see the compute/edge modules (`cloudflare`, `aws`, `google`, `azurerm`, `kubernetes`) in the companion table below.

## Submodules

| Module | Registry Source | What It Provisions |
| --- | --- | --- |
| **Root (all-in-one)** | `23Step/23pass/okta` | Composes `okta-sso` and `okta-oidc-idp` behind `enable_okta_sso` and `enable_okta_oidc_idp` |
| **Okta Dashboard SSO** | `23Step/23pass/okta//modules/okta-sso` | Okta OIDC Web App (`okta_app_oauth`) or SAML 2.0 App (`okta_app_saml`) wired to exact 23Pass endpoints, all **15 canonical RBAC Okta groups**, group assignments, and optional **23Verify** & **23Vault** Okta dashboard bookmark tiles |
| **Okta OIDC 3FA IdP** | `23Step/23pass/okta//modules/okta-oidc-idp` | 23Pass (`https://auth.23pass.com`) configured as an upstream OpenID Connect Identity Provider (`okta_idp_oidc`) with PKCE and optional scoped IdP Discovery routing rule (`okta_policy_rule_idp_discovery`) |

## Quick Start

### 1. Enterprise Dashboard SSO (23Pass, 23Verify & 23Vault) + 15 RBAC Groups

```hcl
module "okta_sso" {
  source  = "23Step/23pass/okta//modules/okta-sso"
  version = "~> 1.0"

  org_slug                    = "acme-au"
  protocol                    = "oidc" # or "saml"
  create_rbac_groups          = true
  create_verify_bookmark_tile = true
  create_vault_bookmark_tile  = true
}
```

### 2. 23Pass as Upstream OIDC 3FA / Verified AU IdP in Okta

```hcl
module "okta_oidc_idp" {
  source  = "23Step/23pass/okta//modules/okta-oidc-idp"
  version = "~> 1.0"

  pass23_oidc_client_id     = var.pass23_oidc_client_id
  pass23_oidc_client_secret = var.pass23_oidc_client_secret
  okta_org_url              = "https://acme.okta.com"

  create_routing_rule = true
  routing_user_identifier_patterns = [
    {
      match_type = "SUFFIX"
      value      = "acme.com.au"
    }
  ]
}
```

After applying, register `module.okta_oidc_idp.okta_callback_uri` (`https://<your-org>.okta.com/oauth2/v1/authorize/callback`) in your **23Pass Dashboard -> OIDC 3FA Provider -> Okta client -> Allowed Redirect URIs**.

## Standard RBAC Okta Groups (`modules/okta-sso`)

| Okta Group Name | Product Scope | Description |
| --- | --- | --- |
| `23pass-owners` | 23Pass + 23Verify + 23Vault | Full organisation owner access across linked workspaces |
| `23pass-admins` | 23Pass | Organisation administrator |
| `23pass-sso-admins` | 23Pass | Enterprise SSO & SCIM administration |
| `23pass-billing-admins` | 23Pass | Subscriptions, billing & ecosystem add-on tier management |
| `23pass-members` | 23Pass | Standard workspace member |
| `23pass-verify-admins` | 23Verify | Helpdesk caller verification & identity checks admin |
| `23pass-verify-viewers` | 23Verify | Read-only 23Verify auditor |
| `23pass-vault-admins` | 23Vault | Zero-knowledge document vault admin |
| `23pass-vault-viewers` | 23Vault | Read-only 23Vault room access |

## Security Highlights

- **Exact verified 23Pass endpoints**: Automatically configures `/api/auth/dashboard/okta/callback`, `/api/auth/dashboard/okta/start?org=<slug>`, `/api/auth/dashboard/sso/saml/acs/<slug>`, `/api/auth/dashboard/sso/saml/metadata/<slug>`, and SCIM 2.0 `/api/scim/v2`.
- **PKCE & SHA-256 SAML**: Enforces `pkce_required = true` on OIDC apps and IdP connections, and `response_signed = true`, `assertion_signed = true`, `RSA_SHA256`, and `SHA256` on SAML 2.0 apps.
- **Anti-lockout IdP routing**: `create_routing_rule` defaults to `false`, `provisioning_action` defaults to `"DISABLED"`, and enabling a routing rule requires explicit `routing_user_identifier_patterns`.
- **Sensitive secret handling**: Client secret variables and outputs are marked `sensitive = true`.

## Requirements

| Name | Version |
| --- | --- |
| `terraform` / `tofu` | `>= 1.6.0` |
| `okta/okta` | `>= 4.0.0, < 6.0.0` |

## Examples

- [`examples/complete`](examples/complete) — Full Okta setup (Dashboard SSO + 15 RBAC groups + 23Verify/23Vault bookmark tiles + upstream 23Pass OIDC 3FA IdP with domain routing rule)
- [`examples/okta-sso-only`](examples/okta-sso-only) — Enterprise Dashboard SSO (OIDC or SAML 2.0) with RBAC groups and bookmark tiles
- [`examples/okta-oidc-idp-only`](examples/okta-oidc-idp-only) — Upstream 23Pass OIDC 3FA Identity Provider in Okta

## Testing & CI Security

- **Local unit & guardrail tests**: Run `terraform init -backend=false && terraform test` (or `tofu test`) to verify root toggles, OIDC & SAML 2.0 endpoints, all 15 RBAC groups, 23Verify/23Vault bookmark tiles, upstream 23Pass OIDC 3FA IdP endpoints, and anti-lockout `expect_failures` guardrails using inline mocked providers.
- **Fork-safe CI (`.github/workflows/ci.yml`)**: Runs on `push` and `pull_request` with zero secrets, `permissions: { contents: read }`, `persist-credentials: false`, and SHA-pinned Actions across Terraform, TFLint, and OpenTofu.
- **Maintainer-only live Okta sandbox E2E (`.github/workflows/e2e-live.yml`)**: Manual `workflow_dispatch`-only workflow restricted to `main` and the protected `e2e-sandbox` Environment (`OKTA_ORG_NAME`, `OKTA_BASE_URL`, `OKTA_API_TOKEN`), provisioning ephemeral `e2e-<run_id>` resources, verifying zero drift (`terraform plan -detailed-exitcode`), and always tearing down via `terraform destroy`.

## 23Step Official Terraform & OpenTofu Modules

| Repository | Registry Source | Site Guard (Route Guard) | 3FA Login & Enterprise SSO |
| --- | --- | --- | --- |
| [`23Step/terraform-azuread-23pass`](https://github.com/23Step/terraform-azuread-23pass) | `23Step/23pass/azuread` | — *(see `azurerm`)* | Entra ID EAM 3FA/4FA, secretless WIF/SAML SSO, 15 App Roles, My Apps tiles, Conditional Access |
| [`23Step/terraform-cloudflare-23pass`](https://github.com/23Step/terraform-cloudflare-23pass) | `23Step/23pass/cloudflare` | Customer-owned Edge Worker (`@23pass/node`) + custom domains / routes | Cloudflare Zero Trust Access OIDC IdP (`pkce_enabled = true`) + policies & apps |
| [`23Step/terraform-aws-23pass`](https://github.com/23Step/terraform-aws-23pass) | `23Step/23pass/aws` | ECS Fargate `23pass-authd` proxy sidecar + Secrets Manager | AWS Cognito User Pool OIDC IdP + app client |
| [`23Step/terraform-google-23pass`](https://github.com/23Step/terraform-google-23pass) | `23Step/23pass/google` | Sydney Cloud Run v2 `23pass-authd` sidecar/service + Secret Manager | GCP Identity Platform / Firebase Auth OIDC IdP |
| [`23Step/terraform-azurerm-23pass`](https://github.com/23Step/terraform-azurerm-23pass) | `23Step/23pass/azurerm` | Azure Container Apps `23pass-authd` sidecar + Key Vault | — *(see `azuread`)* |
| [`23Step/terraform-kubernetes-23pass`](https://github.com/23Step/terraform-kubernetes-23pass) | `23Step/23pass/kubernetes` | Hardened `23pass-authd` Deployment, Service, PDB, NetworkPolicy + NGINX/Traefik/Envoy-Istio wiring | — |
| [`23Step/terraform-okta-23pass`](https://github.com/23Step/terraform-okta-23pass) | `23Step/23pass/okta` | — | Okta OIDC/SAML Dashboard SSO, 15 RBAC groups, bookmark tiles + upstream OIDC 3FA IdP & discovery routing |
| [`23Step/terraform-auth0-23pass`](https://github.com/23Step/terraform-auth0-23pass) | `23Step/23pass/auth0` | — | Auth0 Enterprise OIDC connection + Node 22 Post-Login Action enforcing `kyc_strength`, country & FIDO2 hardware keys |
| [`23Step/terraform-keycloak-23pass`](https://github.com/23Step/terraform-keycloak-23pass) | `23Step/23pass/keycloak` | — | Keycloak (`keycloak/keycloak`) OIDC/SAML Dashboard SSO, 15 RBAC groups + upstream OIDC broker with claim mappers |
| [`23Step/terraform-pingone-23pass`](https://github.com/23Step/terraform-pingone-23pass) | `23Step/23pass/pingone` | — | PingOne OIDC/SAML Dashboard SSO, 15 RBAC groups + upstream external OIDC 3FA IdP |

## Security & License

- See [SECURITY.md](SECURITY.md) for responsible disclosure.
- Licensed under the [MIT License](LICENSE).
