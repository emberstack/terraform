variable "name" {
  description = "Shared folder name, such as `docker`: 1 to 32 characters, compared without case. Changing it is refused: replacing a shared folder would delete its data."
  type        = string
  nullable    = false

  validation {
    condition     = length(trimspace(var.name)) > 0 && length(var.name) <= 32
    error_message = "name must be 1 to 32 characters, DSM's limit for a shared folder name."
  }
}

variable "volume" {
  description = "Volume the shared folder lives on, such as `/volume1`. Changing it is refused: moving a shared folder is not supported."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^/volume[0-9]+$", var.volume))
    error_message = "volume must look like /volume1."
  }
}

variable "description" {
  description = "Description, up to 64 characters."
  type        = string
  default     = ""
  nullable    = false

  validation {
    condition     = length(var.description) <= 64
    error_message = "description must be 64 characters or fewer."
  }
}

variable "hidden" {
  description = "Hide the shared folder in My Network Places."
  type        = bool
  default     = false
  nullable    = false
}

variable "recycle_bin" {
  description = "Keep deleted files in the shared folder's recycle bin."
  type        = bool
  default     = true
  nullable    = false
}

variable "recycle_bin_admin_only" {
  description = "Let only administrators open the recycle bin."
  type        = bool
  default     = false
  nullable    = false
}

variable "deletion_protection" {
  description = "While true, Terraform refuses to delete the shared folder and everything in it, a destroy included. Set it to false and apply before deleting one."
  type        = bool
  default     = true
  nullable    = false
}

variable "hide_unreadable" {
  description = "Hide subfolders and files from users who cannot read them. Null leaves DSM's value as it is."
  type        = bool
  default     = null
}

variable "copy_on_write" {
  description = "Data checksums for advanced integrity, with copy-on-write; needs a btrfs volume. DSM turns it on for new shared folders, and changing it on an existing one rewrites the folder in the background. Null leaves DSM's value as it is."
  type        = bool
  default     = null
}

variable "compression" {
  description = "File compression; needs a btrfs volume and `copy_on_write`. Null leaves DSM's value as it is."
  type        = bool
  default     = null

  validation {
    condition     = var.compression != true || var.copy_on_write != false
    error_message = "compression needs copy_on_write."
  }
}

variable "quota_mb" {
  description = "Quota in MB (1 GB = 1024 MB), on a btrfs volume; 0 removes the quota. Null leaves DSM's value as it is."
  type        = number
  default     = null

  validation {
    condition     = var.quota_mb == null || (var.quota_mb == floor(coalesce(var.quota_mb, 0)) && coalesce(var.quota_mb, 0) >= 0)
    error_message = "quota_mb must be a whole number of MB, 0 or more."
  }
}

variable "update_timeout" {
  description = "How long an update waits for DSM to finish a copy-on-write, compression or quota change in the background, such as `30m`. Null keeps the provider's default of 10 minutes."
  type        = string
  default     = null
}
