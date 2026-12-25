output "id" {
  description = "DSM's id for the certificate (six characters). It stays the same when new material is imported; bind services to it with synology_certificate_service_binding."
  value       = synology_certificate.this.id
}

output "common_name" {
  description = "The subject's common name, as DSM lists it."
  value       = synology_certificate.this.common_name
}

output "subject_alternative_names" {
  description = "The subject alternative names, as DSM lists them."
  value       = synology_certificate.this.subject_alternative_names
}

output "not_after" {
  description = "End of validity (RFC 3339)."
  value       = synology_certificate.this.not_after
}

output "service_bindings" {
  description = "The services bound to the certificate, keyed as in `service_bindings`: each one's `<subscriber>/<service>` id and its name as DSM shows it."
  value = {
    for k, b in synology_certificate_service_binding.this : k => {
      id           = b.id
      display_name = b.display_name
    }
  }
}

output "is_default" {
  description = "Whether this is DSM's default certificate."
  value       = synology_certificate.this.is_default
}
