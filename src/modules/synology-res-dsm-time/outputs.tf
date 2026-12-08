output "id" {
  description = "Resource ID of the time settings. DSM keeps one, so this is always `time`."
  value       = synology_time.this.id
}

output "ntp_server" {
  description = "The NTP server DSM sets its clock from, as read back from DSM."
  value       = synology_time.this.ntp_server
}

output "timezone" {
  description = "DSM's time zone name, as read back from DSM."
  value       = synology_time.this.timezone
}
