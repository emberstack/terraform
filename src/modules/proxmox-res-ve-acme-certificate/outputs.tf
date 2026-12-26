output "id" {
  description = "Terraform resource ID of the certificate."
  value       = proxmox_acme_certificate.this.id
}

output "certificate" {
  description = "The certificate in PEM."
  value       = proxmox_acme_certificate.this.certificate
}

output "fingerprint" {
  description = "The certificate's fingerprint."
  value       = proxmox_acme_certificate.this.fingerprint
}

output "issuer" {
  description = "The certificate's issuer."
  value       = proxmox_acme_certificate.this.issuer
}

output "subject_alternative_names" {
  description = "Names the certificate covers."
  value       = proxmox_acme_certificate.this.subject_alternative_names
}

output "not_after" {
  description = "When the certificate expires."
  value       = proxmox_acme_certificate.this.not_after
}
