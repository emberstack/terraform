variable "node_name" {
  description = "Name of the Proxmox VE node whose package repositories are managed."
  type        = string
  nullable    = false
}

variable "standard_repositories" {
  description = "Proxmox VE standard repositories, keyed by handle, such as `enterprise`, `no-subscription` or `ceph-squid-no-subscription`. Each is added to the node when missing, then enabled or disabled where Proxmox VE keeps it. Removing a key leaves the repository on the node as it is."
  type = map(object({
    enabled = optional(bool, true)
  }))
  default  = {}
  nullable = false

  validation {
    condition     = alltrue([for handle in keys(var.standard_repositories) : can(regex("^(ceph-[a-z]+-)?(enterprise|no-subscription|test)$", handle))])
    error_message = "standard_repositories keys must be Proxmox VE standard repository handles: enterprise, no-subscription or test, optionally prefixed with ceph-<release>-."
  }
}

variable "repositories" {
  description = "Repository entries already on the node to enable or disable, keyed by a stable name and located by their source list file and their index in it, such as the first entry of `/etc/apt/sources.list.d/ceph.sources`. For entries the provider cannot address by handle. Removing a key leaves the entry as it is."
  type = map(object({
    file_path = string
    index     = number
    enabled   = bool
  }))
  default  = {}
  nullable = false

  validation {
    condition     = alltrue([for repository in values(var.repositories) : startswith(repository.file_path, "/")])
    error_message = "repositories file_path must be an absolute path."
  }

  validation {
    condition     = alltrue([for repository in values(var.repositories) : repository.index >= 0 && floor(repository.index) == repository.index])
    error_message = "repositories index must be a whole number, 0 or more."
  }

  validation {
    condition     = length(distinct([for repository in values(var.repositories) : "${repository.file_path}#${repository.index}"])) == length(var.repositories)
    error_message = "repositories must not point two keys at the same file and index."
  }
}
