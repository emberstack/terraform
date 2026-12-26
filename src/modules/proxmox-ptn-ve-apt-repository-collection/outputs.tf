output "standard_repositories" {
  description = "Standard repositories, keyed by handle: name, source list file, index in it, and whether the entry is enabled."
  value = {
    for handle, repository in proxmox_apt_standard_repository.this : handle => {
      name      = repository.name
      file_path = repository.file_path
      index     = repository.index
      enabled   = proxmox_apt_repository.standard[handle].enabled
    }
  }
}

output "repositories" {
  description = "Other repository entries, keyed as in the input: URIs, suites, components, and whether the entry is enabled."
  value = {
    for key, repository in proxmox_apt_repository.this : key => {
      uris       = repository.uris
      suites     = repository.suites
      components = repository.components
      enabled    = repository.enabled
    }
  }
}
