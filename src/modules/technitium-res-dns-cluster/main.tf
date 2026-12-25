# =============================================================================
# TECHNITIUM CLUSTER (technitium_cluster)
# =============================================================================
# Initializes Technitium's native clustering with the provider's server as the
# Primary node. Initialization creates the cluster's Primary zone, named after
# the cluster domain, and its Catalog zone (cluster-catalog.<domain>), and
# turns on HTTPS with a self-signed certificate when the web service has none.
#
# prevent_destroy is hardcoded: the cluster domain cannot change once
# initialized, so the provider replaces the resource on a domain change, and
# destroying it deletes the cluster. Either would wipe the cluster and its
# zones; deleting one is a deliberate, manual act.
# =============================================================================

resource "technitium_cluster" "this" {
  cluster_domain            = var.cluster_domain
  primary_node_ip_addresses = var.primary_node_ip_addresses

  lifecycle {
    prevent_destroy = true
  }
}
