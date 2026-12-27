output "config_path" {
  description = "Path of keepalived's configuration on the node."
  value       = local.config_path
}

output "snippet_path" {
  description = "Path of the uploaded configuration in the snippets storage."
  value       = local.snippet_path
}

output "virtual_ipaddresses" {
  description = "The floating addresses this member can hold."
  value       = var.virtual_ipaddresses
}
