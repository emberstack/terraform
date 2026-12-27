output "script_path" {
  description = "Path of the patch script on the node."
  value       = local.script_path
}

output "hook_path" {
  description = "Path of the apt hook that runs the script after every package change."
  value       = local.hook_path
}
