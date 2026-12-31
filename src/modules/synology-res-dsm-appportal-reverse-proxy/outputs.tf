output "id" {
  description = "DSM's UUID for the rule. It is also the rule's service name among a certificate's services, under subscriber `ReverseProxy`."
  value       = synology_appportal_reverse_proxy.this.id
}

output "description" {
  description = "The rule's name in DSM."
  value       = synology_appportal_reverse_proxy.this.description
}

output "source" {
  description = "Where DSM answers: `protocol`, `hostname` (null for every host) and `port`."
  value       = synology_appportal_reverse_proxy.this.source
}

output "destination" {
  description = "Where DSM forwards requests: `protocol`, `hostname` and `port`."
  value       = synology_appportal_reverse_proxy.this.destination
}
