# =============================================================================
# CA CERTIFICATES (fortios_vpncertificate_ca) from PEM bundles
# =============================================================================
# The usual reason to add CA certificates is to complete a chain. When a local
# certificate is imported with intermediates, FortiOS keeps only the leaf; it
# then builds the chain it serves (admin GUI, SSL VPN) from the CA store, so the
# intermediates belong here. The served chain picks up a change within about
# 30 seconds, without a restart.
#
# Bundles are split into PEM blocks and each block parsed locally
# (tls_certificate, no network; given `content` it reads only the first
# certificate, hence the split). Installed: every
# CA certificate that is not self-signed, so passing a full chain skips the
# leaf, and roots FortiOS already ships are left alone. The CA store rejects a
# certificate it already holds under another name ("This CA certificate is
# duplicated"), so certificates are deduplicated across bundles and named
# <CN>-<first 8 hex of the SHA-1 fingerprint>: readable, unique per
# certificate, and clear of the factory names (a cross-signed root shares its
# CN with the self-signed one FortiOS ships).
#
# FortiOS stores the PEM without a trailing newline, so it is trimmed to keep
# the plan clean.
# =============================================================================

locals {
  blocks = toset(flatten([
    for bundle in var.bundles : regexall("(?s)-----BEGIN CERTIFICATE-----.*?-----END CERTIFICATE-----", bundle)
  ]))
}

data "tls_certificate" "block" {
  for_each = { for block in local.blocks : sha256(block) => block }

  content = each.value
}

locals {
  # Grouped by name (`...`) so a certificate found in several bundles is kept once.
  certificates = {
    for cert in [for block in data.tls_certificate.block : block.certificates[0]] :
    "${replace(try(regex("CN=([^,]+)", cert.subject)[0], "CA"), "/[^A-Za-z0-9_-]/", "_")}-${substr(lower(replace(cert.sha1_fingerprint, ":", "")), 0, 8)}" => cert...
    if cert.is_ca && cert.subject != cert.issuer
  }
}

resource "fortios_vpncertificate_ca" "this" {
  for_each = local.certificates

  name                   = each.key
  ca                     = trimspace(each.value[0].cert_pem)
  range                  = var.range
  ssl_inspection_trusted = var.ssl_inspection_trusted
}
