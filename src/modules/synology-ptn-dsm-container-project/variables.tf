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

variable "files" {
  description = "Plain files the module writes in `path` before the project builds, keyed by file name, such as `Dockerfile` for a service's `build`. Each value is the file's content as UTF-8 text, stored in state; keep secrets in `secret_files`. A change rewrites the file and rebuilds the project in the same apply, but Container Manager builds an image only when its tag is missing: tag a built image with a hash of its build files so a change builds it again."
  type        = map(string)
  default     = {}
  nullable    = false

  validation {
    condition     = alltrue([for name in keys(var.files) : can(regex("^[A-Za-z0-9._-]+$", name)) && !contains([".", "..", var.compose_file_name], name) && !contains(keys(var.secret_files), name)])
    error_message = "files keys must be plain file names (letters, digits, ., _ and -), other than . or .., the compose file's name and the names in secret_files."
  }
}

variable "secret_files" {
  description = "Files with secrets the module writes in `path` before the project builds, keyed by file name, such as `app.env` for a service's `env_file`. Each value is the file's version: the content in `secret_file_contents` is written on create and again only when the version changes, which also rebuilds the project."
  type        = map(number)
  default     = {}
  nullable    = false

  validation {
    condition     = alltrue([for name in keys(var.secret_files) : can(regex("^[A-Za-z0-9._-]+$", name)) && !contains([".", "..", var.compose_file_name], name)])
    error_message = "secret_files keys must be plain file names (letters, digits, ., _ and -), other than . or .. and the compose file's name."
  }
}

variable "secret_file_contents" {
  description = "Content of each file in `secret_files`, keyed the same way. Ephemeral: it goes to DSM write-only and never reaches plan or state."
  type        = map(string)
  default     = {}
  nullable    = false
  sensitive   = true
  ephemeral   = true

  validation {
    condition     = alltrue([for name in keys(var.secret_files) : contains(keys(var.secret_file_contents), name)])
    error_message = "secret_file_contents must hold content for every file in secret_files."
  }
}

variable "running" {
  description = "Whether the project runs. True builds and starts it after create and after every compose change; false creates it without a build and keeps it stopped. Null uses the provider's default."
  type        = bool
  default     = null
}

variable "rebuild_triggers" {
  description = "Extra values whose change rebuilds the project, such as a date to pull newer images under the same tags. The module adds the MD5s of the compose file and of `files` itself."
  type        = map(string)
  default     = {}
}

variable "deletion_protection" {
  description = "While true, Terraform refuses to delete the project folder, which also stops a destroy of the whole project at plan time. The project and its compose file have no protection of their own. Defaults to false."
  type        = bool
  default     = false
  nullable    = false
}
