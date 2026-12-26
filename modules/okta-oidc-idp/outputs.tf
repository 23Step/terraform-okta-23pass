output "idp_id" {
  description = "Okta Identity Provider ID for the 23Pass OIDC 3FA IdP."
  value       = okta_idp_oidc.pass23.id
}

output "okta_callback_uri" {
  description = "Okta OIDC redirect URI to register under Allowed Redirect URIs in your 23Pass Dashboard Okta client."
  value       = local.okta_callback_uri
}

output "routing_rule_id" {
  description = "Okta IdP Discovery routing rule ID (null when create_routing_rule = false)."
  value       = var.create_routing_rule ? okta_policy_rule_idp_discovery.pass23[0].id : null
}

output "pass23_setup_summary" {
  description = "Summary of OIDC endpoints and callback URI required to finish pairing in the 23Pass Dashboard."
  value = {
    idp_id                      = okta_idp_oidc.pass23.id
    okta_callback_uri           = local.okta_callback_uri
    pass23_issuer_url           = local.auth_origin
    pass23_authorization_url    = "${local.auth_origin}/oidc/authorize"
    pass23_token_url            = "${local.auth_origin}/oidc/token"
    pass23_jwks_url             = "${local.auth_origin}/.well-known/oidc-jwks.json"
    pass23_userinfo_url         = "${local.auth_origin}/oidc/userinfo"
    pkce_required               = var.pkce_required
    routing_rule_id             = var.create_routing_rule ? okta_policy_rule_idp_discovery.pass23[0].id : null
    register_in_23pass_redirect = local.okta_callback_uri
  }
}
