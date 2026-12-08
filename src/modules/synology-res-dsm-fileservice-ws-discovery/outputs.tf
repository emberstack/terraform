output "id" {
  description = "Resource ID of the WS-Discovery settings. DSM keeps one, so this is always `ws_discovery`."
  value       = synology_fileservice_ws_discovery.this.id
}

output "settings" {
  description = "Every WS-Discovery setting as read back from DSM, keyed by attribute name, the configured ones and those left unmanaged alike."
  value = {
    enabled = synology_fileservice_ws_discovery.this.enabled
  }
}
