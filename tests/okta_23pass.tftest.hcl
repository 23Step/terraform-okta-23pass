mock_provider "okta" {}

run "root_both_disabled" {
  command = apply

  variables {
    enable_okta_sso      = false
    enable_okta_oidc_idp = false
  }

  assert {
    condition     = output.okta_sso == null
    error_message = "okta_sso output must be null when enable_okta_sso = false."
  }

  assert {
    condition     = output.okta_sso_client_secret == null
    error_message = "okta_sso_client_secret output must be null when enable_okta_sso = false."
  }

  assert {
    condition     = output.okta_oidc_idp == null
    error_message = "okta_oidc_idp output must be null when enable_okta_oidc_idp = false."
  }
}

run "root_full_composition" {
  command = apply

  variables {
    enable_okta_sso                 = true
    sso_org_slug                    = "acme-au"
    sso_protocol                    = "oidc"
    sso_create_rbac_groups          = true
    sso_create_verify_bookmark_tile = true
    sso_create_vault_bookmark_tile  = true
    enable_okta_oidc_idp            = true
    idp_pass23_oidc_client_id       = "p23_oidc_root_client"
    idp_pass23_oidc_client_secret   = "p23_oidc_root_secret_0123456789"
    idp_okta_org_url                = "https://acme.okta.com"
    idp_create_routing_rule         = true
    idp_routing_user_identifier_patterns = [
      {
        match_type = "SUFFIX"
        value      = "acme.com.au"
      }
    ]
  }

  assert {
    condition     = output.okta_sso != null
    error_message = "okta_sso output must be populated when enable_okta_sso = true."
  }

  assert {
    condition     = length(output.okta_sso.rbac_group_ids) == 15
    error_message = "All 15 canonical 23Pass/23Verify/23Vault/23AML RBAC Okta groups must be created."
  }

  assert {
    condition     = contains(keys(output.okta_sso.bookmark_app_ids), "verify") && contains(keys(output.okta_sso.bookmark_app_ids), "vault")
    error_message = "Both verify and vault bookmark tile IDs must be exported when enabled."
  }

  assert {
    condition     = output.okta_oidc_idp != null
    error_message = "okta_oidc_idp output must be populated when enable_okta_oidc_idp = true."
  }

  assert {
    condition     = output.okta_oidc_idp.okta_callback_uri == "https://acme.okta.com/oauth2/v1/authorize/callback"
    error_message = "okta_callback_uri must match Okta's OIDC authorize callback path."
  }

  assert {
    condition     = output.okta_oidc_idp.routing_rule_id != null
    error_message = "routing_rule_id must be populated when idp_create_routing_rule = true."
  }
}

run "okta_sso_oidc_mode_rbac_and_bookmarks" {
  command = apply

  module {
    source = "./modules/okta-sso"
  }

  variables {
    org_slug                    = "acme-au"
    protocol                    = "oidc"
    create_rbac_groups          = true
    create_verify_bookmark_tile = true
    create_vault_bookmark_tile  = true
  }

  assert {
    condition     = length(okta_app_oauth.sso) == 1 && length(okta_app_saml.sso) == 0
    error_message = "OIDC mode must create okta_app_oauth.sso and skip okta_app_saml.sso."
  }

  assert {
    condition     = okta_app_oauth.sso[0].label == "23Pass (acme-au)"
    error_message = "Default Okta OIDC app label must be 23Pass (<org_slug>)."
  }

  assert {
    condition     = contains(okta_app_oauth.sso[0].grant_types, "authorization_code")
    error_message = "OIDC app must enable authorization_code grant."
  }

  assert {
    condition     = okta_app_oauth.sso[0].token_endpoint_auth_method == "client_secret_basic"
    error_message = "OIDC app must enforce client_secret_basic token auth."
  }

  assert {
    condition     = okta_app_oauth.sso[0].pkce_required == true
    error_message = "OIDC app must require PKCE."
  }

  assert {
    condition     = contains(okta_app_oauth.sso[0].redirect_uris, "https://app.23pass.com.au/api/auth/dashboard/okta/callback")
    error_message = "OIDC redirect_uris must include exact /api/auth/dashboard/okta/callback URL."
  }

  assert {
    condition     = okta_app_oauth.sso[0].login_uri == "https://app.23pass.com.au/api/auth/dashboard/okta/start?org=acme-au"
    error_message = "OIDC login_uri must point to /api/auth/dashboard/okta/start?org=<org_slug>."
  }

  assert {
    condition     = one(okta_app_oauth.sso[0].groups_claim).name == "groups" && one(okta_app_oauth.sso[0].groups_claim).filter_type == "REGEX" && one(okta_app_oauth.sso[0].groups_claim).value == ".*"
    error_message = "OIDC groups_claim must emit groups via REGEX .* by default."
  }

  assert {
    condition = toset(keys(okta_group.rbac)) == toset([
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
    ])
    error_message = "All 15 canonical RBAC Okta groups (23pass-owners .. 23pass-aml-viewers) must be created."
  }

  assert {
    condition     = length(okta_app_group_assignments.sso) == 1
    error_message = "RBAC groups must be assigned to the Okta SSO application."
  }

  assert {
    condition     = length(okta_app_bookmark.verify) == 1 && okta_app_bookmark.verify[0].url == "https://www.23verify.com.au/app"
    error_message = "23Verify Okta bookmark tile must be created with canonical URL."
  }

  assert {
    condition     = length(okta_app_bookmark.vault) == 1 && okta_app_bookmark.vault[0].url == "https://www.23vault.com.au/app"
    error_message = "23Vault Okta bookmark tile must be created with canonical URL."
  }

  assert {
    condition     = length(okta_app_group_assignments.verify_bookmark) == 1 && length(okta_app_group_assignments.vault_bookmark) == 1
    error_message = "Product-scoped RBAC groups must be assigned to 23Verify and 23Vault bookmark tiles."
  }

  assert {
    condition     = output.saml_metadata_url == null && output.client_id != null
    error_message = "OIDC mode must export client_id and leave saml_metadata_url null."
  }
}

run "okta_sso_saml_mode" {
  command = apply

  module {
    source = "./modules/okta-sso"
  }

  variables {
    org_slug           = "acme-au"
    protocol           = "saml"
    create_rbac_groups = false
  }

  assert {
    condition     = length(okta_app_saml.sso) == 1 && length(okta_app_oauth.sso) == 0
    error_message = "SAML mode must create okta_app_saml.sso and skip okta_app_oauth.sso."
  }

  assert {
    condition     = okta_app_saml.sso[0].sso_url == "https://app.23pass.com.au/api/auth/dashboard/sso/saml/acs/acme-au"
    error_message = "SAML sso_url must match /api/auth/dashboard/sso/saml/acs/<org_slug>."
  }

  assert {
    condition     = okta_app_saml.sso[0].recipient == "https://app.23pass.com.au/api/auth/dashboard/sso/saml/acs/acme-au"
    error_message = "SAML recipient must match ACS URL."
  }

  assert {
    condition     = okta_app_saml.sso[0].destination == "https://app.23pass.com.au/api/auth/dashboard/sso/saml/acs/acme-au"
    error_message = "SAML destination must match ACS URL."
  }

  assert {
    condition     = okta_app_saml.sso[0].audience == "https://app.23pass.com.au/api/auth/dashboard/sso/saml/metadata/acme-au"
    error_message = "SAML audience must match /api/auth/dashboard/sso/saml/metadata/<org_slug>."
  }

  assert {
    condition     = okta_app_saml.sso[0].signature_algorithm == "RSA_SHA256"
    error_message = "SAML signature_algorithm must be RSA_SHA256."
  }

  assert {
    condition     = okta_app_saml.sso[0].digest_algorithm == "SHA256"
    error_message = "SAML digest_algorithm must be SHA256."
  }

  assert {
    condition     = okta_app_saml.sso[0].response_signed == true && okta_app_saml.sso[0].assertion_signed == true
    error_message = "Both SAML response and assertion must be signed."
  }

  assert {
    condition     = okta_app_saml.sso[0].attribute_statements[0].type == "GROUP" && okta_app_saml.sso[0].attribute_statements[0].name == "groups"
    error_message = "SAML attribute_statements must emit GROUP membership under groups."
  }

  assert {
    condition     = length(okta_group.rbac) == 0
    error_message = "No RBAC groups should be created when create_rbac_groups = false."
  }

  assert {
    condition     = output.client_id == null && output.client_secret == null && output.saml_metadata_url != null
    error_message = "SAML mode must export saml_metadata_url and leave OIDC credentials null."
  }
}

run "okta_oidc_idp_with_discovery_routing_rule" {
  command = apply

  module {
    source = "./modules/okta-oidc-idp"
  }

  variables {
    pass23_oidc_client_id     = "p23_oidc_idp_client"
    pass23_oidc_client_secret = "p23_oidc_idp_secret_0123456789"
    okta_org_url              = "https://acme.okta.com"
    create_routing_rule       = true
    routing_user_identifier_patterns = [
      {
        match_type = "SUFFIX"
        value      = "acme.com.au"
      }
    ]
  }

  assert {
    condition     = okta_idp_oidc.pass23.issuer_url == "https://auth.23pass.com"
    error_message = "OIDC IdP issuer_url must default to https://auth.23pass.com."
  }

  assert {
    condition     = okta_idp_oidc.pass23.authorization_url == "https://auth.23pass.com/oidc/authorize"
    error_message = "OIDC IdP authorization_url must be https://auth.23pass.com/oidc/authorize."
  }

  assert {
    condition     = okta_idp_oidc.pass23.token_url == "https://auth.23pass.com/oidc/token"
    error_message = "OIDC IdP token_url must be https://auth.23pass.com/oidc/token."
  }

  assert {
    condition     = okta_idp_oidc.pass23.jwks_url == "https://auth.23pass.com/.well-known/oidc-jwks.json"
    error_message = "OIDC IdP jwks_url must be https://auth.23pass.com/.well-known/oidc-jwks.json."
  }

  assert {
    condition     = okta_idp_oidc.pass23.user_info_url == "https://auth.23pass.com/oidc/userinfo"
    error_message = "OIDC IdP user_info_url must be https://auth.23pass.com/oidc/userinfo."
  }

  assert {
    condition     = contains(okta_idp_oidc.pass23.scopes, "pass23:assurance")
    error_message = "OIDC IdP scopes must include pass23:assurance."
  }

  assert {
    condition     = okta_idp_oidc.pass23.pkce_required == true
    error_message = "OIDC IdP must require PKCE by default."
  }

  assert {
    condition     = okta_idp_oidc.pass23.provisioning_action == "DISABLED"
    error_message = "OIDC IdP must default provisioning_action to DISABLED."
  }

  assert {
    condition     = output.okta_callback_uri == "https://acme.okta.com/oauth2/v1/authorize/callback"
    error_message = "okta_callback_uri must combine okta_org_url with /oauth2/v1/authorize/callback."
  }

  assert {
    condition     = length(okta_policy_rule_idp_discovery.pass23) == 1
    error_message = "IdP Discovery routing rule must be created when create_routing_rule = true."
  }

  assert {
    condition     = one([for p in okta_policy_rule_idp_discovery.pass23[0].user_identifier_patterns : p.value]) == "acme.com.au"
    error_message = "IdP Discovery routing rule must attach the configured user_identifier_patterns."
  }
}

run "okta_oidc_idp_default_no_routing_rule" {
  command = apply

  module {
    source = "./modules/okta-oidc-idp"
  }

  variables {
    pass23_oidc_client_id     = "p23_oidc_idp_client"
    pass23_oidc_client_secret = "p23_oidc_idp_secret_0123456789"
  }

  assert {
    condition     = length(okta_policy_rule_idp_discovery.pass23) == 0
    error_message = "IdP Discovery routing rule must not be created by default."
  }

  assert {
    condition     = output.routing_rule_id == null
    error_message = "routing_rule_id output must be null when create_routing_rule = false."
  }

  assert {
    condition     = output.okta_callback_uri == "https://<your-okta-domain>/oauth2/v1/authorize/callback"
    error_message = "okta_callback_uri must emit placeholder URI when okta_org_url is omitted."
  }
}

run "okta_oidc_idp_anti_lockout_rejects_empty_routing_patterns" {
  command = plan

  module {
    source = "./modules/okta-oidc-idp"
  }

  variables {
    pass23_oidc_client_id            = "p23_oidc_idp_client"
    pass23_oidc_client_secret        = "p23_oidc_idp_secret_0123456789"
    create_routing_rule              = true
    routing_user_identifier_patterns = []
  }

  expect_failures = [
    okta_policy_rule_idp_discovery.pass23,
  ]
}

run "okta_oidc_idp_rejects_custom_attribute_without_name" {
  command = plan

  module {
    source = "./modules/okta-oidc-idp"
  }

  variables {
    pass23_oidc_client_id     = "p23_oidc_idp_client"
    pass23_oidc_client_secret = "p23_oidc_idp_secret_0123456789"
    subject_match_type        = "CUSTOM_ATTRIBUTE"
    subject_match_attribute   = null
  }

  expect_failures = [
    okta_idp_oidc.pass23,
  ]
}

run "okta_oidc_idp_rejects_scopes_missing_openid" {
  command = plan

  module {
    source = "./modules/okta-oidc-idp"
  }

  variables {
    pass23_oidc_client_id     = "p23_oidc_idp_client"
    pass23_oidc_client_secret = "p23_oidc_idp_secret_0123456789"
    scopes                    = ["profile", "pass23:assurance"]
  }

  expect_failures = [
    var.scopes,
  ]
}
