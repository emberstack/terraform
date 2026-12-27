variable "id" {
  description = "Storage ID, the name volumes refer to, such as `snippets` in `snippets:snippets/user-data.yaml`."
  type        = string
  nullable    = false
}

variable "path" {
  description = "Absolute path of the directory on each node, such as `/var/lib/snippets`. Keep it apart from other storages' directories."
  type        = string
  nullable    = false

  validation {
    condition     = startswith(var.path, "/")
    error_message = "path must be absolute."
  }
}

variable "content" {
  description = "Content types the storage accepts: `backup`, `images`, `import`, `iso`, `rootdir`, `snippets` or `vztmpl`."
  type        = set(string)
  nullable    = false

  validation {
    condition     = length(var.content) >= 1
    error_message = "content must have at least one entry."
  }

  validation {
    condition     = alltrue([for c in var.content : contains(["backup", "images", "import", "iso", "rootdir", "snippets", "vztmpl"], c)])
    error_message = "content entries must be backup, images, import, iso, rootdir, snippets or vztmpl."
  }
}

variable "nodes" {
  description = "Nodes the storage is available on. `null` makes it available on every node, including nodes that join later."
  type        = set(string)
  default     = null
}

# Defaults to false, as Proxmox VE does: the provider's own default is true,
# which would mark every plain local directory as shared.
variable "shared" {
  description = "Declare the directory the same on every node, such as a mounted network share, so guests migrate without copying their disks. It shares nothing by itself: a directory on each node's own disk must stay `false`, or Proxmox VE assumes a file on one node is on all of them."
  type        = bool
  default     = false
  nullable    = false
}

variable "disable" {
  description = "Disable the storage without removing it."
  type        = bool
  default     = false
  nullable    = false
}

variable "create_base_path" {
  description = "Create the directory on a node where it is missing."
  type        = bool
  default     = true
  nullable    = false
}

variable "create_subdirs" {
  description = "Populate the directory with a subdirectory per content type, such as `snippets/`."
  type        = bool
  default     = true
  nullable    = false
}

variable "preallocation" {
  description = "Preallocation mode for raw and qcow2 images on the storage. `null` leaves it unmanaged."
  type        = string
  default     = null
}

variable "backups" {
  description = <<-EOT
    Retention for backups kept on the storage, when `content` includes `backup`.
    `null` leaves it unmanaged.

    - `keep_all` — keep every backup; excludes the other `keep_*` settings.
    - `keep_last`, `keep_hourly`, `keep_daily`, `keep_weekly`, `keep_monthly`, `keep_yearly` — how many to keep per period.
    - `max_protected_backups` — protected backups allowed per guest; `-1` for unlimited.
  EOT
  type = object({
    keep_all              = optional(bool)
    keep_last             = optional(number)
    keep_hourly           = optional(number)
    keep_daily            = optional(number)
    keep_weekly           = optional(number)
    keep_monthly          = optional(number)
    keep_yearly           = optional(number)
    max_protected_backups = optional(number)
  })
  default = null

  validation {
    condition = !try(coalesce(var.backups.keep_all, false), false) || alltrue([
      for k in ["keep_last", "keep_hourly", "keep_daily", "keep_weekly", "keep_monthly", "keep_yearly"] :
      try(var.backups[k], null) == null
    ])
    error_message = "backups.keep_all excludes the other keep_* settings."
  }
}
