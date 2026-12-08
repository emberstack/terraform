resource "synology_webdsm_external_access" "this" {
  hostname   = var.hostname
  http_port  = var.http_port
  https_port = var.https_port
}
