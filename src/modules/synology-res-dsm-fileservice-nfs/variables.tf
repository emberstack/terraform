variable "enabled" {
  description = "Whether the NFS service runs. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "max_protocol" {
  description = "The highest NFS version DSM serves: `nfs3`, `nfs4` or `nfs4.1`. DSM serves NFSv3 always. `nfs4.1` needs a DSM that supports it (`max_supported_protocol`). Null leaves it unmanaged."
  type        = string
  default     = null
}
