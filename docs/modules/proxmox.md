# Proxmox VE

Modules on the community `bpg/proxmox` provider, which manages a Proxmox VE cluster through its
HTTP API.

Module names carry a platform segment, `proxmox-<kind>-ve-<resource>`, and the resource part
follows the provider's type name: `proxmox_acme_certificate` is wrapped by
`proxmox-res-ve-acme-certificate`. The provider also keeps older `proxmox_virtual_environment_*`
names for the same resources; modules use the current ones.

## Modules

| Module | What it manages | Submodules |
|---|---|---|
| [`proxmox-res-ve-acme-dns-plugin`](../../src/modules/proxmox-res-ve-acme-dns-plugin/) | A cluster-wide DNS-01 challenge plugin, with write-only credentials | — |
| [`proxmox-res-ve-acme-certificate`](../../src/modules/proxmox-res-ve-acme-certificate/) | One node's ACME domains and the certificate ordered for them | — |

## Credentials stay in the environment

The provider reads its connection from `PROXMOX_VE_ENDPOINT`, `PROXMOX_VE_API_TOKEN` (or
`PROXMOX_VE_USERNAME` and `PROXMOX_VE_PASSWORD`) and `PROXMOX_VE_INSECURE`, so the calling
configuration needs no `provider` block. API tokens and users live in the cluster's shared
configuration, so one token works against every node.

## ACME accounts need `root@pam`

Proxmox VE lets only `root@pam` register an ACME account, and an API token never counts as
`root@pam`, even one of root's own (its identity is `root@pam!<token>`); the API answers
`Permission check failed (user != root@pam)`. There is no account module: register the account once,
in the web interface or with `pvenode acme account register`, and refer to it by name. Plugins and
certificates work with a token that has `Sys.Modify`.

## Plugin credentials are write-only

`proxmox-res-ve-acme-dns-plugin` sends `data` through the provider's write-only argument, so the DNS
provider's credentials never reach plan or state. A write-only value cannot be compared with what the
cluster holds, so `data_version` is required with it: bump it, or derive it from whatever changes with
the credentials, such as their secret's version, and the next apply sends them again.

## One certificate per node, no wildcards

Each node orders its own certificate with its own key and installs it for the web interface, which
restarts `pveproxy`; Proxmox VE renews it on the node before it expires. Proxmox VE rejects wildcard
domains, so a name every node must answer for, such as a cluster address behind a load balancer, goes
on every node's certificate next to the node's own name. Keep each node's set of names distinct: a CA
such as Let's Encrypt limits how often the very same set can be issued.
