output "records" {
  description = "The records, keyed as in `records`: each one's fully qualified name, type and value."
  value = {
    for k, r in technitium_record.this : k => {
      name  = r.name
      type  = r.type
      value = r.value
    }
  }
}
