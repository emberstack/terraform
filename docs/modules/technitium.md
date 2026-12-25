# Technitium

Modules on the community `darkhonor/technitium` provider, which manages Technitium DNS Server
through its HTTP API.

Module names carry a platform segment, `technitium-<kind>-dns-<resource>`, and the resource part
follows the provider's type name: `technitium_cluster` is wrapped by `technitium-res-dns-cluster`.

## Modules

| Module | What it manages | Submodules |
|---|---|---|
| [`technitium-res-dns-cluster`](../../src/modules/technitium-res-dns-cluster/) | Technitium's native clustering, initialized with the provider's server as the Primary node; the cluster domain is permanent | — |
| [`technitium-res-dns-zone`](../../src/modules/technitium-res-dns-zone/) | A Primary or conditional forwarder zone, its catalog membership and a forwarder zone's forward targets | — |
| [`technitium-ptn-dns-zone-records`](../../src/modules/technitium-ptn-dns-zone-records/) | Records in an existing zone, so each group of records can live in its own configuration | — |
| [`technitium-res-dns-api-token`](../../src/modules/technitium-res-dns-api-token/) | A non-expiring API token for an existing user, optionally copied to a Key Vault secret | — |
| [`technitium-res-dns-tsig-key`](../../src/modules/technitium-res-dns-tsig-key/) | A TSIG key for signed dynamic updates and zone transfers, with a shared secret the caller supplies or the server generates | — |

## The cluster is never destroyed by Terraform

`technitium-res-dns-cluster` hardcodes `prevent_destroy`. The provider replaces the cluster when its
domain changes, because Technitium cannot rename one, and destroying the resource deletes the
cluster with its Primary and Catalog zones. A plan that would do either fails instead. To delete a
cluster, do it in Technitium and remove the resource from state.

Initialization also turns on HTTPS for the web service with a self-signed certificate when it has
none. Configure the certificate the Secondary nodes should see before initializing.

## Records never replace what others wrote

`technitium-ptn-dns-zone-records` (and `technitium-res-dns-zone` for forward targets) writes records with `overwrite = false`. The provider's default
replaces every record of the same name and type, so a record managed here would silently remove
the records another writer, such as dnsweaver, keeps under that name. With it off, Terraform adds
and removes only its own values.

## TSIG secrets come from the caller

`technitium-res-dns-tsig-key` takes the shared secret as an input, so it can come from wherever the
key's clients read it, such as a Key Vault secret; left null, the server generates one. The
provider has no write-only argument for it, so the secret is stored in state, marked sensitive. A
zone's dynamic-update policy, which names the key, the domains and the record types it may change,
is a zone option the provider does not manage.

## API tokens can only be copied out

Technitium generates an API token's value and returns it only when it creates the token, so
`technitium-res-dns-api-token` stores it in state and, given `key_vault_secret`, copies it to a vault
secret the way `entra-ptn-application-secret` does; it cannot take a value. The token carries its
user's permissions, and the provider sets no per-zone permissions, so a token for an administrator
can change everything the administrator can.

## Credentials stay in the environment

The provider reads its credentials from `TECHNITIUM_API_TOKEN`, or from `TECHNITIUM_USERNAME` and
`TECHNITIUM_PASSWORD`, and its TLS settings from `TECHNITIUM_CACERT`, `TECHNITIUM_TLS_SERVER_NAME`
and `TECHNITIUM_TLS_MIN_VERSION`. Its schema marks `server_url` required, so the calling
configuration needs a `provider` block that sets it; everything else can stay in the environment.
`TECHNITIUM_TLS_SERVER_NAME` verifies the server's certificate by name when the URL uses its address.

## The provider is capped below 2.0

Like the rest of the tree, every module here caps the provider below its next major
(`>= 1.3, < 2.0`). Each module's floor is the first release with every setting it passes.
