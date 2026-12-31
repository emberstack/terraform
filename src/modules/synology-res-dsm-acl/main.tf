# =============================================================================
# SYNOLOGY DSM — ACL
# =============================================================================
# The explicit Windows ACL entries of one folder or file inside a shared folder
# (File Station > Properties > Permission), and whether it inherits its
# parent's. It is authoritative for the explicit entries; inherited ones are
# not managed. Creating refuses a path that already has other explicit
# entries. A user also needs the shared folder's permission to reach the path:
# the ACL narrows what that permission allows, it does not widen it.
# =============================================================================

locals {
  # DSM stores an entry that applies to this folder only as not propagating,
  # whatever it was sent: there is nothing below for it to reach. Sending it
  # any other way makes the provider (0.6) fail the apply, as DSM then shows
  # other entries than it was given, and plan a change forever after.
  entries = [
    for entry in var.entries : merge(entry, {
      no_propagate = entry.applies_to != null && length(coalesce(entry.applies_to, [])) == 1 && contains(coalesce(entry.applies_to, []), "this_folder") ? true : entry.no_propagate
    })
  ]
}

resource "synology_acl" "this" {
  path           = var.path
  inherit_parent = var.inherit_parent
  entries        = local.entries
}
