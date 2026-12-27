variable "node_name" {
  description = "Node that runs this member of the group, such as `pve1`."
  type        = string
  nullable    = false
}

variable "snippets_storage" {
  description = "Directory storage that holds the configuration, accepting `snippets` on this node: its ID and its path, such as the `id` and `path` outputs of `proxmox-res-ve-storage-directory`."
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
  description = "File name of the configuration in the snippets storage, such as `keepalived.conf`. Renaming it uploads a new snippet and installs it again, which reloads keepalived."
  type        = string
  default     = "keepalived.conf"
  nullable    = false

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9._-]*$", var.snippet_file_name))
    error_message = "snippet_file_name must be a plain file name of letters, digits, dots, underscores and hyphens."
  }
}

variable "interface" {
  description = "Interface that sends the VRRP adverts and carries the floating addresses, such as `vmbr0`."
  type        = string
  nullable    = false

  validation {
    condition     = length(trimspace(var.interface)) > 0
    error_message = "interface must not be empty."
  }
}

variable "virtual_router_id" {
  description = "VRRP router ID, the same on every member and unique among the VRRP groups on the network: 1 to 255."
  type        = number
  nullable    = false

  validation {
    condition     = var.virtual_router_id == floor(var.virtual_router_id) && var.virtual_router_id >= 1 && var.virtual_router_id <= 255
    error_message = "virtual_router_id must be a whole number from 1 to 255."
  }
}

variable "priority" {
  description = "This member's priority, 1 to 254, different on every member. With nopreempt it decides only which member takes the addresses when none holds them."
  type        = number
  nullable    = false

  validation {
    condition     = var.priority == floor(var.priority) && var.priority >= 1 && var.priority <= 254
    error_message = "priority must be a whole number from 1 to 254."
  }
}

variable "advert_int" {
  description = "Seconds between VRRP adverts; a member takes over after about three missed ones."
  type        = number
  default     = 1
  nullable    = false

  validation {
    condition     = var.advert_int > 0
    error_message = "advert_int must be greater than 0."
  }
}

variable "virtual_ipaddresses" {
  description = "Floating addresses in CIDR notation, such as `[\"192.0.2.10/32\"]`, the same on every member."
  type        = list(string)
  nullable    = false

  validation {
    condition     = length(var.virtual_ipaddresses) > 0 && alltrue([for address in var.virtual_ipaddresses : can(cidrhost(address, 0))])
    error_message = "virtual_ipaddresses needs at least one address, each in CIDR notation."
  }
}

variable "unicast_src_ip" {
  description = "This node's own address on `interface`, the source of its unicast adverts. Required with `unicast_peers`."
  type        = string
  default     = null

  validation {
    condition     = var.unicast_src_ip == null || can(cidrhost("${coalesce(var.unicast_src_ip, "0.0.0.0")}/32", 0))
    error_message = "unicast_src_ip must be an IPv4 address."
  }

  validation {
    condition     = length(var.unicast_peers) == 0 || var.unicast_src_ip != null
    error_message = "unicast_src_ip is required with unicast_peers."
  }
}

variable "unicast_peers" {
  description = "The other members' addresses, for unicast adverts. Empty sends multicast adverts instead."
  type        = list(string)
  default     = []
  nullable    = false

  validation {
    condition     = alltrue([for peer in var.unicast_peers : can(cidrhost("${peer}/32", 0))])
    error_message = "unicast_peers must be IPv4 addresses."
  }
}

variable "checks" {
  description = <<-EOT
    Health checks by name; this member leaves the group while any of them
    fails. Empty for none. The defaults suit a clustered node: `quorum` passes
    only in the quorate part of the cluster, so a node cut off from the others
    gives the addresses up, and `web` asks the local web interface. Without
    quorum anywhere no member holds the addresses. On a node outside a cluster
    drop `quorum`, which never passes there.

    - `command` — run as root, without a shell; give the program's full path,
      since keepalived refuses a script under a path a non-root user can
      write to.
    - `interval`, `timeout` — seconds between runs and before a run counts as
      failed.
    - `fall`, `rise` — failed or successful runs in a row before the state
      changes.
  EOT
  type = map(object({
    command  = string
    interval = optional(number, 2)
    timeout  = optional(number, 2)
    fall     = optional(number, 2)
    rise     = optional(number, 2)
  }))
  default = {
    quorum = { command = "/usr/bin/grep -q quorate.:.1 /etc/pve/.members" }
    web    = { command = "/usr/bin/curl -skf -o /dev/null --max-time 2 https://127.0.0.1:8006/" }
  }
  nullable = false

  validation {
    condition     = alltrue([for name in keys(var.checks) : can(regex("^[a-z][a-z0-9_]*$", name))])
    error_message = "checks keys must be lowercase names of letters, digits and underscores, starting with a letter."
  }

  validation {
    condition     = alltrue([for check in values(var.checks) : startswith(check.command, "/") && !strcontains(check.command, "\"")])
    error_message = "Each check's command must start with the program's full path and contain no double quotes."
  }
}

variable "ssh" {
  description = <<-EOT
    Root's SSH login on the node, for installing keepalived and writing its
    configuration. Ephemeral: never stored in plan or state.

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
