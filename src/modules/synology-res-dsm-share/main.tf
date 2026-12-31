# =============================================================================
# SYNOLOGY DSM — SHARED FOLDER
# =============================================================================
# A shared folder on a volume (Control Panel > Shared Folder). Who may use it,
# and over which protocol, is managed apart from it. The provider refuses to
# rename a shared folder or move it to another volume, since either would
# replace it and delete its data, and deletion_protection keeps a destroy from
# deleting it too. Settings the provider does not manage, such as encryption,
# WORM and snapshots, stay as DSM has them.
# =============================================================================

resource "synology_share" "this" {
  name                   = var.name
  volume                 = var.volume
  description            = var.description
  hidden                 = var.hidden
  recycle_bin            = var.recycle_bin
  recycle_bin_admin_only = var.recycle_bin_admin_only
  deletion_protection    = var.deletion_protection

  # Managed only when set: null keeps DSM's value.
  hide_unreadable = var.hide_unreadable
  copy_on_write   = var.copy_on_write
  compression     = var.compression
  quota_mb        = var.quota_mb

  dynamic "timeouts" {
    for_each = var.update_timeout == null ? [] : [var.update_timeout]

    content {
      update = timeouts.value
    }
  }
}
