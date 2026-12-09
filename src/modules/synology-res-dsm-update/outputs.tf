output "id" {
  description = "Resource ID of the DSM update settings. DSM keeps one, so this is always `dsm_update`."
  value       = synology_dsm_update.this.id
}

output "auto_update" {
  description = "DSM's update policy as read back from DSM: `important`, `latest` or `notify`."
  value       = synology_dsm_update.this.auto_update
}

output "schedule" {
  description = "When DSM installs updates, as read back from DSM: `days` (0 is Sunday), `hour` and `minute`, in DSM's time zone."
  value = {
    days   = synology_dsm_update.this.schedule_days
    hour   = synology_dsm_update.this.schedule_hour
    minute = synology_dsm_update.this.schedule_minute
  }
}
