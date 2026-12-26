variable "description" {
  description = "The certificate's description in DSM, 1 to 64 characters and unique among its certificates."
  type        = string
  nullable    = false

  validation {
    condition     = length(var.description) >= 1 && length(var.description) <= 64
    error_message = "description must be 1 to 64 characters."
  }
}

variable "certificate_pem" {
  description = "The certificate, exactly one PEM block. New material is imported into the same DSM certificate."
  type        = string
  nullable    = false

  validation {
    condition     = length(regexall("-----BEGIN CERTIFICATE-----", var.certificate_pem)) == 1
    error_message = "certificate_pem must hold exactly one PEM certificate."
  }
}

variable "intermediate_pem" {
  description = "Intermediate certificates sent with the certificate, one or more PEM blocks. `null` sends none."
  type        = string
  default     = null

  validation {
    condition     = var.intermediate_pem == null || length(regexall("-----BEGIN CERTIFICATE-----", coalesce(var.intermediate_pem, "-"))) >= 1
    error_message = "intermediate_pem must hold at least one PEM certificate."
  }
}

variable "private_key" {
  description = "The certificate's private key in PEM, RSA or ECDSA, without a passphrase. Ephemeral: it is sent with an import and never stored. Required to create the certificate and whenever its material changes."
  type        = string
  default     = null
  sensitive   = true
  ephemeral   = true

  validation {
    condition     = var.private_key == null || can(regex("-----BEGIN (EC |RSA )?PRIVATE KEY-----", coalesce(var.private_key, "-")))
    error_message = "private_key must be an unencrypted PEM private key."
  }
}

variable "private_key_version" {
  description = "Version of `private_key`: a change imports the material again. `null` (the default) derives it from `certificate_pem` and `intermediate_pem`, so new material is imported by itself."
  type        = number
  default     = null
}

variable "is_default" {
  description = "Whether the certificate is DSM's default, the one a new service, such as a reverse proxy rule, starts on. True makes it the default; services DSM already has stay on their certificates. `null` (the default) leaves the default alone. DSM always has one default, so false on the certificate that is the default is refused unless another one becomes the default."
  type        = bool
  default     = null
}

variable "service_bindings" {
  description = "Services the certificate serves, keyed by a stable name. `subscriber` and `service` are as `synology_certificates` lists them, such as `smbftpd`/`ftpd` for FTPS or `system`/`default` for DSM's own web interface. Destroying a binding moves the service back to the certificate it had."
  type = map(object({
    subscriber = string
    service    = string
  }))
  default  = {}
  nullable = false

  validation {
    condition     = alltrue([for b in values(var.service_bindings) : length(b.subscriber) > 0 && length(b.service) > 0])
    error_message = "service_bindings entries need a non-empty subscriber and service."
  }

  validation {
    condition     = length(distinct([for b in values(var.service_bindings) : "${b.subscriber}/${b.service}"])) == length(var.service_bindings)
    error_message = "service_bindings must name each subscriber/service pair once: DSM serves a service from exactly one certificate."
  }
}

variable "deletion_protection" {
  description = "While true, the provider refuses to delete the certificate."
  type        = bool
  default     = true
  nullable    = false
}
