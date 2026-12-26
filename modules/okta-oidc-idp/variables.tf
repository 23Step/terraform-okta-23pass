variable "name" {
  type        = string
  default     = "23Pass Verified 3FA"
  description = "Display name of the 23Pass OpenID Connect Identity Provider in Okta."
}

variable "status" {
  type        = string
  default     = "ACTIVE"
  description = "Lifecycle status of the Okta OIDC IdP: ACTIVE or INACTIVE."

  validation {
    condition     = contains(["ACTIVE", "INACTIVE"], var.status)
    error_message = "status must be ACTIVE or INACTIVE."
  }
}

variable "pass23_auth_origin" {
  type        = string
  default     = "https://auth.23pass.com"
  description = "23Pass OIDC issuer origin URL."

  validation {
    condition     = can(regex("^https://", var.pass23_auth_origin))
    error_message = "pass23_auth_origin must start with https://."
  }
}

variable "pass23_oidc_client_id" {
  type        = string
  description = "23Pass OIDC 3FA Provider client_id (created with the Okta preset in 23Pass Dashboard)."

  validation {
    condition     = var.pass23_oidc_client_id != null && length(trimspace(var.pass23_oidc_client_id)) > 0
    error_message = "pass23_oidc_client_id must be a non-empty string."
  }
}

variable "pass23_oidc_client_secret" {
  type        = string
  sensitive   = true
  description = "23Pass OIDC 3FA Provider client_secret."

  validation {
    condition     = var.pass23_oidc_client_secret != null && length(trimspace(var.pass23_oidc_client_secret)) > 0
    error_message = "pass23_oidc_client_secret must be a non-empty string."
  }
}

variable "okta_org_url" {
  type        = string
  default     = null
  description = "Optional Okta organisation base URL (e.g. https://acme.okta.com) used to compute the exact Okta OIDC callback URI output."

  validation {
    condition     = var.okta_org_url == null || can(regex("^https://", var.okta_org_url))
    error_message = "okta_org_url must start with https:// when set."
  }
}

variable "scopes" {
  type        = set(string)
  default     = ["openid", "profile", "pass23:assurance"]
  description = "OIDC scopes requested by Okta from 23Pass (include \"email\" if matching on verified email)."

  validation {
    condition     = contains(var.scopes, "openid")
    error_message = "scopes must include \"openid\"."
  }
}

variable "pkce_required" {
  type        = bool
  default     = true
  description = "Require PKCE (S256) on OIDC authorization requests from Okta to 23Pass."
}

variable "provisioning_action" {
  type        = string
  default     = "DISABLED"
  description = "Okta JIT user provisioning action for unmatched 23Pass identities: DISABLED or AUTO."

  validation {
    condition     = contains(["DISABLED", "AUTO"], var.provisioning_action)
    error_message = "provisioning_action must be DISABLED or AUTO."
  }
}

variable "account_link_action" {
  type        = string
  default     = "AUTO"
  description = "Okta account linking action when a 23Pass identity matches an existing Okta user: AUTO or DISABLED."

  validation {
    condition     = contains(["AUTO", "DISABLED"], var.account_link_action)
    error_message = "account_link_action must be AUTO or DISABLED."
  }
}

variable "subject_match_type" {
  type        = string
  default     = "USERNAME"
  description = "Okta user attribute match type: USERNAME, EMAIL, USERNAME_OR_EMAIL, or CUSTOM_ATTRIBUTE."

  validation {
    condition     = contains(["USERNAME", "EMAIL", "USERNAME_OR_EMAIL", "CUSTOM_ATTRIBUTE"], var.subject_match_type)
    error_message = "subject_match_type must be one of: USERNAME, EMAIL, USERNAME_OR_EMAIL, CUSTOM_ATTRIBUTE."
  }
}

variable "subject_match_attribute" {
  type        = string
  default     = null
  description = "Custom Okta user profile attribute name when subject_match_type = \"CUSTOM_ATTRIBUTE\"."
}

variable "username_template" {
  type        = string
  default     = "idpuser.email"
  description = "Okta Expression Language template mapping the 23Pass ID token claim to the Okta username."
}

variable "deprovisioned_action" {
  type        = string
  default     = "NONE"
  description = "Okta action for deprovisioned users authenticating via 23Pass: NONE or REACTIVATE."

  validation {
    condition     = contains(["NONE", "REACTIVATE"], var.deprovisioned_action)
    error_message = "deprovisioned_action must be NONE or REACTIVATE."
  }
}

variable "suspended_action" {
  type        = string
  default     = "NONE"
  description = "Okta action for suspended users authenticating via 23Pass: NONE or UNSUSPEND."

  validation {
    condition     = contains(["NONE", "UNSUSPEND"], var.suspended_action)
    error_message = "suspended_action must be NONE or UNSUSPEND."
  }
}

variable "create_routing_rule" {
  type        = bool
  default     = false
  description = "Create an Okta IdP Discovery routing rule directing matching users/domains to 23Pass."
}

variable "idp_discovery_policy_name" {
  type        = string
  default     = "Idp Discovery Policy"
  description = "Name of the existing Okta IDP_DISCOVERY policy."
}

variable "routing_rule_name" {
  type        = string
  default     = "23Pass Verified AU Routing"
  description = "Name of the created Okta IdP Discovery routing rule."
}

variable "routing_rule_priority" {
  type        = number
  default     = 1
  description = "Evaluation priority for the Okta IdP Discovery routing rule."

  validation {
    condition     = var.routing_rule_priority >= 1
    error_message = "routing_rule_priority must be at least 1."
  }
}

variable "routing_rule_status" {
  type        = string
  default     = "ACTIVE"
  description = "Status of the IdP Discovery routing rule: ACTIVE or INACTIVE."

  validation {
    condition     = contains(["ACTIVE", "INACTIVE"], var.routing_rule_status)
    error_message = "routing_rule_status must be ACTIVE or INACTIVE."
  }
}

variable "routing_user_identifier_type" {
  type        = string
  default     = "IDENTIFIER"
  description = "User identifier match mode for IdP discovery: IDENTIFIER or ATTRIBUTE."

  validation {
    condition     = contains(["IDENTIFIER", "ATTRIBUTE"], var.routing_user_identifier_type)
    error_message = "routing_user_identifier_type must be IDENTIFIER or ATTRIBUTE."
  }
}

variable "routing_user_identifier_attribute" {
  type        = string
  default     = null
  description = "User profile attribute name when routing_user_identifier_type = \"ATTRIBUTE\"."
}

variable "routing_user_identifier_patterns" {
  type = list(object({
    match_type = string
    value      = string
  }))
  default     = []
  description = "User identifier patterns (e.g. [{ match_type = \"SUFFIX\", value = \"acme.com.au\" }]) required when create_routing_rule = true."

  validation {
    condition     = alltrue([for p in var.routing_user_identifier_patterns : contains(["SUFFIX", "EQUALS", "STARTS_WITH", "CONTAINS", "EXPRESSION"], p.match_type)])
    error_message = "Each routing_user_identifier_patterns.match_type must be one of: SUFFIX, EQUALS, STARTS_WITH, CONTAINS, EXPRESSION."
  }
}
