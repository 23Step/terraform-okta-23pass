variable "okta_org_name" {
  type        = string
  description = "Okta organisation subdomain (e.g. \"acme\" for acme.okta.com)."
}

variable "okta_base_url" {
  type        = string
  default     = "okta.com"
  description = "Okta base domain (e.g. okta.com or oktapreview.com)."
}

variable "pass23_org_slug" {
  type        = string
  description = "23Pass organisation slug (e.g. \"acme-au\")."
}

variable "protocol" {
  type        = string
  default     = "oidc"
  description = "Enterprise SSO protocol: \"oidc\" or \"saml\"."
}
