variable "org_slug" {
  type        = string
  description = "23Pass organisation slug (lowercase alphanumeric and hyphens, e.g. \"acme-au\")."

  validation {
    condition     = var.org_slug != null && can(regex("^[a-z0-9][a-z0-9-]{0,46}[a-z0-9]$", var.org_slug))
    error_message = "org_slug must be 2 to 48 lowercase alphanumeric characters or hyphens."
  }
}

variable "label" {
  type        = string
  default     = null
  description = "Optional Okta application display label (defaults to \"23Pass (<org_slug>)\")."
}

variable "protocol" {
  type        = string
  default     = "oidc"
  description = "Enterprise SSO protocol for 23Pass Dashboard: \"oidc\" (default) or \"saml\"."

  validation {
    condition     = contains(["oidc", "saml"], var.protocol)
    error_message = "protocol must be either \"oidc\" or \"saml\"."
  }
}

variable "pass23_app_origin" {
  type        = string
  default     = "https://app.23pass.com.au"
  description = "Canonical origin URL of the 23Pass Dashboard."

  validation {
    condition     = can(regex("^https://", var.pass23_app_origin))
    error_message = "pass23_app_origin must start with https://."
  }
}

variable "groups_claim_name" {
  type        = string
  default     = "groups"
  description = "Name of the OIDC ID token claim or SAML attribute emitting Okta group memberships."
}

variable "groups_claim_filter_type" {
  type        = string
  default     = "REGEX"
  description = "Group claim filter operator: STARTS_WITH, EQUALS, CONTAINS, or REGEX."

  validation {
    condition     = contains(["STARTS_WITH", "EQUALS", "CONTAINS", "REGEX"], var.groups_claim_filter_type)
    error_message = "groups_claim_filter_type must be one of: STARTS_WITH, EQUALS, CONTAINS, REGEX."
  }
}

variable "groups_claim_filter_value" {
  type        = string
  default     = ".*"
  description = "Group claim filter pattern (e.g. \".*\" for REGEX or \"23pass-\" for STARTS_WITH)."
}

variable "hide_from_end_users" {
  type        = bool
  default     = false
  description = "Hide the 23Pass Dashboard app tile from end-user Okta Web and iOS dashboards."
}

variable "create_rbac_groups" {
  type        = bool
  default     = true
  description = "Create all 15 canonical 23Pass, 23Verify, and 23Vault RBAC Okta groups and assign them to the SSO app."
}

variable "additional_group_ids" {
  type        = list(string)
  default     = []
  description = "Optional existing Okta group IDs additionally assigned to the 23Pass SSO app."
}

variable "create_verify_bookmark_tile" {
  type        = bool
  default     = false
  description = "Create an Okta dashboard bookmark launcher tile for 23Verify."
}

variable "verify_bookmark_label" {
  type        = string
  default     = "23Verify"
  description = "Display label for the optional 23Verify Okta bookmark tile."
}

variable "verify_app_url" {
  type        = string
  default     = "https://www.23verify.com.au/app"
  description = "Launch URL for the optional 23Verify Okta bookmark tile."

  validation {
    condition     = can(regex("^https://", var.verify_app_url))
    error_message = "verify_app_url must start with https://."
  }
}

variable "verify_bookmark_group_ids" {
  type        = list(string)
  default     = []
  description = "Optional additional Okta group IDs assigned to the 23Verify bookmark tile."
}

variable "create_vault_bookmark_tile" {
  type        = bool
  default     = false
  description = "Create an Okta dashboard bookmark launcher tile for 23Vault."
}

variable "vault_bookmark_label" {
  type        = string
  default     = "23Vault"
  description = "Display label for the optional 23Vault Okta bookmark tile."
}

variable "vault_app_url" {
  type        = string
  default     = "https://www.23vault.com.au/app"
  description = "Launch URL for the optional 23Vault Okta bookmark tile."

  validation {
    condition     = can(regex("^https://", var.vault_app_url))
    error_message = "vault_app_url must start with https://."
  }
}

variable "vault_bookmark_group_ids" {
  type        = list(string)
  default     = []
  description = "Optional additional Okta group IDs assigned to the 23Vault bookmark tile."
}
