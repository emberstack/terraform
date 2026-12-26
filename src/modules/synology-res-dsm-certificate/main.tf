# =============================================================================
# DSM CERTIFICATE (synology_certificate)
# =============================================================================
# A certificate imported into DSM (Control Panel > Security > Certificate) and
# the services it serves. The private key is write-only: it goes to DSM with
# an import and never reaches plan or state, which is why `private_key` is an
# ephemeral input.
#
# DSM re-imports only when `private_key_wo_version` changes. Left unset, the
# module derives it from the certificate and chain, so new material (a renewal)
# is imported on the next apply into the same certificate: its id and the
# services bound to it stay.
#
# `is_default` makes the certificate DSM's default only when set; left null,
# the provider just reads it. Binding DSM's own web interface
# (`system`/`default`), or importing into the certificate serving it, changes
# the certificate on DSM's HTTPS port and restarts DSM's web server: the
# provider's TLS settings must accept the new certificate.
# =============================================================================

# -----------------------------------------------------------------------------
# Certificate
# -----------------------------------------------------------------------------

resource "synology_certificate" "this" {
  description         = var.description
  certificate_pem     = var.certificate_pem
  intermediate_pem    = var.intermediate_pem
  is_default          = var.is_default
  deletion_protection = var.deletion_protection

  private_key_wo = var.private_key
  private_key_wo_version = coalesce(
    var.private_key_version,
    parseint(substr(sha256("${var.certificate_pem}${coalesce(var.intermediate_pem, "-")}"), 0, 12), 16)
  )
}

# -----------------------------------------------------------------------------
# Service bindings
# -----------------------------------------------------------------------------
# restore_on_destroy is left at its default (true): destroying a binding moves
# the service back to the certificate it had. The provider refuses to delete a
# certificate that still serves a service, so without it the module could not
# destroy its own certificate.

resource "synology_certificate_service_binding" "this" {
  for_each = var.service_bindings

  subscriber     = each.value.subscriber
  service        = each.value.service
  certificate_id = synology_certificate.this.id
}
