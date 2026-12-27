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
| [`proxmox-res-ve-acme-account`](../../src/modules/proxmox-res-ve-acme-account/) | A cluster-wide account with an ACME CA, which certificate orders refer to by name | — |
| [`proxmox-res-ve-acme-dns-plugin`](../../src/modules/proxmox-res-ve-acme-dns-plugin/) | A cluster-wide DNS-01 challenge plugin, with write-only credentials | — |
| [`proxmox-res-ve-acme-certificate`](../../src/modules/proxmox-res-ve-acme-certificate/) | One node's ACME domains and the certificate ordered for them | — |
| [`proxmox-ptn-ve-apt-repository-collection`](../../src/modules/proxmox-ptn-ve-apt-repository-collection/) | One node's package repositories, enabled or disabled by handle or by file and index | — |
| [`proxmox-ptn-ve-no-subscription-nag-disable`](../../src/modules/proxmox-ptn-ve-no-subscription-nag-disable/) | One node's web interface without the "No valid subscription" dialog, kept that way across updates | — |
| [`proxmox-res-ve-storage-directory`](../../src/modules/proxmox-res-ve-storage-directory/) | A cluster-wide storage backed by a directory on each node | — |

## Credentials stay in the environment

The provider reads its connection from `PROXMOX_VE_ENDPOINT`, `PROXMOX_VE_API_TOKEN` (or
`PROXMOX_VE_USERNAME` and `PROXMOX_VE_PASSWORD`) and `PROXMOX_VE_INSECURE`, so the calling
configuration needs no `provider` block. API tokens and users live in the cluster's shared
configuration, so one token works against every node. A `root@pam` password is checked by each
node's own PAM, so it must be the same on every node the endpoint can reach.

## ACME accounts need `root@pam`

Proxmox VE lets only `root@pam` register or change an ACME account, and an API token never counts as
`root@pam`, even one of root's own (its identity is `root@pam!<token>`); the API answers
`Permission check failed (user != root@pam)`. `proxmox-res-ve-acme-account` therefore needs the
provider logged in with `PROXMOX_VE_USERNAME=root@pam` and `PROXMOX_VE_PASSWORD`. Plugins and
certificates work with a token that has `Sys.Modify`.

Proxmox VE can change only an account's contact. A change to its name, directory, terms of service or
External Account Binding replaces the account, and deleting one deactivates it at the CA, which cannot
be undone. To manage an account registered in the web interface, import it by name with `directory`
and `tos` exactly as the account holds them, and leave the EAB pair unset: it is never read back. The
API can return no contact for an existing account, so the first apply after an import may set
`contact` in place.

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

## Repositories are per node and never removed

Package repositories live in each node's own `/etc/apt/sources.list.d`, not in the cluster's shared
configuration, so `proxmox-ptn-ve-apt-repository-collection` runs once per node. The API can add a
standard repository and switch any entry on or off, but cannot remove one, and the provider's delete
only forgets it: disable an entry before dropping it from the inputs.

A cluster without a subscription disables `enterprise` and enables `no-subscription` in
`standard_repositories`. Adding a standard repository that is already configured only re-enables it,
so listing `enterprise` in order to disable it is safe.

The provider resolves Ceph handles only for releases it knows, up to Squid as of 0.127, while Proxmox VE
9.3 installs Ceph Tentacle. Address those entries in `repositories` by file and index instead, such as
`/etc/apt/sources.list.d/ceph.sources` at index 0 for the Tentacle enterprise entry the installer
writes. An entry must already exist there: `repositories` switches entries, it never adds them.

## Storages are defined once, filled per node

A storage's definition lives in the cluster's shared `/etc/pve/storage.cfg`, so
`proxmox-res-ve-storage-directory` runs once per cluster. Each node it is available on keeps its own
copy of the directory, so files such as snippets are uploaded to every node that needs them.

`shared` defaults to `false`, as in Proxmox VE, where the provider's own default is `true`. Set it only
for a directory that really is the same on every node, such as a mounted network share: marking a
local directory shared makes Proxmox VE assume a file uploaded to one node is on all of them.

## The subscription dialog is patched, not configured

No setting turns off the "No valid subscription" dialog, so
`proxmox-ptn-ve-no-subscription-nag-disable` edits the web interface's `proxmoxlib.js` on the node. A
script, uploaded to a `snippets` storage, makes
`checked_command` run the wrapped command at once instead of first asking for the subscription status;
other places that read the status, such as the repository view, are left alone. An apt hook in
`/etc/apt/apt.conf.d` runs the script after every package change, because an update of
`proxmox-widget-toolkit` restores the file.

The module needs two SSH logins as root: the provider's own, to upload the snippet, and the module's
`ssh` input, to write the hook and run the script once. Both run again only when the snippet is
created, after a change to the script or on a node reinstalled since the last apply. Nothing reads the
hook or the patched file back, so removing either by hand goes unnoticed. If a Proxmox VE update
reshapes `checked_command`, the script finds nothing to patch: an apply fails, while the hook fails
silently and the dialog returns.

Give a content type a storage of its own rather than adopting a built-in one such as `local`. A
module that owns `local` deletes its definition on destroy, and a cluster rebuilt without its state
has to import it before the first apply. A storage of your own is created from nothing.
