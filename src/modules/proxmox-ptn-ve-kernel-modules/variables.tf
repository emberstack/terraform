variable "node_name" {
  description = "Node that loads the modules, such as `pve1`."
  type        = string
  nullable    = false
}

variable "modules" {
  description = "Kernel modules to load, by name, such as `[\"overlay\", \"nf_conntrack\"]`. Built-in modules are accepted. Options go in /etc/modprobe.d, not here."
  type        = list(string)
  nullable    = false

  validation {
    condition     = length(var.modules) > 0 && alltrue([for module in var.modules : can(regex("^[A-Za-z0-9_-]+$", module))])
    error_message = "modules needs at least one name, each of letters, digits, underscores and hyphens."
  }

  validation {
    condition     = length(distinct(var.modules)) == length(var.modules)
    error_message = "modules must not repeat a name."
  }
}

variable "snippets_storage" {
  description = "Directory storage that holds the module list, accepting `snippets` on this node: its ID and its path, such as the `id` and `path` outputs of `proxmox-res-ve-storage-directory`."
  type = object({
    id   = string
    path = string
  })
  nullable = false

  validation {
    condition     = startswith(var.snippets_storage.path, "/")
    error_message = "snippets_storage.path must be absolute."
  }
}

variable "snippet_file_name" {
  description = "File name of the module list in the snippets storage, such as `kernel-modules.conf`. Renaming it uploads a new snippet and installs the list again."
  type        = string
  default     = "kernel-modules.conf"
  nullable    = false

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9._-]*$", var.snippet_file_name))
    error_message = "snippet_file_name must be a plain file name of letters, digits, dots, underscores and hyphens."
  }
}

variable "config_file_name" {
  description = "File name of the list in /etc/modules-load.d, ending in `.conf`, which is all systemd reads there. Give each instance on a node its own. Renaming it leaves the old file behind, still loading its modules."
  type        = string
  default     = "kernel-modules.conf"
  nullable    = false

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9._-]*\\.conf$", var.config_file_name))
    error_message = "config_file_name must be a plain file name ending in .conf."
  }
}

variable "ssh" {
  description = <<-EOT
    Root's SSH login on the node, for loading the modules and writing the
    file in /etc/modules-load.d. Ephemeral: never stored in plan or state.

    - `host` — the node's address, such as `pve1.example.com`.
    - `port` — SSH port; 22 by default.
    - `password` or `private_key` — root's credential; set exactly one.
  EOT
  type = object({
    host        = string
    port        = optional(number, 22)
    password    = optional(string)
    private_key = optional(string)
  })
  nullable  = false
  sensitive = true
  ephemeral = true

  validation {
    condition     = (var.ssh.password == null) != (var.ssh.private_key == null)
    error_message = "ssh needs exactly one of password and private_key."
  }
}
