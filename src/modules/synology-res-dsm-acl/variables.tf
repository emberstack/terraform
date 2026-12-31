variable "path" {
  description = "Folder or file, as a path starting with its shared folder, such as `/media/films`, or the `path` output of `synology-res-dsm-filestation-folder`."
  type        = string
  nullable    = false

  validation {
    condition     = startswith(var.path, "/")
    error_message = "path must start with /, then its shared folder."
  }
}

variable "inherit_parent" {
  description = "Inherit the parent folder's entries as well as the explicit ones. False confines the path to exactly `entries`. Null leaves the path's inheritance as DSM has it."
  type        = bool
  default     = null
}

variable "entries" {
  description = <<-EOT
    Explicit entries, at most 200; empty leaves only what the path inherits.

    - `principal_type` — `user`, `group`, `owner` (the file's owner) or `everyone`.
    - `principal` — local user or group name, for `user` and `group` only.
    - `type` — `allow` or `deny`.
    - `permissions` — by DSM's names: `read_data`, `write_data`, `exe_file`,
      `append_data`, `delete`, `delete_sub`, `read_attr`, `write_attr`,
      `read_ext_attr`, `write_ext_attr`, `read_perm`, `change_perm`,
      `take_ownership`.
    - `applies_to` — `this_folder`, `child_folders`, `child_files`; all three
      when null.
    - `no_propagate` — apply to direct children only. Always true for an
      entry that applies to `this_folder` alone, as DSM stores it.
  EOT
  type = list(object({
    principal_type = string
    principal      = optional(string)
    type           = string
    permissions    = set(string)
    applies_to     = optional(set(string))
    no_propagate   = optional(bool)
  }))
  nullable = false

  validation {
    condition     = length(var.entries) <= 200
    error_message = "entries can hold at most 200 entries."
  }

  validation {
    condition = alltrue([for entry in var.entries :
      contains(["user", "group", "owner", "everyone"], entry.principal_type) &&
      contains(["allow", "deny"], entry.type) &&
      (contains(["user", "group"], entry.principal_type) == (entry.principal != null))
    ])
    error_message = "Each entry needs principal_type user, group, owner or everyone, type allow or deny, and a principal exactly when principal_type is user or group."
  }

  validation {
    condition = alltrue([for entry in var.entries : length(entry.permissions) > 0 && alltrue([for permission in entry.permissions : contains([
      "read_data", "write_data", "exe_file", "append_data", "delete", "delete_sub", "read_attr",
      "write_attr", "read_ext_attr", "write_ext_attr", "read_perm", "change_perm", "take_ownership",
    ], permission)])])
    error_message = "Each entry needs at least one permission, each one of DSM's names."
  }

  validation {
    condition     = alltrue([for entry in var.entries : entry.applies_to == null || alltrue([for target in coalesce(entry.applies_to, []) : contains(["this_folder", "child_folders", "child_files"], target)])])
    error_message = "applies_to values must be this_folder, child_folders or child_files."
  }
}
