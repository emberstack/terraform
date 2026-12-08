variable "ssh_enabled" {
  description = "Whether DSM's SSH service runs. Null leaves it unmanaged. A change restarts sshd, which drops open SSH sessions."
  type        = bool
  default     = null
}

variable "ssh_port" {
  description = "The port sshd listens on, 1 to 65535. DSM moves it only while SSH is on, and refuses a port another service on the NAS uses. Moving it drops open SSH sessions, and every SSH client and firewall rule has to follow. Null leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.ssh_port == null ? true : var.ssh_port >= 1 && var.ssh_port <= 65535 && floor(var.ssh_port) == var.ssh_port
    error_message = "ssh_port must be a whole number from 1 to 65535, or null."
  }
}

variable "telnet_enabled" {
  description = "Whether the Telnet service runs, on port 23, which DSM does not let you change. Telnet sends passwords in clear text. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "ssh_ciphers" {
  description = "SSH ciphers sshd offers, by the names DSM lists under Control Panel > Terminal & SNMP > Advanced Settings. Null leaves DSM's set unmanaged."
  type        = set(string)
  default     = null

  validation {
    condition     = var.ssh_ciphers == null ? true : length(var.ssh_ciphers) > 0
    error_message = "ssh_ciphers needs at least one cipher, or null to leave it unmanaged."
  }
}

variable "ssh_kex_algorithms" {
  description = "SSH key exchange algorithms sshd offers, by the names DSM lists under Control Panel > Terminal & SNMP > Advanced Settings. Null leaves DSM's set unmanaged."
  type        = set(string)
  default     = null

  validation {
    condition     = var.ssh_kex_algorithms == null ? true : length(var.ssh_kex_algorithms) > 0
    error_message = "ssh_kex_algorithms needs at least one algorithm, or null to leave it unmanaged."
  }
}

variable "ssh_macs" {
  description = "SSH MAC algorithms sshd offers, by the names DSM lists under Control Panel > Terminal & SNMP > Advanced Settings. Null leaves DSM's set unmanaged."
  type        = set(string)
  default     = null

  validation {
    condition     = var.ssh_macs == null ? true : length(var.ssh_macs) > 0
    error_message = "ssh_macs needs at least one algorithm, or null to leave it unmanaged."
  }
}
