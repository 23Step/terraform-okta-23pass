output "okta_sso" {
  description = "Non-sensitive Okta Dashboard SSO app ID, client ID, RBAC group IDs, and 23Pass endpoints."
  value       = module.pass23_okta.okta_sso
}

output "okta_sso_client_secret" {
  description = "Okta OIDC client secret to paste into 23Pass Dashboard Enterprise SSO settings."
  value       = module.pass23_okta.okta_sso_client_secret
  sensitive   = true
}

output "okta_oidc_idp" {
  description = "Okta upstream 23Pass OIDC 3FA IdP ID, callback URI, and setup summary."
  value       = module.pass23_okta.okta_oidc_idp
}
