# Okta Enterprise Dashboard SSO Only Example

Deploys `modules/okta-sso` standalone to configure Okta SSO (OIDC or SAML 2.0) for **23Pass**, **23Verify**, and **23Vault**, create all 9 RBAC Okta groups, and add optional 23Verify & 23Vault dashboard bookmark tiles.

## Usage

```bash
export OKTA_API_TOKEN="..."
terraform init
terraform plan \
  -var="okta_org_name=acme" \
  -var="pass23_org_slug=acme-au" \
  -var="protocol=oidc"
```
