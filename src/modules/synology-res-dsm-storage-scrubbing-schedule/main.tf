resource "synology_storage_scrubbing_schedule" "this" {
  enabled         = var.enabled
  interval_months = var.interval_months
  start_time      = var.start_time
  limit_run_time  = var.limit_run_time
  run_window      = var.run_window
  spaces          = var.spaces
}
