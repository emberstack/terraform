# =============================================================================
# SYNOLOGY DSM — SHARED FOLDER PERMISSIONS
# =============================================================================
# The complete set of explicit local-user and local-group permissions on one
# shared folder (Control Panel > Shared Folder > Edit > Permissions). It is
# authoritative: a permission the folder has that is not listed here is
# removed, so one module per shared folder holds every principal's entry.
# Creating refuses to remove or lower a permission the folder already has;
# import those to review them first. DSM gives administrators read-write on a
# new shared folder, so list them or that permission goes.
# =============================================================================

resource "synology_share_permissions" "this" {
  share  = var.share
  users  = var.users
  groups = var.groups
}
