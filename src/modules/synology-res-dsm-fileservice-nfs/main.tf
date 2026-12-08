resource "synology_fileservice_nfs" "this" {
  enabled      = var.enabled
  max_protocol = var.max_protocol
}
