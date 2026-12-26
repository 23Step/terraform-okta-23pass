locals {
  auth_origin = trimsuffix(var.pass23_auth_origin, "/")

  okta_callback_uri = var.okta_org_url != null && var.okta_org_url != "" ? "${trimsuffix(var.okta_org_url, "/")}/oauth2/v1/authorize/callback" : "https://<your-okta-domain>/oauth2/v1/authorize/callback"
}

resource "okta_idp_oidc" "pass23" {
  name                  = var.name
  status                = var.status
  protocol_type         = "OIDC"
  issuer_url            = local.auth_origin
  authorization_url     = "${local.auth_origin}/oidc/authorize"
  authorization_binding = "HTTP-REDIRECT"
  token_url             = "${local.auth_origin}/oidc/token"
  token_binding         = "HTTP-POST"
  jwks_url              = "${local.auth_origin}/.well-known/oidc-jwks.json"
  jwks_binding          = "HTTP-REDIRECT"
  user_info_url         = "${local.auth_origin}/oidc/userinfo"
  user_info_binding     = "HTTP-REDIRECT"

  client_id     = var.pass23_oidc_client_id
  client_secret = var.pass23_oidc_client_secret
  scopes        = var.scopes
  pkce_required = var.pkce_required

  provisioning_action     = var.provisioning_action
  account_link_action     = var.account_link_action
  subject_match_type      = var.subject_match_type
  subject_match_attribute = var.subject_match_type == "CUSTOM_ATTRIBUTE" ? var.subject_match_attribute : null
  username_template       = var.username_template
  deprovisioned_action    = var.deprovisioned_action
  suspended_action        = var.suspended_action

  lifecycle {
    precondition {
      condition     = var.subject_match_type != "CUSTOM_ATTRIBUTE" || (var.subject_match_attribute != null && var.subject_match_attribute != "")
      error_message = "subject_match_attribute must be set when subject_match_type = \"CUSTOM_ATTRIBUTE\"."
    }
  }
}

data "okta_policy" "idp_discovery" {
  count = var.create_routing_rule ? 1 : 0

  name = var.idp_discovery_policy_name
  type = "IDP_DISCOVERY"
}

resource "okta_policy_rule_idp_discovery" "pass23" {
  count = var.create_routing_rule ? 1 : 0

  policy_id                 = data.okta_policy.idp_discovery[0].id
  name                      = var.routing_rule_name
  priority                  = var.routing_rule_priority
  status                    = var.routing_rule_status
  network_connection        = "ANYWHERE"
  user_identifier_type      = var.routing_user_identifier_type
  user_identifier_attribute = var.routing_user_identifier_type == "ATTRIBUTE" ? var.routing_user_identifier_attribute : null

  idp_providers {
    id   = okta_idp_oidc.pass23.id
    type = "OIDC"
  }

  dynamic "user_identifier_patterns" {
    for_each = var.routing_user_identifier_patterns
    content {
      match_type = user_identifier_patterns.value.match_type
      value      = user_identifier_patterns.value.value
    }
  }

  lifecycle {
    precondition {
      condition     = length(var.routing_user_identifier_patterns) > 0
      error_message = "routing_user_identifier_patterns must contain at least one pattern (e.g. email domain SUFFIX) when create_routing_rule = true to avoid routing break-glass Okta admin logins."
    }

    precondition {
      condition     = var.routing_user_identifier_type != "ATTRIBUTE" || (var.routing_user_identifier_attribute != null && var.routing_user_identifier_attribute != "")
      error_message = "routing_user_identifier_attribute must be set when routing_user_identifier_type = \"ATTRIBUTE\"."
    }
  }
}
