resource "synology_package_settings" "this" {
  auto_update       = var.auto_update
  notify_on_desktop = var.notify_on_desktop
}
