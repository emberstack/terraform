output "id" {
  description = "The cluster domain, which identifies the cluster."
  value       = technitium_cluster.this.id
}

output "cluster_domain" {
  description = "The cluster domain; also the name of the cluster's Primary zone."
  value       = technitium_cluster.this.cluster_domain
}

output "catalog_zone" {
  description = "The cluster's Catalog zone, which provisions member zones on every Secondary node."
  value       = "cluster-catalog.${technitium_cluster.this.cluster_domain}"
}

output "primary_node_domain" {
  description = "The Primary node's DNS server domain name, as the server reports it."
  value       = technitium_cluster.this.dns_server_domain
}

output "primary_node_ip_addresses" {
  description = "The Primary node's addresses, as the server reports them."
  value       = technitium_cluster.this.primary_node_ip_addresses
}
