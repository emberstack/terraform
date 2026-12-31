variable "path" {
  description = "Folder path, starting with its shared folder, such as `/docker/app`. Changing it renames or moves the folder with everything in it."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^/[^/]+(/[^/]+)+$", var.path))
    error_message = "path must start with its shared folder and name a folder inside it, such as /docker/app."
  }
}

variable "create_parents" {
  description = "Create missing parent folders, which Terraform then does not manage."
  type        = bool
  default     = false
  nullable    = false
}

variable "deletion_protection" {
  description = "While true, Terraform refuses to delete the folder, a destroy included."
  type        = bool
  default     = true
  nullable    = false
}

variable "force_destroy" {
  description = "With `deletion_protection` off, a destroy deletes the folder and everything in it, files Terraform does not manage included."
  type        = bool
  default     = false
  nullable    = false
}
