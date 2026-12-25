variable "cluster_domain" {
  description = "Fully qualified domain name identifying the cluster, such as `dns.example.com`, without a trailing dot. It becomes a zone the cluster serves and cannot be changed after initialization."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\\.)+[a-z][a-z0-9-]{0,61}[a-z0-9]$", var.cluster_domain)) && length(var.cluster_domain) <= 253
    error_message = "cluster_domain must be a lowercase fully qualified domain name without a trailing dot."
  }
}

variable "primary_node_ip_addresses" {
  description = "IP addresses of the Primary node (the provider's server) that every Secondary node can reach."
  type        = list(string)
  nullable    = false

  validation {
    condition     = length(var.primary_node_ip_addresses) > 0
    error_message = "primary_node_ip_addresses must list at least one address."
  }

  validation {
    condition     = alltrue([for ip in var.primary_node_ip_addresses : can(cidrhost("${ip}/${strcontains(ip, ":") ? 128 : 32}", 0))])
    error_message = "primary_node_ip_addresses must be IPv4 or IPv6 addresses, without prefix lengths."
  }
}
