module "okta_sso" {
  source = "./modules/okta-sso"
  count  = var.enable_okta_sso ? 1 : 0

  org_slug                    = var.sso_org_slug
  label                       = var.sso_label
  protocol                    = var.sso_protocol
  pass23_app_origin           = var.sso_pass23_app_origin
  groups_claim_name           = var.sso_groups_claim_name
  groups_claim_filter_type    = var.sso_groups_claim_filter_type
  groups_claim_filter_value   = var.sso_groups_claim_filter_value
  hide_from_end_users         = var.sso_hide_from_end_users
  create_rbac_groups          = var.sso_create_rbac_groups
  additional_group_ids        = var.sso_additional_group_ids
  create_verify_bookmark_tile = var.sso_create_verify_bookmark_tile
  verify_bookmark_label       = var.sso_verify_bookmark_label
  verify_app_url              = var.sso_verify_app_url
  verify_bookmark_group_ids   = var.sso_verify_bookmark_group_ids
  create_vault_bookmark_tile  = var.sso_create_vault_bookmark_tile
  vault_bookmark_label        = var.sso_vault_bookmark_label
  vault_app_url               = var.sso_vault_app_url
  vault_bookmark_group_ids    = var.sso_vault_bookmark_group_ids
}

module "okta_oidc_idp" {
  source = "./modules/okta-oidc-idp"
  count  = var.enable_okta_oidc_idp ? 1 : 0

  name                              = var.idp_name
  status                            = var.idp_status
  pass23_auth_origin                = var.idp_pass23_auth_origin
  pass23_oidc_client_id             = var.idp_pass23_oidc_client_id
  pass23_oidc_client_secret         = var.idp_pass23_oidc_client_secret
  okta_org_url                      = var.idp_okta_org_url
  scopes                            = var.idp_scopes
  pkce_required                     = var.idp_pkce_required
  provisioning_action               = var.idp_provisioning_action
  account_link_action               = var.idp_account_link_action
  subject_match_type                = var.idp_subject_match_type
  subject_match_attribute           = var.idp_subject_match_attribute
  username_template                 = var.idp_username_template
  deprovisioned_action              = var.idp_deprovisioned_action
  suspended_action                  = var.idp_suspended_action
  create_routing_rule               = var.idp_create_routing_rule
  idp_discovery_policy_name         = var.idp_discovery_policy_name
  routing_rule_name                 = var.idp_routing_rule_name
  routing_rule_priority             = var.idp_routing_rule_priority
  routing_rule_status               = var.idp_routing_rule_status
  routing_user_identifier_type      = var.idp_routing_user_identifier_type
  routing_user_identifier_attribute = var.idp_routing_user_identifier_attribute
  routing_user_identifier_patterns  = var.idp_routing_user_identifier_patterns
}
