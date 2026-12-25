variable "name" {
  description = "The app's name exactly as Technitium lists it, such as `Query Logs (Sqlite)` or `Split Horizon`. Changing it uninstalls this app and installs the new one, which needs `url`."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.name) != ""
    error_message = "name must not be empty."
  }
}

variable "url" {
  description = "The `https://` URL of the app's zip file, such as one from the DNS App Store with its version in the name (`https://download.technitium.com/dns/apps/QueryLogsSqliteApp-v9.1.3.zip`). Changing it updates the app in place and keeps its config. `null` (the default) can only adopt an app that is already installed, which must then be imported; it cannot install one."
  type        = string
  default     = null

  validation {
    condition     = var.url == null || can(regex("^https://", var.url))
    error_message = "url must be an https:// URL."
  }
}

variable "config" {
  description = "The app's config as an object, which the module encodes as JSON and sets whole, replacing the app's own `dnsApp.config`; give every key the app reads, since some apps rewrite the file when one is missing. `null` (the default) leaves the config as the app ships it or as it was set elsewhere."
  type        = any
  default     = null
}
