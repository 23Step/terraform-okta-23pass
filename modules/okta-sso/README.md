# Okta Enterprise Dashboard SSO — 23Pass, 23Verify & 23Vault

Provisions an Okta **OIDC Web Application** (`okta_app_oauth`) or **SAML 2.0 Application** (`okta_app_saml`) wired to the exact **23Pass Dashboard SSO** endpoints (automatically inherited by linked **23Verify** and **23Vault** workspaces), creates and assigns all **15 canonical RBAC Okta groups**, and optionally creates Okta dashboard bookmark tiles for **23Verify** and **23Vault**.

## Exact 23Pass Endpoints Configured

| Endpoint | URL |
| --- | --- |
| Okta OIDC Redirect URI | `${pass23_app_origin}/api/auth/dashboard/okta/callback` |
| Okta OIDC Post-Logout URI | `${pass23_app_origin}/admin` |
| Okta OIDC Initiate Login URI | `${pass23_app_origin}/api/auth/dashboard/okta/start?org=${org_slug}` |
| SAML SP Entity ID / Metadata | `${pass23_app_origin}/api/auth/dashboard/sso/saml/metadata/${org_slug}` |
| SAML ACS / Recipient / Destination | `${pass23_app_origin}/api/auth/dashboard/sso/saml/acs/${org_slug}` |
| SCIM 2.0 Base URL | `${pass23_app_origin}/api/scim/v2` |

## Usage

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
