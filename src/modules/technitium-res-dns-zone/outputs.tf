output "id" {
  description = "The zone's domain name, which identifies it."
  value       = technitium_zone.this.id
}

output "name" {
  description = "The zone's domain name."
  value       = technitium_zone.this.name
}

output "catalog_zone" {
  description = "The catalog zone the zone is a member of, or null."
  value       = one(technitium_catalog_membership.this[*].catalog_zone)
}

output "forwarders" {
  description = "The zone's forward targets, keyed as in `forwarders`."
  value       = { for k, f in technitium_record.forwarder : k => f.value }
}
