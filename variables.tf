# ---------------------------------------------------------------------------
# Feature Toggles
# ---------------------------------------------------------------------------

variable "enable_okta_sso" {
  type        = bool
  default     = true
  description = "Deploy Okta Enterprise Dashboard SSO (OIDC or SAML 2.0), optional 15 RBAC groups, and optional 23Verify/23Vault bookmark tiles."
}

variable "enable_okta_oidc_idp" {
  type        = bool
  default     = false
  description = "Deploy 23Pass as an upstream OpenID Connect 3FA Identity Provider in Okta with optional IdP Discovery routing."
}

# ---------------------------------------------------------------------------
# Okta Dashboard SSO Inputs (used when enable_okta_sso = true)
# ---------------------------------------------------------------------------

variable "sso_org_slug" {
  type        = string
  default     = null
  description = "23Pass organisation slug (required when enable_okta_sso = true)."
}

variable "sso_label" {
  type        = string
  default     = null
  description = "Optional Okta application display label (defaults to \"23Pass (<sso_org_slug>)\")."
}

variable "sso_protocol" {
  type        = string
  default     = "oidc"
  description = "Enterprise SSO protocol for 23Pass Dashboard: \"oidc\" (default) or \"saml\"."
}

variable "sso_pass23_app_origin" {
  type        = string
  default     = "https://app.23pass.com.au"
  description = "Canonical origin URL of the 23Pass Dashboard."
}

variable "sso_groups_claim_name" {
  type        = string
  default     = "groups"
  description = "Name of the OIDC ID token claim or SAML attribute emitting Okta groups."
}

variable "sso_groups_claim_filter_type" {
  type        = string
  default     = "REGEX"
  description = "Group claim filter operator: STARTS_WITH, EQUALS, CONTAINS, or REGEX."
}

variable "sso_groups_claim_filter_value" {
  type        = string
  default     = ".*"
  description = "Group claim filter value (e.g. \".*\" for REGEX or \"23pass-\" for STARTS_WITH)."
}

variable "sso_hide_from_end_users" {
  type        = bool
  default     = false
  description = "Hide the 23Pass Dashboard app tile from end-user Okta Web and iOS dashboards."
}

variable "sso_create_rbac_groups" {
  type        = bool
  default     = true
  description = "Create all 15 canonical 23Pass, 23Verify, and 23Vault RBAC Okta groups and assign them to the SSO app."
}

variable "sso_additional_group_ids" {
  type        = list(string)
  default     = []
  description = "Optional existing Okta group IDs additionally assigned to the 23Pass SSO app."
}

variable "sso_create_verify_bookmark_tile" {
  type        = bool
  default     = false
  description = "Create an Okta dashboard bookmark launcher tile for 23Verify."
}

variable "sso_verify_bookmark_label" {
  type        = string
  default     = "23Verify"
  description = "Display label for the optional 23Verify Okta bookmark tile."
}

variable "sso_verify_app_url" {
  type        = string
  default     = "https://www.23verify.com.au/app"
  description = "Launch URL for the optional 23Verify Okta bookmark tile."
}

variable "sso_verify_bookmark_group_ids" {
  type        = list(string)
  default     = []
  description = "Optional additional Okta group IDs assigned to the 23Verify bookmark tile."
}

variable "sso_create_vault_bookmark_tile" {
  type        = bool
  default     = false
  description = "Create an Okta dashboard bookmark launcher tile for 23Vault."
}

variable "sso_vault_bookmark_label" {
  type        = string
  default     = "23Vault"
  description = "Display label for the optional 23Vault Okta bookmark tile."
}

variable "sso_vault_app_url" {
  type        = string
  default     = "https://www.23vault.com.au/app"
  description = "Launch URL for the optional 23Vault Okta bookmark tile."
}

variable "sso_vault_bookmark_group_ids" {
  type        = list(string)
  default     = []
  description = "Optional additional Okta group IDs assigned to the 23Vault bookmark tile."
}

# ---------------------------------------------------------------------------
# Okta Upstream OIDC 3FA IdP Inputs (used when enable_okta_oidc_idp = true)
# ---------------------------------------------------------------------------

variable "idp_name" {
  type        = string
  default     = "23Pass Verified 3FA"
  description = "Display name of the 23Pass OIDC Identity Provider in Okta."
}

variable "idp_status" {
  type        = string
  default     = "ACTIVE"
  description = "Lifecycle status of the Okta OIDC IdP: ACTIVE or INACTIVE."
}

variable "idp_pass23_auth_origin" {
  type        = string
  default     = "https://auth.23pass.com"
  description = "23Pass OIDC issuer origin URL."
}

variable "idp_pass23_oidc_client_id" {
  type        = string
  default     = null
  description = "23Pass OIDC 3FA Provider client_id (required when enable_okta_oidc_idp = true)."
}

variable "idp_pass23_oidc_client_secret" {
  type        = string
  default     = null
  sensitive   = true
  description = "23Pass OIDC 3FA Provider client_secret (required when enable_okta_oidc_idp = true)."
}

variable "idp_okta_org_url" {
  type        = string
  default     = null
  description = "Optional Okta organisation base URL (e.g. https://acme.okta.com) used to compute the exact Okta OIDC callback URI output."
}

variable "idp_scopes" {
  type        = set(string)
  default     = ["openid", "profile", "pass23:assurance"]
  description = "OIDC scopes requested by Okta from 23Pass."
}

variable "idp_pkce_required" {
  type        = bool
  default     = true
  description = "Require PKCE (S256) on OIDC authorization requests from Okta to 23Pass."
}

variable "idp_provisioning_action" {
  type        = string
  default     = "DISABLED"
  description = "Okta JIT user provisioning action for unmatched 23Pass identities: DISABLED or AUTO."
}

variable "idp_account_link_action" {
  type        = string
  default     = "AUTO"
  description = "Okta account linking action when a 23Pass identity matches an existing Okta user: AUTO or DISABLED."
}

variable "idp_subject_match_type" {
  type        = string
  default     = "USERNAME"
  description = "Okta user attribute match type: USERNAME, EMAIL, USERNAME_OR_EMAIL, or CUSTOM_ATTRIBUTE."
}

variable "idp_subject_match_attribute" {
  type        = string
  default     = null
  description = "Custom Okta user profile attribute name when idp_subject_match_type = \"CUSTOM_ATTRIBUTE\"."
}

variable "idp_username_template" {
  type        = string
  default     = "idpuser.email"
  description = "Okta Expression Language template mapping the 23Pass ID token to the Okta username."
}

variable "idp_deprovisioned_action" {
  type        = string
  default     = "NONE"
  description = "Okta action for deprovisioned users authenticating via 23Pass: NONE or REACTIVATE."
}

variable "idp_suspended_action" {
  type        = string
  default     = "NONE"
  description = "Okta action for suspended users authenticating via 23Pass: NONE or UNSUSPEND."
}

variable "idp_create_routing_rule" {
  type        = bool
  default     = false
  description = "Create an Okta IdP Discovery routing rule forwarding matching users/domains to 23Pass."
}

variable "idp_discovery_policy_name" {
  type        = string
  default     = "Idp Discovery Policy"
  description = "Name of the existing Okta IDP_DISCOVERY policy."
}

variable "idp_routing_rule_name" {
  type        = string
  default     = "23Pass Verified AU Routing"
  description = "Name of the created Okta IdP Discovery routing rule."
}

variable "idp_routing_rule_priority" {
  type        = number
  default     = 1
  description = "Evaluation priority for the Okta IdP Discovery routing rule."
}

variable "idp_routing_rule_status" {
  type        = string
  default     = "ACTIVE"
  description = "Status of the IdP Discovery routing rule: ACTIVE or INACTIVE."
}

variable "idp_routing_user_identifier_type" {
  type        = string
  default     = "IDENTIFIER"
  description = "User identifier match mode for IdP discovery: IDENTIFIER or ATTRIBUTE."
}

variable "idp_routing_user_identifier_attribute" {
  type        = string
  default     = null
  description = "User profile attribute name when idp_routing_user_identifier_type = \"ATTRIBUTE\"."
}

variable "idp_routing_user_identifier_patterns" {
  type = list(object({
    match_type = string
    value      = string
  }))
  default     = []
  description = "Identifier patterns (e.g. [{ match_type = \"SUFFIX\", value = \"acme.com.au\" }]) required when idp_create_routing_rule = true."
}
