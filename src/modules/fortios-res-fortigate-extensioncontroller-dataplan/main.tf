# =============================================================================
# FortiExtender data plan
# =============================================================================
# `slot`, `iccid`, `carrier`, `apn`, `username`, `capacity`, `monthly_fee` and
# `preferred_subnet` are Optional without Computed in the provider: leaving one
# unset while the device holds a non-zero value plans it to null. Set them to
# the device's values when adopting an existing plan.
#
# The provider never reads `password` back, so a password changed on the device
# is not detected.
# =============================================================================

resource "fortios_extensioncontroller_dataplan" "this" {
  name             = var.name
  modem_id         = var.modem_id
  type             = var.type
  slot             = var.slot
  iccid            = var.iccid
  carrier          = var.carrier
  apn              = var.apn
  auth_type        = var.auth_type
  username         = var.username
  password         = var.password
  pdn              = var.pdn
  signal_threshold = var.signal_threshold
  signal_period    = var.signal_period
  capacity         = var.capacity
  monthly_fee      = var.monthly_fee
  billing_date     = var.billing_date
  overage          = var.overage
  preferred_subnet = var.preferred_subnet
  private_network  = var.private_network
}
