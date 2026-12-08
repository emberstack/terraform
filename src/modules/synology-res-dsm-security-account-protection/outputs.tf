output "id" {
  description = "Resource ID of the Account Protection settings. DSM keeps one, so this is always `account_protection`."
  value       = synology_security_account_protection.this.id
}

output "enabled" {
  description = "Whether Account Protection is on, as read back from DSM."
  value       = synology_security_account_protection.this.enabled
}

output "untrusted" {
  description = "The lockout limits for untrusted clients, as read back from DSM: `attempts`, `within_minutes` and `lock_minutes`."
  value = {
    attempts       = synology_security_account_protection.this.untrusted_attempts
    within_minutes = synology_security_account_protection.this.untrusted_within_minutes
    lock_minutes   = synology_security_account_protection.this.untrusted_lock_minutes
  }
}

output "trusted" {
  description = "The lockout limits for trusted clients, as read back from DSM: `attempts`, `within_minutes` and `lock_minutes`."
  value = {
    attempts       = synology_security_account_protection.this.trusted_attempts
    within_minutes = synology_security_account_protection.this.trusted_within_minutes
    lock_minutes   = synology_security_account_protection.this.trusted_lock_minutes
  }
}
