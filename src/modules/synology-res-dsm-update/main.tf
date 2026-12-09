resource "synology_dsm_update" "this" {
  auto_update     = var.auto_update
  schedule_days   = var.schedule_days
  schedule_hour   = var.schedule_hour
  schedule_minute = var.schedule_minute
}
