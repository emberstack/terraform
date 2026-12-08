output "id" {
  description = "Resource ID of the SMB settings. DSM keeps one, so this is always `smb`."
  value       = synology_fileservice_smb.this.id
}

output "settings" {
  description = "Every SMB setting as read back from DSM, keyed by attribute name, the configured ones and those left unmanaged alike."
  value = {
    access_based_share_enumeration = synology_fileservice_smb.this.access_based_share_enumeration
    apply_default_umask            = synology_fileservice_smb.this.apply_default_umask
    async_read                     = synology_fileservice_smb.this.async_read
    change_notify                  = synology_fileservice_smb.this.change_notify
    debug_log                      = synology_fileservice_smb.this.debug_log
    delete_veto_files              = synology_fileservice_smb.this.delete_veto_files
    dfs_enabled                    = synology_fileservice_smb.this.dfs_enabled
    directory_sort                 = synology_fileservice_smb.this.directory_sort
    durable_handles                = synology_fileservice_smb.this.durable_handles
    enabled                        = synology_fileservice_smb.this.enabled
    local_master_browser           = synology_fileservice_smb.this.local_master_browser
    mac_character_mapping          = synology_fileservice_smb.this.mac_character_mapping
    mac_fruit_locking              = synology_fileservice_smb.this.mac_fruit_locking
    max_protocol                   = synology_fileservice_smb.this.max_protocol
    min_protocol                   = synology_fileservice_smb.this.min_protocol
    multichannel                   = synology_fileservice_smb.this.multichannel
    ntlmv1_auth                    = synology_fileservice_smb.this.ntlmv1_auth
    opportunistic_locking          = synology_fileservice_smb.this.opportunistic_locking
    performance_chart              = synology_fileservice_smb.this.performance_chart
    previous_versions_disabled     = synology_fileservice_smb.this.previous_versions_disabled
    reset_on_zero_vc               = synology_fileservice_smb.this.reset_on_zero_vc
    server_signing                 = synology_fileservice_smb.this.server_signing
    smb2_leases                    = synology_fileservice_smb.this.smb2_leases
    smb3_directory_leasing         = synology_fileservice_smb.this.smb3_directory_leasing
    smb3_directory_leasing_scope   = synology_fileservice_smb.this.smb3_directory_leasing_scope
    strict_allocate_disabled       = synology_fileservice_smb.this.strict_allocate_disabled
    strict_sync                    = synology_fileservice_smb.this.strict_sync
    symlinks                       = synology_fileservice_smb.this.symlinks
    transport_encryption           = synology_fileservice_smb.this.transport_encryption
    veto_files                     = synology_fileservice_smb.this.veto_files
    veto_files_enabled             = synology_fileservice_smb.this.veto_files_enabled
    wide_links                     = synology_fileservice_smb.this.wide_links
    wildcard_search                = synology_fileservice_smb.this.wildcard_search
    wins_server                    = synology_fileservice_smb.this.wins_server
    workgroup                      = synology_fileservice_smb.this.workgroup
    ad_server                      = synology_fileservice_smb.this.ad_server
    kerberos_enabled               = synology_fileservice_smb.this.kerberos_enabled
  }
}
