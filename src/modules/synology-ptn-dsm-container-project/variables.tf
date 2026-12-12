variable "name" {
  description = "Project name, as compose accepts it: lowercase letters, digits, `-` and `_`, starting with a letter or digit. Changing it replaces the project."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9_-]*$", var.name))
    error_message = "name must be lowercase letters, digits, - and _, starting with a letter or digit."
  }
}

variable "path" {
  description = "The project folder, starting with its shared folder, such as `/docker/app`. The module creates it; its parent must exist. Changing it moves the folder and replaces the project."
  type        = string

  validation {
    condition     = can(regex("^/[^/]+(/[^/]+)+$", var.path))
    error_message = "path must be a folder inside a shared folder, such as /docker/app, without a trailing slash."
  }
}

variable "compose_file_name" {
  description = "Name of the compose file the module writes in `path`: one DSM recognises, `compose.yaml`, `compose.yml`, `docker-compose.yml` or `docker-compose.yaml`."
  type        = string
  default     = "docker-compose.yaml"

  validation {
    condition     = contains(["compose.yaml", "compose.yml", "docker-compose.yml", "docker-compose.yaml"], var.compose_file_name)
    error_message = "compose_file_name must be compose.yaml, compose.yml, docker-compose.yml or docker-compose.yaml."
  }
}

variable "compose_content" {
  description = "The compose file, verbatim, as UTF-8 text. It is stored in state; keep secrets out of it. A change rewrites the file and rebuilds the project in the same apply."
  type        = string

  validation {
    condition     = length(trimspace(var.compose_content)) > 0
    error_message = "compose_content must not be empty."
  }
}

variable "running" {
  description = "Whether the project runs. True builds and starts it after create and after every compose change; false creates it without a build and keeps it stopped. Null uses the provider's default."
  type        = bool
  default     = null
}

variable "rebuild_triggers" {
  description = "Extra values whose change rebuilds the project, such as a date to pull newer images under the same tags. The module adds the compose file's MD5 itself."
  type        = map(string)
  default     = {}
}

variable "deletion_protection" {
  description = "While true, Terraform refuses to delete the project folder, which also stops a destroy of the whole project at plan time. The project and its compose file have no protection of their own. Defaults to false."
  type        = bool
  default     = false
  nullable    = false
}
