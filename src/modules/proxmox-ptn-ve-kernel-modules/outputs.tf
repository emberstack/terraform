output "modules" {
  description = "The modules loaded on the node."
  value       = var.modules
}

output "config_path" {
  description = "Path of the list in /etc/modules-load.d on the node."
  value       = local.config_path
}

output "snippet_path" {
  description = "Path of the uploaded list in the snippets storage."
  value       = local.snippet_path
}
