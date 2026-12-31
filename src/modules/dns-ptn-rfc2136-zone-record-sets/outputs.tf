output "record_sets" {
  description = "The record sets, keyed as in `record_sets`: each one's fully qualified name, type, values and TTL. Names, and a CNAME's target, carry no trailing dot."
  value = merge(
    {
      for k, r in dns_a_record_set.this : k => {
        name   = local.fqdn[k]
        type   = "A"
        values = r.addresses
        ttl    = r.ttl
      }
    },
    {
      for k, r in dns_aaaa_record_set.this : k => {
        name   = local.fqdn[k]
        type   = "AAAA"
        values = r.addresses
        ttl    = r.ttl
      }
    },
    {
      for k, r in dns_cname_record.this : k => {
        name   = local.fqdn[k]
        type   = "CNAME"
        values = toset([trimsuffix(r.cname, ".")])
        ttl    = r.ttl
      }
    },
    {
      for k, r in dns_txt_record_set.this : k => {
        name   = local.fqdn[k]
        type   = "TXT"
        values = r.txt
        ttl    = r.ttl
      }
    },
  )
}
