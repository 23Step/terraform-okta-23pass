module "okta_sso" {
  source = "../../modules/okta-sso"

  org_slug                    = var.pass23_org_slug
  protocol                    = var.protocol
  create_rbac_groups          = true
  create_verify_bookmark_tile = true
  create_vault_bookmark_tile  = true
}
