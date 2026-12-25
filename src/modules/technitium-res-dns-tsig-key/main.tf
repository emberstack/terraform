# =============================================================================
# TECHNITIUM TSIG KEY (technitium_tsig_key)
# =============================================================================
# A TSIG key on a Technitium DNS server, for signed dynamic updates (RFC 2136)
# and zone transfers. Keys are a cluster setting, so every node of a cluster
# holds it. A zone's update policy names the key; this module does not set
# zone options.
#
# The caller supplies the shared secret, such as one read from Key Vault where
# the key's clients read it too; left null, the server generates one. The
# provider has no write-only argument for it, so it is stored in state,
# marked sensitive, either way.
# =============================================================================

resource "technitium_tsig_key" "this" {
  key_name      = var.name
  algorithm     = var.algorithm
  shared_secret = var.shared_secret
}
