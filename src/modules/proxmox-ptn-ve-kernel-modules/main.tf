# =============================================================================
# PROXMOX VE — KERNEL MODULES
# =============================================================================
# Loads kernel modules on one node now and at every boot, for guests that
# cannot load their own, such as containers running Kubernetes. The Proxmox VE
# API has no call for this: the list is uploaded as a snippet, and
# terraform_data loads the modules over SSH and copies the snippet into
# /etc/modules-load.d.
#
# terraform_data is replaced whenever the snippet's id is unknown, which
# happens only when the snippet is created: a changed list, or a node
# reinstalled since the last apply. Nothing reads the installed file back, so
# editing it by hand goes unnoticed.
#
# A module dropped from the list stays loaded until the node reboots: unloading
# one under running guests could break them. Destroying the module deletes the
# snippet only, since a destroy-time provisioner cannot use the ephemeral ssh
# input; the file in /etc/modules-load.d stays and keeps loading the modules.
# =============================================================================

locals {
  snippet_path = "${trimsuffix(var.snippets_storage.path, "/")}/snippets/${var.snippet_file_name}"
  config_path  = "/etc/modules-load.d/${var.config_file_name}"

  config = join("\n", concat(var.modules, [""]))

  # modprobe runs before the copy, so a module this kernel does not have fails
  # the apply and leaves the boot-time list as it was. A built-in module counts
  # as loaded.
  apply = [
    "set -eu",
    "modprobe -a ${join(" ", var.modules)}",
    "install -m 0644 ${local.snippet_path} ${local.config_path}",
  ]
}

# -----------------------------------------------------------------------------
# Module list
# -----------------------------------------------------------------------------

resource "proxmox_virtual_environment_file" "config" {
  node_name    = var.node_name
  datastore_id = var.snippets_storage.id
  content_type = "snippets"

  source_raw {
    file_name = var.snippet_file_name
    data      = local.config
  }
}

# -----------------------------------------------------------------------------
# Load and install
# -----------------------------------------------------------------------------
# Root, because it loads modules and writes /etc/modules-load.d. The agent is
# off so the login does not depend on the caller's keys.

resource "terraform_data" "modules" {
  triggers_replace = [proxmox_virtual_environment_file.config.id, local.apply]

  connection {
    type        = "ssh"
    host        = var.ssh.host
    port        = var.ssh.port
    user        = "root"
    password    = var.ssh.password
    private_key = var.ssh.private_key
    agent       = false
  }

  provisioner "remote-exec" {
    inline = local.apply
  }
}
