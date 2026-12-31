# =============================================================================
# SYNOLOGY DSM — USER
# =============================================================================
# A local DSM user (Control Panel > User & Group > User). The password is
# write-only: it never enters plan or state, and is sent on create and again
# whenever password_version changes, so bump it with every new password. The
# provider refuses to rename a user, since replacing one would drop every
# permission that names it, and deletion_protection keeps a destroy from
# deleting it. The account settings left null stay as DSM has them.
# =============================================================================

resource "synology_user" "this" {
  name                = var.name
  description         = var.description
  email               = var.email
  password_wo         = var.password
  password_wo_version = var.password_version
  deletion_protection = var.deletion_protection

  # Managed only when set: null keeps DSM's value.
  cannot_change_password = var.cannot_change_password
  disabled               = var.disabled
  expiration_date        = var.expiration_date
  password_never_expires = var.password_never_expires
}
