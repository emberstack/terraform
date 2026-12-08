resource "synology_fileservice_afp" "this" {
  apply_default_umask = var.apply_default_umask
  enabled             = var.enabled
  quick_disconnect    = var.quick_disconnect
}
