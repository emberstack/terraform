# =============================================================================
# SYNOLOGY DSM — REVERSE PROXY RULE
# =============================================================================
# One reverse proxy rule of DSM's web server (Control Panel > Login Portal >
# Advanced > Reverse Proxy): requests that reach the source are forwarded to
# the destination, such as a container that listens on the NAS itself. DSM
# keeps sources unique. An https source is served with DSM's default
# certificate until the rule is bound to another: it is listed among the
# certificate's services under subscriber `ReverseProxy`, with the rule's id as
# the service.
# =============================================================================

resource "synology_appportal_reverse_proxy" "this" {
  description = var.description

  source = {
    protocol = var.source_protocol
    hostname = var.source_hostname
    port     = var.source_port
  }

  destination = {
    protocol = var.destination_protocol
    hostname = var.destination_hostname
    port     = var.destination_port
  }

  hsts                      = var.hsts
  access_control_profile_id = var.access_control_profile_id
  custom_headers            = var.custom_headers

  connect_timeout             = var.connect_timeout
  read_timeout                = var.read_timeout
  send_timeout                = var.send_timeout
  http_version                = var.http_version
  use_destination_error_pages = var.use_destination_error_pages
}
