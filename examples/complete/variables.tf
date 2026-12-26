variable "okta_org_name" {
  type        = string
  description = "Okta organisation subdomain (e.g. \"acme\" for acme.okta.com)."
}

variable "okta_base_url" {
  type        = string
  default     = "okta.com"
  description = "Okta base domain (e.g. okta.com, oktapreview.com, or okta-emea.com)."
}

variable "pass23_org_slug" {
  type        = string
  description = "23Pass organisation slug (e.g. \"acme-au\")."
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

variable "routing_email_domain" {
  type        = string
  description = "Email domain routed to 23Pass via Okta IdP Discovery (e.g. \"acme.com.au\")."
}
