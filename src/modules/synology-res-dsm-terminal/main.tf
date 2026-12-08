resource "synology_terminal" "this" {
  ssh_enabled        = var.ssh_enabled
  ssh_port           = var.ssh_port
  telnet_enabled     = var.telnet_enabled
  ssh_ciphers        = var.ssh_ciphers
  ssh_kex_algorithms = var.ssh_kex_algorithms
  ssh_macs           = var.ssh_macs
}
