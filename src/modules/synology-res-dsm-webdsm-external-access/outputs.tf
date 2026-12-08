output "id" {
  description = "Resource ID of the external access settings. DSM keeps one, so this is always `dsm_external_access`."
  value       = synology_webdsm_external_access.this.id
}

output "hostname" {
  description = "Host name or IP address in the links DSM generates, as read back from DSM; empty when none is set."
  value       = synology_webdsm_external_access.this.hostname
}

output "http_port" {
  description = "HTTP port in the links DSM generates, as read back from DSM; 0 when none is set."
  value       = synology_webdsm_external_access.this.http_port
}

output "https_port" {
  description = "HTTPS port in the links DSM generates, as read back from DSM; 0 when none is set."
  value       = synology_webdsm_external_access.this.https_port
}
