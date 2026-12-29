locals {
  app_origin      = trimsuffix(var.pass23_app_origin, "/")
  effective_label = coalesce(var.label, "23Pass (${var.org_slug})")

  # Exact 23Pass Enterprise SSO endpoints (verified against packages/shared/src/enterprise-sso.ts)
  oidc_redirect_uri       = "${local.app_origin}/api/auth/dashboard/okta/callback"
  oidc_post_logout_uri    = "${local.app_origin}/admin"
  oidc_initiate_login_uri = "${local.app_origin}/api/auth/dashboard/okta/start?org=${var.org_slug}"
  saml_entity_id          = "${local.app_origin}/api/auth/dashboard/sso/saml/metadata/${var.org_slug}"
  saml_acs_url            = "${local.app_origin}/api/auth/dashboard/sso/saml/acs/${var.org_slug}"
  saml_start_url          = "${local.app_origin}/api/auth/dashboard/sso/saml/start?org=${var.org_slug}"
  direct_sso_url          = "${local.app_origin}/admin?org=${var.org_slug}"
  scim_base_url           = "${local.app_origin}/api/scim/v2"

  rbac_group_keys = [
    "23pass-owners",
    "23pass-admins",
    "23pass-developers",
    "23pass-identity-operators",
    "23pass-auditors",
    "23pass-sso-admins",
    "23pass-billing-admins",
    "23pass-billing-viewers",
    "23pass-members",
    "23pass-verify-admins",
    "23pass-verify-viewers",
    "23pass-vault-admins",
    "23pass-vault-viewers",
    "23pass-aml-admins",
    "23pass-aml-viewers",
  ]

  rbac_groups = {
    "23pass-owners"             = "Full 23Pass, 23Verify, and 23Vault organisation owner access."
    "23pass-admins"             = "Full 23Pass product and team operations administrator access."
    "23pass-developers"         = "Configure projects, Site Guard routes, SDK/API keys, Identity, Login/OIDC, and Identity Lab."
    "23pass-identity-operators" = "Operate 23Pass Identity KYC verification sessions and webhook replays without secret key access."
    "23pass-auditors"           = "Read-only compliance access to Audit Logs, Cyber Insurance packs, Monitor PDFs, and team roster."
    "23pass-sso-admins"         = "Manage Enterprise SSO rollout, SAML certs, workspace login policy, OIDC apps, and non-privileged group mappings."
    "23pass-billing-admins"     = "Manage subscriptions, payment methods, GST invoices, and ecosystem add-on tiers."
    "23pass-billing-viewers"    = "Read-only visibility into subscriptions, monthly usage, GST cost estimates, and Partner Fleet billing."
    "23pass-members"            = "Standard read-only 23Pass workspace member access (secret keys and PII redacted)."
    "23pass-verify-admins"      = "Administer 23Verify helpdesk caller verification and identity checks."
    "23pass-verify-viewers"     = "Read-only auditor access to 23Verify verification logs and reports."
    "23pass-vault-admins"       = "Administer 23Vault zero-knowledge document rooms and access policies."
    "23pass-vault-viewers"      = "Read-only access to authorised 23Vault document rooms."
    "23pass-aml-admins"         = "Administer 23AML compliance checks, DVS workflows, and AUSTRAC reporting."
    "23pass-aml-viewers"        = "Read-only auditor access to 23AML compliance cases and reports."
  }

  verify_rbac_keys = [
    "23pass-owners",
    "23pass-verify-admins",
    "23pass-verify-viewers",
  ]

  vault_rbac_keys = [
    "23pass-owners",
    "23pass-vault-admins",
    "23pass-vault-viewers",
  ]

  sso_app_id = var.protocol == "oidc" ? okta_app_oauth.sso[0].id : okta_app_saml.sso[0].id
}

resource "okta_app_oauth" "sso" {
  count = var.protocol == "oidc" ? 1 : 0

  label                      = local.effective_label
  type                       = "web"
  grant_types                = ["authorization_code"]
  response_types             = ["code"]
  token_endpoint_auth_method = "client_secret_basic"
  pkce_required              = true

  redirect_uris             = [local.oidc_redirect_uri]
  post_logout_redirect_uris = [local.oidc_post_logout_uri]
  login_mode                = "SPEC"
  login_uri                 = local.oidc_initiate_login_uri
  login_scopes              = ["openid", "email", "profile"]
  hide_ios                  = var.hide_from_end_users
  hide_web                  = var.hide_from_end_users

  groups_claim {
    type        = "FILTER"
    filter_type = var.groups_claim_filter_type
    name        = var.groups_claim_name
    value       = var.groups_claim_filter_value
  }
}

resource "okta_app_saml" "sso" {
  count = var.protocol == "saml" ? 1 : 0

  label                    = local.effective_label
  sso_url                  = local.saml_acs_url
  recipient                = local.saml_acs_url
  destination              = local.saml_acs_url
  audience                 = local.saml_entity_id
  subject_name_id_template = "$${user.userName}"
  subject_name_id_format   = "urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress"
  response_signed          = true
  assertion_signed         = true
  signature_algorithm      = "RSA_SHA256"
  digest_algorithm         = "SHA256"
  hide_ios                 = var.hide_from_end_users
  hide_web                 = var.hide_from_end_users

  attribute_statements {
    name         = var.groups_claim_name
    type         = "GROUP"
    filter_type  = var.groups_claim_filter_type
    filter_value = var.groups_claim_filter_value
  }
}

resource "okta_group" "rbac" {
  for_each = var.create_rbac_groups ? local.rbac_groups : {}

  name        = each.key
  description = each.value
}

resource "okta_app_group_assignments" "sso" {
  count = var.create_rbac_groups || length(var.additional_group_ids) > 0 ? 1 : 0

  app_id = local.sso_app_id

  dynamic "group" {
    for_each = concat(
      var.create_rbac_groups ? [for k in local.rbac_group_keys : okta_group.rbac[k].id] : [],
      var.additional_group_ids,
    )
    content {
      id = group.value
    }
  }
}

resource "okta_app_bookmark" "verify" {
  count = var.create_verify_bookmark_tile ? 1 : 0

  label    = var.verify_bookmark_label
  url      = var.verify_app_url
  hide_ios = false
  hide_web = false
}

resource "okta_app_group_assignments" "verify_bookmark" {
  count = var.create_verify_bookmark_tile && (var.create_rbac_groups || length(var.verify_bookmark_group_ids) > 0) ? 1 : 0

  app_id = okta_app_bookmark.verify[0].id

  dynamic "group" {
    for_each = concat(
      var.create_rbac_groups ? [for k in local.verify_rbac_keys : okta_group.rbac[k].id] : [],
      var.verify_bookmark_group_ids,
    )
    content {
      id = group.value
    }
  }
}

resource "okta_app_bookmark" "vault" {
  count = var.create_vault_bookmark_tile ? 1 : 0

  label    = var.vault_bookmark_label
  url      = var.vault_app_url
  hide_ios = false
  hide_web = false
}

resource "okta_app_group_assignments" "vault_bookmark" {
  count = var.create_vault_bookmark_tile && (var.create_rbac_groups || length(var.vault_bookmark_group_ids) > 0) ? 1 : 0

  app_id = okta_app_bookmark.vault[0].id

  dynamic "group" {
    for_each = concat(
      var.create_rbac_groups ? [for k in local.vault_rbac_keys : okta_group.rbac[k].id] : [],
      var.vault_bookmark_group_ids,
    )
    content {
      id = group.value
    }
  }
}
