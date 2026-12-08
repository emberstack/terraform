resource "synology_time" "this" {
  ntp_server = var.ntp_server
  timezone   = var.timezone
}
