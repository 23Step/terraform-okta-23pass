output "app_id" {
  description = "Okta application ID for 23Pass Dashboard SSO."
  value       = module.okta_sso.app_id
}

output "client_id" {
  description = "Okta OIDC client ID (null when protocol = \"saml\")."
  value       = module.okta_sso.client_id
}

output "client_secret" {
  description = "Okta OIDC client secret (sensitive; null when protocol = \"saml\")."
  value       = module.okta_sso.client_secret
  sensitive   = true
}

output "saml_metadata_url" {
  description = "Okta SAML 2.0 metadata URL (null when protocol = \"oidc\")."
  value       = module.okta_sso.saml_metadata_url
}

output "pass23_sso_endpoints" {
  description = "Configured 23Pass Dashboard SSO and SCIM 2.0 endpoints."
  value       = module.okta_sso.pass23_sso_endpoints
}
