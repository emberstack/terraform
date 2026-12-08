output "id" {
  description = "Resource ID of the power recovery settings. DSM keeps one, so this is always `power_recovery`."
  value       = synology_power_recovery.this.id
}

output "restore_power" {
  description = "Whether DSM starts again by itself after a power failure, as read back from DSM."
  value       = synology_power_recovery.this.restore_power
}
