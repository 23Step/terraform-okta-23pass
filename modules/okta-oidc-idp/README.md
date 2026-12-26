# 23Pass as Upstream OIDC 3FA / Verified AU Identity Provider in Okta

Configures **[23Pass™ Login / OIDC 3FA](https://23pass.com.au)** (`https://auth.23pass.com`) as an upstream OpenID Connect Identity Provider (`okta_idp_oidc`) inside Okta, with optional scoped IdP Discovery routing (`okta_policy_rule_idp_discovery`).

## Security Guardrails

- **PKCE enabled by default** (`pkce_required = true`).
- **JIT user creation disabled by default** (`provisioning_action = "DISABLED"`) so only matched Okta accounts can sign in unless you explicitly enable auto-provisioning.
- **Anti-lockout routing rule precondition**: `create_routing_rule` defaults to `false`, and when enabled requires explicit `routing_user_identifier_patterns` (such as an email domain suffix) so Okta break-glass admin accounts are not accidentally routed away from Okta local auth.

## Usage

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
