resource "fortios_system_dns" "this" {
  primary              = var.primary
  secondary            = var.secondary
  server_select_method = var.server_select_method
  protocol             = var.protocol
  ssl_certificate      = var.ssl_certificate
  dns_over_tls         = var.dns_over_tls

  interface_select_method = var.interface_select_method
  interface               = var.interface

  dynamic "domain" {
    for_each = var.domains
    content {
      domain = domain.value
    }
  }
}
