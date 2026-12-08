output "id" {
  description = "Resource ID of the NTP service settings. DSM keeps one, so this is always `time_server`."
  value       = synology_time_server.this.id
}

output "enabled" {
  description = "Whether DSM serves time to other devices over NTP, as read back from DSM."
  value       = synology_time_server.this.enabled
}
