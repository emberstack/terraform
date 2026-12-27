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
