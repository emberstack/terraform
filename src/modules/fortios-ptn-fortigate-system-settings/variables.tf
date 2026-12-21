variable "hostname" {
  description = "Device hostname, shown in the GUI, CLI prompt and used in syslog/FortiAnalyzer identification."
  type        = string
}

# --- system_global scalars: nullable → only managed when the caller passes them ---

variable "admin_sport" {
  description = "TCP port for HTTPS administrative access. Leave `null` to let the device keep its current value unmanaged."
  type        = number
  default     = null
}

variable "admin_ssh_port" {
  description = "TCP port for SSH administrative access. Leave `null` to leave it unmanaged."
  type        = number
  default     = null
}

variable "admin_telnet_port" {
  description = "TCP port for Telnet administrative access. Leave `null` to leave it unmanaged."
  type        = number
  default     = null
}

variable "admin_port" {
  description = "TCP port for plain HTTP administrative access — the port `admin_https_redirect` redirects from. Leave `null` to leave it unmanaged."
  type        = number
  default     = null
}

variable "admin_https_redirect" {
  description = "Redirect HTTP admin access to HTTPS. One of `enable` or `disable`. Leave `null` to leave it unmanaged."
  type        = string
  default     = null
}

variable "admintimeout" {
  description = "Idle timeout for administrator sessions, in minutes. Leave `null` to leave it unmanaged."
  type        = number
  default     = null
}

variable "gui_theme" {
  description = "Colour theme of the administrative GUI (e.g. `jade`, `neutrino`, `mariner`, `graphite`). Cosmetic only. Leave `null` to leave it unmanaged."
  type        = string
  default     = null
}

variable "timezone" {
  description = "Device timezone, given as the FortiOS numeric timezone index in string form (e.g. `\"04\"`), not an IANA name. Leave `null` to leave it unmanaged."
  type        = string
  default     = null
}

variable "gui_date_time_source" {
  description = "Whose clock the GUI renders timestamps against. One of `system` (the FortiGate) or `browser`. Leave `null` to leave it unmanaged."
  type        = string
  default     = null
}

variable "gui_ipv6" {
  description = "Show IPv6 configuration pages in the GUI. One of `enable` or `disable`. Leave `null` to leave it unmanaged."
  type        = string
  default     = null
}

variable "gui_device_latitude" {
  description = "Latitude reported for the device, used to place it on GUI/FortiManager maps. String, not a number. Leave `null` to leave it unmanaged."
  type        = string
  default     = null
}

variable "gui_device_longitude" {
  description = "Longitude reported for the device, used to place it on GUI/FortiManager maps. String, not a number. Leave `null` to leave it unmanaged."
  type        = string
  default     = null
}

# --- Certificates / auth (managed-cert family; null = unmanaged) ---

variable "admin_server_cert" {
  description = "Name of an existing local certificate to serve for HTTPS admin access (e.g. `Fortinet_Factory`, or an imported cert). The certificate must already exist on the device — this module does not create it. Leave `null` to leave it unmanaged."
  type        = string
  default     = null
}

variable "scim_server_cert" {
  description = "Name of an existing local certificate used by the SCIM server. Must already exist on the device. Leave `null` to leave it unmanaged."
  type        = string
  default     = null
}

variable "auth_ike_saml_port" {
  description = "TCP port the device listens on for IKE SAML authentication. Leave `null` to leave it unmanaged."
  type        = number
  default     = null
}

variable "remoteauthtimeout" {
  description = "How long, in seconds, to wait for a remote authentication server (RADIUS/LDAP/SAML) to respond before giving up. Leave `null` to leave it unmanaged."
  type        = number
  default     = null
}

# --- Logging ---

# Optional but not computed in the provider, yet read back on every refresh.
# FortiOS 8.0 stores 75 by default, so `null` there shows `75 -> null` on every
# plan and applying it only makes FortiOS restore 75.
variable "log_daemon_cpu_threshold" {
  description = "CPU usage percentage (50-99) at which the syslog daemon spawns another child process. On FortiOS 8.0, set it — normally to the default `75` — because `null` diffs on every plan there. Leave `null` on versions that do not have the setting."
  type        = number
  default     = null

  validation {
    condition     = var.log_daemon_cpu_threshold == null || (var.log_daemon_cpu_threshold >= 50 && var.log_daemon_cpu_threshold <= 99)
    error_message = "log_daemon_cpu_threshold must be between 50 and 99."
  }
}

# --- system_settings: nullable fields → only managed when passed ---

variable "system_settings" {
  description = <<-EOT
    VDOM-level `system settings` flags, almost all of which toggle GUI feature
    visibility rather than changing packet handling. Every field is a FortiOS
    `enable`/`disable` string, not a bool, and every field is optional — an
    omitted field is left `null` and therefore unmanaged, so the device keeps
    whatever it already has. The default `{}` manages none of them.

    Policy pages: `gui_advanced_policy`, `gui_allow_unnamed_policy`,
    `gui_implicit_policy`, `gui_local_in_policy`,
    `gui_multiple_interface_policy`, `gui_policy_based_ipsec`,
    `gui_dynamic_routing`, `gui_policy_disclaimer`, `gui_policy_custom_tags`.

    Security profile pages: `gui_antivirus`, `gui_application_control`,
    `gui_dnsfilter`, `gui_dos_policy`, `gui_file_filter`, `gui_ips`,
    `gui_security_profile_group`, `gui_voip_profile`, `gui_waf_profile`,
    `gui_webfilter`, `gui_webfilter_advanced`, `gui_casb`, `gui_dlp_advanced`,
    `gui_dlp_profile`, `gui_icap`, `gui_spamfilter`, `gui_videofilter`,
    `gui_virtual_patch_profile`, `gui_threat_weight`.

    Network service pages: `gui_dns_database`, `gui_dhcp_advanced`,
    `gui_load_balance`, `gui_multicast_policy`, `gui_traffic_shaping`,
    `gui_explicit_proxy`, `gui_wan_load_balancing`,
    `gui_route_tag_address_creation`, `gui_wanopt_cache`.

    VPN pages: `gui_vpn`, `gui_sslvpn`, `gui_sslvpn_personal_bookmarks`,
    `gui_sslvpn_realms`, `gui_ztna`.

    Fabric controller pages: `gui_wireless_controller`, `gui_ap_profile`,
    `gui_fortiap_split_tunneling`, `gui_switch_controller`,
    `gui_fortiextender_controller`, `gui_advanced_switch_features`,
    `gui_advanced_wireless_features`.

    Misc: `gui_email_collection`, `gui_object_colors`, `gui_dynamic_device_os_id`,
    `gui_fortitelemetry`, `gui_ot`, `gui_reverse_connector`.

    Not exposed: `gui-app-detection-sdwan`, `gui-custom-application-classification`
    and `gui-pcp-server`, which FortiOS 8.0.3 has but provider 1.26.2's
    `fortios_system_settings` does not.

    Note that some of these are gated by the device: enabling a controller page
    on a model or licence that does not support it is silently ignored and will
    diff on every plan.
  EOT
  type = object({
    gui_advanced_policy           = optional(string)
    gui_allow_unnamed_policy      = optional(string)
    gui_implicit_policy           = optional(string)
    gui_local_in_policy           = optional(string)
    gui_multiple_interface_policy = optional(string)
    gui_policy_based_ipsec        = optional(string)
    gui_dynamic_routing           = optional(string)
    gui_policy_disclaimer         = optional(string)
    gui_policy_custom_tags        = optional(string)

    gui_antivirus              = optional(string)
    gui_application_control    = optional(string)
    gui_dnsfilter              = optional(string)
    gui_dos_policy             = optional(string)
    gui_file_filter            = optional(string)
    gui_ips                    = optional(string)
    gui_security_profile_group = optional(string)
    gui_voip_profile           = optional(string)
    gui_waf_profile            = optional(string)
    gui_webfilter              = optional(string)
    gui_webfilter_advanced     = optional(string)
    gui_casb                   = optional(string)
    gui_dlp_advanced           = optional(string)
    gui_dlp_profile            = optional(string)
    gui_icap                   = optional(string)
    gui_spamfilter             = optional(string)
    gui_videofilter            = optional(string)
    gui_virtual_patch_profile  = optional(string)
    gui_threat_weight          = optional(string)

    gui_dns_database               = optional(string)
    gui_dhcp_advanced              = optional(string)
    gui_load_balance               = optional(string)
    gui_multicast_policy           = optional(string)
    gui_traffic_shaping            = optional(string)
    gui_explicit_proxy             = optional(string)
    gui_wan_load_balancing         = optional(string)
    gui_route_tag_address_creation = optional(string)
    gui_wanopt_cache               = optional(string)

    gui_vpn                       = optional(string)
    gui_sslvpn                    = optional(string)
    gui_ztna                      = optional(string)
    gui_sslvpn_personal_bookmarks = optional(string)
    gui_sslvpn_realms             = optional(string)

    gui_wireless_controller        = optional(string)
    gui_ap_profile                 = optional(string)
    gui_fortiap_split_tunneling    = optional(string)
    gui_switch_controller          = optional(string)
    gui_fortiextender_controller   = optional(string)
    gui_advanced_switch_features   = optional(string)
    gui_advanced_wireless_features = optional(string)

    gui_email_collection     = optional(string)
    gui_object_colors        = optional(string)
    gui_dynamic_device_os_id = optional(string)
    gui_fortitelemetry       = optional(string)
    gui_ot                   = optional(string)
    gui_reverse_connector    = optional(string)
  })
  default = {}
}

variable "ntp" {
  description = <<-EOT
    System NTP configuration. Fields:

    - `ntpsync` — synchronise the device clock from NTP. `enable` or `disable`.
    - `server_mode` — serve NTP to clients as well as consuming it. `enable` or
      `disable`.
    - `syncinterval` — minutes between synchronisation attempts.

    Neither the upstream server list nor the listener interfaces are exposed
    here. The resource ignores `ntpserver` and `interface`, so both stay
    whatever the device has, and listener interfaces are owned by
    `fortios-ptn-fortigate-system-ntp-interface` — one instance per listener,
    each tracking whether it created the listener so a pre-existing one
    survives destroy.

    That split is deliberate. `fortios_system_ntp` is a whole-object resource,
    so any listener list set here is the *complete* list and would remove
    anything not in it. Owning listeners separately is the only way to add one
    without taking over the entire NTP configuration.
  EOT
  type = object({
    ntpsync      = optional(string, "enable")
    server_mode  = optional(string, "enable")
    syncinterval = optional(number, 1)
  })
  default = {}
}
