output "app_id" {
  description = "Okta application ID of the 23Pass Dashboard SSO app."
  value       = local.sso_app_id
}

output "client_id" {
  description = "Okta OIDC client_id (null when protocol = \"saml\")."
  value       = var.protocol == "oidc" ? okta_app_oauth.sso[0].client_id : null
}

output "client_secret" {
  description = "Okta OIDC client_secret (sensitive; null when protocol = \"saml\")."
  value       = var.protocol == "oidc" ? okta_app_oauth.sso[0].client_secret : null
  sensitive   = true
}

output "saml_metadata_url" {
  description = "Okta IdP SAML 2.0 metadata URL to import into 23Pass Dashboard (null when protocol = \"oidc\")."
  value       = var.protocol == "saml" ? okta_app_saml.sso[0].metadata_url : null
}

output "rbac_group_ids" {
  description = "Map of created 23Pass, 23Verify, and 23Vault RBAC Okta group names to their Okta group IDs."
  value       = { for k, g in okta_group.rbac : k => g.id }
}

output "bookmark_app_ids" {
  description = "Map of optional 23Verify and 23Vault Okta bookmark tile app IDs."
  value = merge(
    var.create_verify_bookmark_tile ? { verify = okta_app_bookmark.verify[0].id } : {},
    var.create_vault_bookmark_tile ? { vault = okta_app_bookmark.vault[0].id } : {},
  )
}

output "pass23_sso_endpoints" {
  description = "Exact 23Pass Dashboard SSO, SAML, and SCIM 2.0 endpoints configured for this organisation."
  value = {
    protocol                = var.protocol
    direct_sso_url          = local.direct_sso_url
    oidc_redirect_uri       = local.oidc_redirect_uri
    oidc_post_logout_uri    = local.oidc_post_logout_uri
    oidc_initiate_login_uri = local.oidc_initiate_login_uri
    saml_sp_entity_id       = local.saml_entity_id
    saml_acs_url            = local.saml_acs_url
    saml_start_url          = local.saml_start_url
    scim_base_url           = local.scim_base_url
  }
}
