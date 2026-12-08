output "id" {
  description = "Resource ID of the scrubbing schedule. DSM keeps one, so this is always `scrubbing`."
  value       = synology_storage_scrubbing_schedule.this.id
}

output "enabled" {
  description = "Whether DSM scrubs on the schedule, as read back from DSM."
  value       = synology_storage_scrubbing_schedule.this.enabled
}

output "interval_months" {
  description = "Months between runs, as read back from DSM; null while DSM has never had a schedule."
  value       = synology_storage_scrubbing_schedule.this.interval_months
}

output "spaces" {
  description = "Storage spaces scrubbed on the schedule, in run order."
  value       = synology_storage_scrubbing_schedule.this.spaces
}

output "next_run" {
  description = "The next run DSM plans, as an RFC 3339 time; null when none is planned."
  value       = synology_storage_scrubbing_schedule.this.next_run
}

output "available_spaces" {
  description = "Storage spaces DSM can scrub on a schedule, each with its `space_path` and the volumes on it."
  value       = synology_storage_scrubbing_schedule.this.available_spaces
}
