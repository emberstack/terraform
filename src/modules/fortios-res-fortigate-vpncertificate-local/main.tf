# =============================================================================
# FORTIGATE LOCAL CERTIFICATE (fortios_vpncertificate_local)
# =============================================================================
# Two ways to get the certificate, set exactly one:
#
# - `acme`:   FortiOS generates the key, enrolls over ACME (`acme2`) and renews
#             on its own. A successful apply means the request was accepted,
#             not that the certificate was issued: the CA's HTTP-01 check still
#             has to reach an interface set in `system acme` on TCP 80.
# - `import`: the certificate and key come from elsewhere (for example an ACME
#             client writing to Key Vault). FortiOS never renews it; a changed
#             `import` is sent to the device on the next apply.
#
# The provider never reads `private_key` or `certificate` back, so with `acme`
# neither the generated key nor the issued certificate lands in state. With
# `import` both are stored in state as given (marked sensitive).
#
# Changing `name` replaces the certificate. FortiOS refuses to delete one that
# is still referenced (admin server certificate, SAML, VPN), so repoint those
# first.
# =============================================================================

resource "fortios_vpncertificate_local" "this" {
  name     = var.name
  comments = var.comments

  enroll_protocol   = var.acme != null ? "acme2" : null
  acme_domain       = try(var.acme.domain, null)
  acme_email        = try(var.acme.email, null)
  acme_ca_url       = try(var.acme.ca_url, null)
  acme_rsa_key_size = try(var.acme.rsa_key_size, null)
  acme_renew_window = try(var.acme.renew_window, null)
  acme_eab_key_id   = try(var.acme.eab_key_id, null)
  acme_eab_key_hmac = var.acme_eab_key_hmac

  certificate = try(var.import.certificate, null)
  private_key = try(var.import.private_key, null)
}
