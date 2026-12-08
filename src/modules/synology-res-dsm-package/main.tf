resource "synology_package" "this" {
  name                = var.name
  volume              = var.volume
  running             = var.running
  deletion_protection = var.deletion_protection
}
