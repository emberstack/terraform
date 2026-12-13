# =============================================================================
# FORTIGATE LOCAL USER (fortios_user_local)
# =============================================================================
# A local user that authenticates with a password stored on the FortiGate.
# On a dial-up IPsec phase1 with `peertype dialup`, the user's name is the
# client's IKE Local ID and its password is the client's pre-shared key.
#
# The provider never reads `passwd` back. A password changed on the device is
# therefore not detected, and any apply that updates the user sends the
# configured value again. The password is kept in state like any other input.
#
# `type` is fixed to `password`. Remote-server users (RADIUS, LDAP, TACACS+,
# SAML), two-factor, and the IKEv2 postquantum preshared key are not exposed.
# =============================================================================

resource "fortios_user_local" "this" {
  name        = var.name
  type        = "password"
  status      = var.status
  passwd      = var.passwd
  authtimeout = var.authtimeout
}
