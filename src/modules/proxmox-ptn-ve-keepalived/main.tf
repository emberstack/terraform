# =============================================================================
# PROXMOX VE — KEEPALIVED
# =============================================================================
# One node's member of a VRRP group that moves floating addresses between
# nodes, such as one address for the web interface of a whole cluster. The
# configuration is uploaded as a snippet; terraform_data installs keepalived
# over SSH, tests the snippet, copies it into /etc/keepalived and reloads.
#
# Every member starts as BACKUP with nopreempt, so a node that comes back
# never takes the addresses from the node holding them. The checks are
# unweighted: a failing check puts the node in FAULT and the next one takes
# over, where a weighted check combined with nopreempt never fails over. By
# default a member must be in the quorate part of the cluster and answer on
# its web interface, so a node cut off from the others gives the addresses up
# instead of holding them next to the majority's holder.
#
# terraform_data is replaced whenever the snippet's id is unknown, which
# happens only when the snippet is created: a changed configuration, or a node
# reinstalled since the last apply. Nothing reads the installed configuration
# back, so editing it by hand goes unnoticed.
#
# Destroying the module deletes the snippet only: a destroy-time provisioner
# cannot use the ephemeral ssh input, so keepalived keeps running and keeps
# holding the addresses until it is stopped on the node.
# =============================================================================

locals {
  file_name    = "keepalived.conf"
  snippet_path = "${trimsuffix(var.snippets_storage.path, "/")}/snippets/${local.file_name}"
  config_path  = "/etc/keepalived/keepalived.conf"

  config = join("\n", concat(
    ["global_defs {", "  script_user root", "  enable_script_security", "}", ""],
    flatten([for name, check in var.checks : [
      "vrrp_script ${name} {",
      "  script \"${check.command}\"",
      "  interval ${check.interval}",
      "  timeout ${check.timeout}",
      "  fall ${check.fall}",
      "  rise ${check.rise}",
      "}",
      "",
    ]]),
    [
      "vrrp_instance floating {",
      "  state BACKUP",
      "  nopreempt",
      "  interface ${var.interface}",
      "  virtual_router_id ${var.virtual_router_id}",
      "  priority ${var.priority}",
      "  advert_int ${var.advert_int}",
    ],
    length(var.unicast_peers) == 0 ? [] : concat(
      ["  unicast_src_ip ${var.unicast_src_ip}", "  unicast_peer {"],
      [for peer in var.unicast_peers : "    ${peer}"],
      ["  }"],
    ),
    ["  virtual_ipaddress {"],
    [for address in var.virtual_ipaddresses : "    ${address}"],
    ["  }"],
    length(var.checks) == 0 ? [] : concat(
      ["  track_script {"],
      [for name in keys(var.checks) : "    ${name}"],
      ["  }"],
    ),
    ["}", ""],
  ))

  # Every check and the test run before the copy, so a check that fails on
  # this node or a configuration keepalived rejects fails the apply and leaves
  # the running one in place: checks that fail on every member would leave
  # the addresses on none. reload-or-restart starts keepalived on the first
  # run; afterwards it reloads without leaving the VRRP state.
  apply = concat(
    [
      "set -eu",
      "command -v keepalived >/dev/null || { apt-get update -q && DEBIAN_FRONTEND=noninteractive apt-get install -yq keepalived; }",
    ],
    [for name, check in var.checks : "${check.command} >/dev/null || { echo 'keepalived: check ${name} fails on this node' >&2; exit 1; }"],
    [
      "keepalived --config-test --use-file ${local.snippet_path}",
      "install -m 0644 ${local.snippet_path} ${local.config_path}",
      "systemctl enable --quiet keepalived",
      "systemctl reload-or-restart keepalived",
    ],
  )
}

# -----------------------------------------------------------------------------
# Configuration
# -----------------------------------------------------------------------------

resource "proxmox_virtual_environment_file" "config" {
  node_name    = var.node_name
  datastore_id = var.snippets_storage.id
  content_type = "snippets"

  source_raw {
    file_name = local.file_name
    data      = local.config
  }
}

# -----------------------------------------------------------------------------
# Install and reload
# -----------------------------------------------------------------------------
# Root, because it installs a package and writes /etc/keepalived. The agent is
# off so the login does not depend on the caller's keys.

resource "terraform_data" "keepalived" {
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
