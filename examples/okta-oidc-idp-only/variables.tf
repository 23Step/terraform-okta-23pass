variable "okta_org_name" {
  type        = string
  description = "Okta organisation subdomain (e.g. \"acme\" for acme.okta.com)."
}

variable "okta_base_url" {
  type        = string
  default     = "okta.com"
  description = "Okta base domain (e.g. okta.com or oktapreview.com)."
}

variable "pass23_oidc_client_id" {
  type        = string
  description = "23Pass OIDC 3FA Provider client_id (Okta preset)."
}

variable "pass23_oidc_client_secret" {
  type        = string
  sensitive   = true
  description = "23Pass OIDC 3FA Provider client_secret."
}
