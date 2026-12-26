# =============================================================================
# PROXMOX VE ACME CERTIFICATE (proxmox_acme_certificate)
# =============================================================================
# One node's ACME certificate: its ACME domains and account in the node's
# configuration, and the certificate ordered for them, which replaces the web
# interface's certificate (pveproxy restarts). Proxmox VE renews it on the node
# by itself before it expires.
#
# Each node orders its own certificate with its own key. A name shared by
# every node, such as a cluster address behind a load balancer, goes on each
# node's certificate; mind the CA's duplicate-certificate limit when several
# nodes order the very same set of names.
# =============================================================================

resource "proxmox_acme_certificate" "this" {
  node_name = var.node_name
  account   = var.account
  domains   = var.domains
  force     = var.force
}
