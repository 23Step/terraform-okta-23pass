module "pass23_okta" {
  source = "../.."

  # 1. Okta Enterprise Dashboard SSO (23Pass, 23Verify & 23Vault) + 9 RBAC Groups
  enable_okta_sso                 = true
  sso_org_slug                    = var.pass23_org_slug
  sso_protocol                    = "oidc"
  sso_create_rbac_groups          = true
  sso_create_verify_bookmark_tile = true
  sso_create_vault_bookmark_tile  = true

  # 2. 23Pass as Upstream OIDC 3FA IdP in Okta + Domain-Scoped IdP Discovery Rule
  enable_okta_oidc_idp          = true
  idp_pass23_oidc_client_id     = var.pass23_oidc_client_id
  idp_pass23_oidc_client_secret = var.pass23_oidc_client_secret
  idp_okta_org_url              = "https://${var.okta_org_name}.${var.okta_base_url}"
  idp_create_routing_rule       = true
  idp_routing_user_identifier_patterns = [
    {
      match_type = "SUFFIX"
      value      = var.routing_email_domain
    }
  ]
}
