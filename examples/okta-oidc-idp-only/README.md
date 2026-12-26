# Okta Upstream 23Pass OIDC 3FA IdP Only Example

Deploys `modules/okta-oidc-idp` standalone to register **23Pass** (`https://auth.23pass.com`) as an upstream OpenID Connect Identity Provider in Okta without altering your Okta IdP Discovery routing rules yet.

## Usage

```bash
export OKTA_API_TOKEN="..."
terraform init
terraform plan \
  -var="okta_org_name=acme" \
  -var="pass23_oidc_client_id=..." \
  -var="pass23_oidc_client_secret=..."
```
