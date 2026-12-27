# =============================================================================
# PROXMOX VE DIRECTORY STORAGE (proxmox_storage_directory)
# =============================================================================
# A storage backed by a directory on each node. Its definition is cluster-wide,
# in /etc/pve/storage.cfg, but every node it is available on keeps its own
# copy of the directory and of the files in it.
# =============================================================================

resource "proxmox_storage_directory" "this" {
  id               = var.id
  path             = var.path
  content          = var.content
  nodes            = var.nodes
  shared           = var.shared
  disable          = var.disable
  create_base_path = var.create_base_path
  create_subdirs   = var.create_subdirs
  preallocation    = var.preallocation

  dynamic "backups" {
    for_each = var.backups == null ? [] : [var.backups]

    content {
      keep_all              = backups.value.keep_all
      keep_last             = backups.value.keep_last
      keep_hourly           = backups.value.keep_hourly
      keep_daily            = backups.value.keep_daily
      keep_weekly           = backups.value.keep_weekly
      keep_monthly          = backups.value.keep_monthly
      keep_yearly           = backups.value.keep_yearly
      max_protected_backups = backups.value.max_protected_backups
    }
  }
}
