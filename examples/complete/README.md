# Complete Example: Okta Dashboard SSO + Upstream 23Pass OIDC 3FA IdP

Provisions both submodules via the root module:

1. **Okta Dashboard SSO** (`modules/okta-sso`): OIDC Web App for 23Pass, 23Verify, and 23Vault with all 9 RBAC groups and 23Verify / 23Vault dashboard bookmark tiles.
2. **Upstream 23Pass OIDC 3FA IdP** (`modules/okta-oidc-idp`): `okta_idp_oidc` connected to `https://auth.23pass.com` with an IdP Discovery routing rule scoped to your Australian email domain.

## Usage

```bash
export OKTA_API_TOKEN="..."
terraform init
terraform plan \
  -var="okta_org_name=acme" \
  -var="pass23_org_slug=acme-au" \
  -var="pass23_oidc_client_id=..." \
  -var="pass23_oidc_client_secret=..." \
  -var="routing_email_domain=acme.com.au"
```
