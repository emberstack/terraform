output "id" {
  description = "Resource ID of the Auto Block settings. DSM keeps one, so this is always `autoblock`."
  value       = synology_security_autoblock.this.id
}

output "enabled" {
  description = "Whether Auto Block is on, as read back from DSM."
  value       = synology_security_autoblock.this.enabled
}

output "attempts" {
  description = "Failed sign-ins that block an address, as read back from DSM; DSM's default while Auto Block is off."
  value       = synology_security_autoblock.this.attempts
}

output "within_minutes" {
  description = "The window for `attempts`, in minutes, as read back from DSM."
  value       = synology_security_autoblock.this.within_minutes
}

output "expire_days" {
  description = "Days a block lasts, as read back from DSM; 0 means until removed."
  value       = synology_security_autoblock.this.expire_days
}
