resource "synology_security_account_protection" "this" {
  enabled                  = var.enabled
  untrusted_attempts       = var.untrusted_attempts
  untrusted_within_minutes = var.untrusted_within_minutes
  untrusted_lock_minutes   = var.untrusted_lock_minutes
  trusted_attempts         = var.trusted_attempts
  trusted_within_minutes   = var.trusted_within_minutes
  trusted_lock_minutes     = var.trusted_lock_minutes
}
