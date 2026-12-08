resource "synology_security_autoblock" "this" {
  enabled        = var.enabled
  attempts       = var.attempts
  within_minutes = var.within_minutes
  expire_days    = var.expire_days
}
