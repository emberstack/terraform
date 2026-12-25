output "name" {
  description = "The TSIG key's name."
  value       = technitium_tsig_key.this.key_name
}

output "algorithm" {
  description = "The TSIG key's HMAC algorithm."
  value       = technitium_tsig_key.this.algorithm
}

output "shared_secret" {
  description = "The base64-encoded shared secret."
  value       = technitium_tsig_key.this.shared_secret
  sensitive   = true
}
