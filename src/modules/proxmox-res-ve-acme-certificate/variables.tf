variable "node_name" {
  description = "Node the certificate is ordered for and installed on, such as `pve1`."
  type        = string
  nullable    = false
}

variable "account" {
  description = "Name of the cluster's ACME account to order with, such as the `name` output of `proxmox-res-ve-acme-account`. The account must already exist."
  type        = string
  nullable    = false
}

variable "domains" {
  description = <<-EOT
    Names on the certificate, in order; the first becomes its subject. Each
    becomes one of the node's ACME domains.

    - `domain` — a DNS name, such as `pve1.example.com`. No wildcards: Proxmox VE rejects them.
    - `plugin` — DNS plugin that answers the DNS-01 challenge; `null` uses the standalone HTTP-01 plugin.
    - `alias` — name whose DNS records answer the challenge instead, for a delegated `_acme-challenge`.
  EOT
  type = list(object({
    domain = string
    plugin = optional(string)
    alias  = optional(string)
  }))
  nullable = false

  validation {
    condition     = length(var.domains) >= 1
    error_message = "domains must have at least one entry."
  }

  validation {
    condition     = length(distinct([for d in var.domains : lower(d.domain)])) == length(var.domains)
    error_message = "domains must not repeat a name."
  }

  validation {
    condition     = alltrue([for d in var.domains : !startswith(d.domain, "*")])
    error_message = "domains must not be wildcards; Proxmox VE rejects them."
  }
}

variable "force" {
  description = "Order a new certificate even if the current one is not due for renewal. `null` leaves it unmanaged."
  type        = bool
  default     = null
}
