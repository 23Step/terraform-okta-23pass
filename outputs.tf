output "okta_sso" {
  description = "Non-sensitive outputs from the okta-sso submodule (null when enable_okta_sso = false)."
  value = var.enable_okta_sso ? {
    app_id               = module.okta_sso[0].app_id
    client_id            = module.okta_sso[0].client_id
    saml_metadata_url    = module.okta_sso[0].saml_metadata_url
    rbac_group_ids       = module.okta_sso[0].rbac_group_ids
    bookmark_app_ids     = module.okta_sso[0].bookmark_app_ids
    pass23_sso_endpoints = module.okta_sso[0].pass23_sso_endpoints
  } : null
}

output "okta_sso_client_secret" {
  description = "Okta OIDC client secret from the okta-sso submodule (null when enable_okta_sso = false or sso_protocol = \"saml\")."
  value       = var.enable_okta_sso ? module.okta_sso[0].client_secret : null
  sensitive   = true
}

output "okta_oidc_idp" {
  description = "Outputs from the okta-oidc-idp submodule (null when enable_okta_oidc_idp = false)."
  value = var.enable_okta_oidc_idp ? {
    idp_id               = module.okta_oidc_idp[0].idp_id
    okta_callback_uri    = module.okta_oidc_idp[0].okta_callback_uri
    routing_rule_id      = module.okta_oidc_idp[0].routing_rule_id
    pass23_setup_summary = module.okta_oidc_idp[0].pass23_setup_summary
  } : null
}
