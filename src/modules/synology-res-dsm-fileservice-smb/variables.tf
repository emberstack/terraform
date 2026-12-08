variable "access_based_share_enumeration" {
  description = "Whether clients see only the shared folders they may open. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "apply_default_umask" {
  description = "Whether DSM's default UNIX permission mask applies to new files. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "async_read" {
  description = "Whether asynchronous reads are on. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "change_notify" {
  description = "Whether clients are notified of file changes. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "debug_log" {
  description = "Whether SMB debug logging is on. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "delete_veto_files" {
  description = "Whether a folder that holds only veto files may be deleted; needs `veto_files_enabled`. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "dfs_enabled" {
  description = "Whether DFS (Microsoft Distributed File System) is on; needs `enabled`. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "directory_sort" {
  description = "Whether directory listings are sorted on the server. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "durable_handles" {
  description = "Whether durable handles are on, so that clients can reconnect to open files. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "enabled" {
  description = "Whether the SMB service runs. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "local_master_browser" {
  description = "Whether DSM acts as the local master browser. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "mac_character_mapping" {
  description = "Whether characters macOS allows and Windows does not are mapped (catia); works best with `symlinks` on. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "mac_fruit_locking" {
  description = "Whether macOS (fruit) file locking is on. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "max_protocol" {
  description = "The highest SMB protocol DSM offers; not below `min_protocol`. One of `smb1`, `smb2`, `smb2_large_mtu`, `smb3`. Null leaves it unmanaged."
  type        = string
  default     = null
}

variable "min_protocol" {
  description = "The lowest SMB protocol DSM accepts. One of `smb1`, `smb2`, `smb2_large_mtu`. Null leaves it unmanaged."
  type        = string
  default     = null
}

variable "multichannel" {
  description = "Whether SMB3 multichannel is on; needs `async_read`. DSM refuses it while a network bond exists. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "ntlmv1_auth" {
  description = "Whether NTLMv1 authentication is accepted. It is insecure; leave it off unless an old client needs it. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "opportunistic_locking" {
  description = "Whether opportunistic locking is on. Turning it off turns SMB2 leases and SMB3 directory leasing off. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "performance_chart" {
  description = "Whether DSM records SMB performance for its charts. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "previous_versions_disabled" {
  description = "Whether Windows Previous Versions (snapshots) is hidden from clients. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "reset_on_zero_vc" {
  description = "Whether a client's other sessions are closed when it opens a session with virtual circuit zero. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "server_signing" {
  description = "Server signing: off for SMB1 only, as the client asks, or required. One of `disabled_for_smb1`, `client_decides`, `required`. Null leaves it unmanaged."
  type        = string
  default     = null
}

variable "smb2_leases" {
  description = "Whether SMB2 leases are on; needs opportunistic locking. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "smb3_directory_leasing" {
  description = "Whether SMB3 directory leasing is on; needs opportunistic locking. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "smb3_directory_leasing_scope" {
  description = "Which folders directory leasing covers: home folders only, or every shared folder. One of `home_only`, `all`. Null leaves it unmanaged."
  type        = string
  default     = null
}

variable "strict_allocate_disabled" {
  description = "Whether strict allocation is off, which speeds up writes on some volumes. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "strict_sync" {
  description = "Whether every client sync request is written to disk at once. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "symlinks" {
  description = "Whether clients may follow symbolic links. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "transport_encryption" {
  description = "SMB3 transport encryption: off, as the client asks, or required. Needs `max_protocol = \"smb3\"`; `required` also turns opportunistic locking off. One of `disabled`, `client_decides`, `required`. Null leaves it unmanaged."
  type        = string
  default     = null
}

variable "veto_files" {
  description = "The veto file patterns, each between slashes, such as `/*.tmp/Thumbs.db/`. DSM keeps the list while `veto_files_enabled` is false, and never empties it: set `veto_files_enabled = false` instead. Null leaves it unmanaged."
  type        = string
  default     = null
}

variable "veto_files_enabled" {
  description = "Whether the files `veto_files` matches are hidden and inaccessible. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "wide_links" {
  description = "Whether symbolic links may point outside their shared folder; needs `symlinks`. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "wildcard_search" {
  description = "Whether wildcard searches use DSM's search acceleration. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "wins_server" {
  description = "The WINS server's IPv4 address, or empty for none. Null leaves it unmanaged."
  type        = string
  default     = null
}

variable "workgroup" {
  description = "The workgroup, 1 to 15 ASCII characters. DSM keeps it read-only while it is joined to a domain. Null leaves it unmanaged."
  type        = string
  default     = null
}
