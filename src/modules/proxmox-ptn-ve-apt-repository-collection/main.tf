# =============================================================================
# PROXMOX VE APT REPOSITORY COLLECTION
# =============================================================================
# One node's package repositories. Proxmox VE keeps them in each node's own
# /etc/apt/sources.list.d, not in the cluster's shared configuration, so every
# node needs its own instance.
#
# The API cannot remove a repository, and the provider's delete only forgets
# it: dropping an entry from the inputs leaves it on the node as it is.
# Disable it first, then remove it.
# =============================================================================

# -----------------------------------------------------------------------------
# Standard repositories
# -----------------------------------------------------------------------------
# Adding a standard repository that is already configured only re-enables it
# if it was off, and the enabled state below is set right after, wherever
# Proxmox VE keeps the entry. So one the installer set up, such as
# `enterprise`, can be listed in order to disable it.

resource "proxmox_apt_standard_repository" "this" {
  for_each = var.standard_repositories

  node   = var.node_name
  handle = each.key
}

resource "proxmox_apt_repository" "standard" {
  for_each = var.standard_repositories

  node      = var.node_name
  file_path = proxmox_apt_standard_repository.this[each.key].file_path
  index     = proxmox_apt_standard_repository.this[each.key].index
  enabled   = each.value.enabled
}

# -----------------------------------------------------------------------------
# Other repositories
# -----------------------------------------------------------------------------
# Entries addressed by file and index, for repositories the provider cannot
# resolve by handle: as of 0.127 it knows Ceph releases up to Squid, while
# Proxmox VE 9.3 installs Ceph Tentacle.

resource "proxmox_apt_repository" "this" {
  for_each = var.repositories

  node      = var.node_name
  file_path = each.value.file_path
  index     = each.value.index
  enabled   = each.value.enabled
}
