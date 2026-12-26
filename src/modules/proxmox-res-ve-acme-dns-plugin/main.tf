# =============================================================================
# PROXMOX VE ACME DNS PLUGIN (proxmox_acme_dns_plugin)
# =============================================================================
# A cluster-wide DNS-01 challenge plugin. Proxmox VE keeps it in the root-only
# /etc/pve/priv/acme/plugins.cfg, replicated to every node, and nodes name it
# in their ACME domains.
#
# The credentials go through the provider's write-only `data_wo`, so they
# never reach plan or state; Proxmox VE only receives them again when
# `data_version` changes.
# =============================================================================

resource "proxmox_acme_dns_plugin" "this" {
  plugin           = var.plugin
  api              = var.api
  data_wo          = var.data
  data_wo_version  = var.data_version
  validation_delay = var.validation_delay
  disable          = var.disable
}
