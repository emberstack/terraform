# =============================================================================
# PROXMOX VE ACME ACCOUNT (proxmox_acme_account)
# =============================================================================
# A cluster-wide account with an ACME CA, which nodes name when they order
# certificates. Only root@pam can register one; an API token is refused.
#
# Proxmox VE can change only an account's contact, so a change to `name`,
# `directory`, `tos` or the EAB pair replaces it, and deleting an account
# deactivates it at the CA, which cannot be undone. Importing an existing
# account needs inputs that match it exactly.
# =============================================================================

resource "proxmox_acme_account" "this" {
  name         = var.name
  contact      = var.contact
  directory    = var.directory
  tos          = var.tos
  eab_kid      = var.eab_kid
  eab_hmac_key = var.eab_hmac_key
}
