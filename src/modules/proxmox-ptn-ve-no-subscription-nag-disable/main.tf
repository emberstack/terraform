# =============================================================================
# PROXMOX VE — DISABLE THE NO-SUBSCRIPTION NAG
# =============================================================================
# Removes the "No valid subscription" dialog from one node's web interface. A
# script, uploaded as a snippet, makes checked_command in proxmoxlib.js run the
# wrapped command at once instead of asking for the subscription status first.
# An apt hook runs it again after every package change, because an update of
# proxmox-widget-toolkit restores the file.
#
# terraform_data runs the script over SSH and is replaced whenever the
# snippet's id is unknown, which happens only when the snippet is created: a
# changed script, or a node reinstalled since the last apply. Nothing reads the
# hook or the patched file back, so removing either by hand goes unnoticed.
# proxmox_virtual_environment_file has no short name as of provider 0.127.
#
# Destroying the module deletes the snippet. The hook stays but does nothing,
# and the next proxmox-widget-toolkit update brings the dialog back.
# =============================================================================

locals {
  file_name   = "no-subscription-nag-disable.sh"
  script_path = "${trimsuffix(var.snippets_storage.path, "/")}/snippets/${local.file_name}"
  hook_path   = "/etc/apt/apt.conf.d/99-no-subscription-nag"

  # Exits 1 when it finds no single checked_command to patch, so an apply
  # fails loudly; the hook ignores that, so apt never does. Keep the marker as
  # it is: a node already patched with it would be patched a second time.
  script = replace(<<-EOT
    #!/bin/sh
    f=/usr/share/javascript/proxmox-widget-toolkit/proxmoxlib.js
    marker='/* no-subscription-nag */'
    anchor='checked_command: function \?(orig_cmd) {'

    grep -qF "$marker" "$f" && exit 0
    if [ "$(grep -c "$anchor" "$f")" != 1 ]; then
      echo "no-subscription-nag-disable: expected one checked_command in $f" >&2
      exit 1
    fi
    sed -i "s|$anchor|& orig_cmd(); return; $marker|" "$f"
    grep -qF "$marker" "$f"
  EOT
  , "\r", "")

  # The guard keeps apt working while the snippet is being replaced or after
  # the module is destroyed.
  hook = "DPkg::Post-Invoke { \"[ ! -f ${local.script_path} ] || sh ${local.script_path} || true\"; };\n"
}

# -----------------------------------------------------------------------------
# Script
# -----------------------------------------------------------------------------

resource "proxmox_virtual_environment_file" "script" {
  node_name    = var.node_name
  datastore_id = var.snippets_storage.id
  content_type = "snippets"

  source_raw {
    file_name = local.file_name
    data      = local.script
  }
}

# -----------------------------------------------------------------------------
# Hook and first run
# -----------------------------------------------------------------------------
# Root, because the script edits a root-owned file and the hook goes into
# /etc/apt. The agent is off so the login does not depend on the caller's keys.

resource "terraform_data" "patch" {
  triggers_replace = [proxmox_virtual_environment_file.script.id, local.hook]

  connection {
    type        = "ssh"
    host        = var.ssh.host
    port        = var.ssh.port
    user        = "root"
    password    = var.ssh.password
    private_key = var.ssh.private_key
    agent       = false
  }

  provisioner "file" {
    content     = local.hook
    destination = local.hook_path
  }

  provisioner "remote-exec" {
    inline = ["sh ${local.script_path}"]
  }
}
