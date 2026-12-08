variable "name" {
  description = "The package's id in Package Center, such as `PDFViewer`, as the `synology_packages` and `synology_package_catalog` data sources list it. Changing it replaces the package."
  type        = string

  validation {
    condition     = length(var.name) > 0 && !can(regex("[[:space:]]", var.name))
    error_message = "name must be a Package Center id: not empty and without whitespace."
  }
}

variable "volume" {
  description = "The volume to install the package on, such as `/volume1`. Null uses DSM's only volume for packages; set it when there are several. DSM cannot move an installed package, so a change is refused."
  type        = string
  default     = null

  validation {
    condition     = var.volume == null ? true : can(regex("^/volume[0-9]+$", var.volume))
    error_message = "volume must be a DSM volume path such as /volume1, or null."
  }
}

variable "running" {
  description = "Whether the package runs. Null starts it once installed and leaves its run state unmanaged afterwards. Only packages DSM can start and stop (`startable`) take it."
  type        = bool
  default     = null
}

variable "deletion_protection" {
  description = "While true, Terraform refuses to uninstall the package, which can delete its data. Null keeps the provider's default, true; an imported package is protected."
  type        = bool
  default     = null
}
