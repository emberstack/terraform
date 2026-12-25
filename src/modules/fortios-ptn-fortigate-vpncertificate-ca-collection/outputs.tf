output "certificates" {
  description = "Map of the installed CA certificates, keyed by their FortiOS name (`<CN>-<SHA-1 prefix>`). Each entry exposes `subject`, `issuer` and `not_after` (RFC 3339) as parsed from the certificate."

  value = {
    for name, cert in local.certificates : name => {
      subject   = cert[0].subject
      issuer    = cert[0].issuer
      not_after = cert[0].not_after
    }
  }
}
