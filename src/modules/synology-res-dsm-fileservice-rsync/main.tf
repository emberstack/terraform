resource "synology_fileservice_rsync" "this" {
  accounts_enabled = var.accounts_enabled
  enabled          = var.enabled
}
