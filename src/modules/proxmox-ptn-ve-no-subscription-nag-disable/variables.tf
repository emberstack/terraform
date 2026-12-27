variable "node_name" {
  description = "Node whose web interface is patched, such as `pve1`."
  type        = string
  nullable    = false
}

variable "snippets_storage" {
  description = "Directory storage that holds the script, accepting `snippets` on this node: its ID and its path, such as the `id` and `path` outputs of `proxmox-res-ve-storage-directory`."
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
  description = "File name of the patch script in the snippets storage, such as `no-subscription-nag-disable.sh`. Renaming it uploads a new snippet and rewrites the apt hook to run it from there."
  type        = string
  default     = "no-subscription-nag-disable.sh"
  nullable    = false

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9._-]*$", var.snippet_file_name))
    error_message = "snippet_file_name must be a plain file name of letters, digits, dots, underscores and hyphens."
  }
}

variable "ssh" {
  description = <<-EOT
    Root's SSH login on the node, for writing the apt hook and running the
    script. Ephemeral: never stored in plan or state.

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
