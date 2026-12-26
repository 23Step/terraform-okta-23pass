output "idp_id" {
  description = "Okta Identity Provider ID for 23Pass."
  value       = module.okta_oidc_idp.idp_id
}

output "pass23_setup_summary" {
  description = "Callback URI and OIDC endpoints to finish pairing in the 23Pass Dashboard."
  value       = module.okta_oidc_idp.pass23_setup_summary
}
