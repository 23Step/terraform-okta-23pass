module "okta_oidc_idp" {
  source = "../../modules/okta-oidc-idp"

  pass23_oidc_client_id     = var.pass23_oidc_client_id
  pass23_oidc_client_secret = var.pass23_oidc_client_secret
  okta_org_url              = "https://${var.okta_org_name}.${var.okta_base_url}"
  scopes                    = ["openid", "profile", "email", "pass23:assurance"]
  create_routing_rule       = false
}
