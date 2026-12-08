output "id" {
  description = "Resource ID of the terminal settings. DSM keeps one, so this is always `terminal`."
  value       = synology_terminal.this.id
}

output "ssh_enabled" {
  description = "Whether the SSH service runs, as read back from DSM."
  value       = synology_terminal.this.ssh_enabled
}

output "ssh_port" {
  description = "The port sshd listens on, as read back from DSM."
  value       = synology_terminal.this.ssh_port
}

output "telnet_enabled" {
  description = "Whether the Telnet service runs, as read back from DSM."
  value       = synology_terminal.this.telnet_enabled
}
