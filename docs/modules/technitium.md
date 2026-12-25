# Technitium

Modules on two community providers that manage Technitium DNS Server through its HTTP API:
`darkhonor/technitium` for everything except DNS apps, which it does not manage, and
`ilijamt/technitium` for those (see [Apps use a second provider](#apps-use-a-second-provider)).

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
| [`technitium-res-dns-app`](../../src/modules/technitium-res-dns-app/) | A DNS app installed from a zip URL, and optionally its config; on `ilijamt/technitium` | — |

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

`darkhonor/technitium` reads its credentials from `TECHNITIUM_API_TOKEN`, or from `TECHNITIUM_USERNAME` and
`TECHNITIUM_PASSWORD`, and its TLS settings from `TECHNITIUM_CACERT`, `TECHNITIUM_TLS_SERVER_NAME`
and `TECHNITIUM_TLS_MIN_VERSION`. Its schema marks `server_url` required, so the calling
configuration needs a `provider` block that sets it; everything else can stay in the environment.
`TECHNITIUM_TLS_SERVER_NAME` verifies the server's certificate by name when the URL uses its address.

## Apps use a second provider

`darkhonor/technitium` has no resource for DNS apps, so `technitium-res-dns-app` is on
`ilijamt/technitium`. Both providers use the local name `technitium`, so a configuration holds
modules from one of them only; keep apps in a configuration of their own.

`ilijamt/technitium` reads `TECHNITIUM_HOST`, `TECHNITIUM_TOKEN` (or `TECHNITIUM_USERNAME` and
`TECHNITIUM_PASSWORD`, the same names as above) and `TECHNITIUM_INSECURE`, and every setting is
optional, so no `provider` block is needed. It has no option to verify the certificate by another
name: put the certificate's name in `TECHNITIUM_HOST`, or turn verification off.

Apps are a cluster setting: installed on the Primary, an app and its config reach every node. The
config is set whole, replacing the app's `dnsApp.config`, so give every key the app reads. The
provider marks it sensitive, so plans show that it changes, not how; the configuration's own diff
is the place to review it.

Changing the URL updates the app in place and keeps its config. Changing the name, or destroying
the module, uninstalls the app, which deletes its folder with the config and any data the app keeps
there, such as a query log database. The config is set again after any change to the app, because
a reinstall deletes it.

## The providers are capped below their next major

Like the rest of the tree, every module here caps its provider below its next major:
`>= 1.3, < 2.0` for `darkhonor/technitium`, and `>= 0.1, < 1.0` for `ilijamt/technitium`. Each
module's floor is the first release with every setting it passes. `ilijamt/technitium` is still
below 1.0, where a breaking change bumps the minor, so read its release notes before a lock file
moves to a new minor.
