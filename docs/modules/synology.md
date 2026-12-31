# Synology

Modules on the `emberstack/synology` provider, which manages Synology DSM through its Web API.

Module names carry a platform segment, `synology-<kind>-dsm-<resource>`, and the resource part
follows the provider's type name: `synology_terminal` is wrapped by `synology-res-dsm-terminal`.
A type that already starts with `dsm_` drops the repeat: `synology_dsm_update` is wrapped by
`synology-res-dsm-update`.

## Modules

| Module | What it manages | Submodules |
|---|---|---|
| [`synology-ptn-dsm-container-project`](../../src/modules/synology-ptn-dsm-container-project/) | A Container Manager project with its folder and a compose file the module writes, rebuilt in the same apply when the file changes; plain files such as a `Dockerfile`, and secret files such as an `env_file` (write-only), are written next to it | — |
| [`synology-res-dsm-acl`](../../src/modules/synology-res-dsm-acl/) | The explicit Windows ACL entries of one folder or file inside a shared folder, and whether it inherits its parent's | — |
| [`synology-res-dsm-appportal-reverse-proxy`](../../src/modules/synology-res-dsm-appportal-reverse-proxy/) | One reverse proxy rule of DSM's web server (Control Panel > Login Portal > Advanced > Reverse Proxy): the source it answers on, the destination it forwards to, custom headers, HSTS and an access control profile | — |
| [`synology-res-dsm-certificate`](../../src/modules/synology-res-dsm-certificate/) | A certificate imported into DSM with its chain, and the services it serves; the private key is write-only, new material is imported into the same certificate, and it can be made DSM's default | — |
| [`synology-res-dsm-fileservice-afp`](../../src/modules/synology-res-dsm-fileservice-afp/) | AFP, DSM's Apple Filing Protocol service | — |
| [`synology-res-dsm-fileservice-ftp`](../../src/modules/synology-res-dsm-fileservice-ftp/) | FTP and FTPS: DSM's FTP service, its ports, passive range, limits and encryption | — |
| [`synology-res-dsm-fileservice-nfs`](../../src/modules/synology-res-dsm-fileservice-nfs/) | NFS: DSM's NFS service and the highest protocol version it serves | — |
| [`synology-res-dsm-fileservice-rsync`](../../src/modules/synology-res-dsm-fileservice-rsync/) | rsync: DSM's rsync service and whether rsync accounts are used | — |
| [`synology-res-dsm-fileservice-sftp`](../../src/modules/synology-res-dsm-fileservice-sftp/) | SFTP, DSM's file transfer service over SSH | — |
| [`synology-res-dsm-fileservice-smb`](../../src/modules/synology-res-dsm-fileservice-smb/) | SMB: DSM's Windows file sharing service and its protocol, signing, encryption and compatibility settings | — |
| [`synology-res-dsm-fileservice-tftp`](../../src/modules/synology-res-dsm-fileservice-tftp/) | TFTP: DSM's TFTP service, its client range, permission and timeout | — |
| [`synology-res-dsm-fileservice-ws-discovery`](../../src/modules/synology-res-dsm-fileservice-ws-discovery/) | WS-Discovery, which lets Windows clients find DSM on the local network | — |
| [`synology-res-dsm-filestation-folder`](../../src/modules/synology-res-dsm-filestation-folder/) | A folder inside a shared folder; renamed or moved in place, deleted only when empty unless forced | — |
| [`synology-res-dsm-package`](../../src/modules/synology-res-dsm-package/) | A Package Center package installed from Synology's catalogue, and whether it runs | — |
| [`synology-res-dsm-package-settings`](../../src/modules/synology-res-dsm-package-settings/) | Package Center's settings: the automatic-update policy and desktop notifications | — |
| [`synology-res-dsm-power-hardware`](../../src/modules/synology-res-dsm-power-hardware/) | The fan speed mode and the LED brightness | — |
| [`synology-res-dsm-power-recovery`](../../src/modules/synology-res-dsm-power-recovery/) | Whether DSM starts again by itself when power returns after a power failure | — |
| [`synology-res-dsm-security-account-protection`](../../src/modules/synology-res-dsm-security-account-protection/) | Account Protection: locking an account out of a client after too many failed sign-ins | — |
| [`synology-res-dsm-security-autoblock`](../../src/modules/synology-res-dsm-security-autoblock/) | Auto Block: blocking an address after too many failed sign-ins | — |
| [`synology-res-dsm-share`](../../src/modules/synology-res-dsm-share/) | A shared folder on a volume, its recycle bin and, when set, its checksums, compression and quota; protected from deletion by default | — |
| [`synology-res-dsm-share-permissions`](../../src/modules/synology-res-dsm-share-permissions/) | Every explicit user and group permission on one shared folder, authoritatively | — |
| [`synology-res-dsm-storage-scrubbing-schedule`](../../src/modules/synology-res-dsm-storage-scrubbing-schedule/) | The data scrubbing schedule: how often, which storage spaces in which order, and in which hours | — |
| [`synology-res-dsm-terminal`](../../src/modules/synology-res-dsm-terminal/) | DSM's SSH and Telnet services: whether they run, the SSH port and the SSH algorithms | — |
| [`synology-res-dsm-time`](../../src/modules/synology-res-dsm-time/) | The time zone and the NTP server DSM sets its clock from | — |
| [`synology-res-dsm-time-server`](../../src/modules/synology-res-dsm-time-server/) | DSM's NTP service, which serves time to other devices | — |
| [`synology-res-dsm-update`](../../src/modules/synology-res-dsm-update/) | DSM's update policy and the schedule DSM installs updates on; it never installs anything itself | — |
| [`synology-res-dsm-user`](../../src/modules/synology-res-dsm-user/) | A local user with a write-only password, sent again whenever its version changes; protected from deletion by default | — |
| [`synology-res-dsm-webdsm-external-access`](../../src/modules/synology-res-dsm-webdsm-external-access/) | The host name and ports DSM puts in the links it generates (Control Panel > External Access > Advanced) | — |

## The provider is capped below 1.0

Like the rest of the tree, every module here caps the provider below its next major
(`>= 0.3, < 1.0`, `>= 0.4` for the modules on resources added in 0.4, and `>= 0.6` for
`synology-res-dsm-certificate`, whose `is_default` became settable in 0.6). Each module's floor is
the first release with every setting it passes.

The provider is still below 1.0, and while it is, a breaking change bumps its minor, so a minor
inside that range can break a configuration; its release notes list such changes under Breaking
Changes. Read them before a lock file moves to a new minor, and pin a minor in the calling
configuration when it must not move.

## Null means unmanaged

Settings resources manage a group of settings DSM keeps once, such as the SSH service. The provider
leaves a setting it is not given alone: state shows what DSM has, and the plan never changes it. The
modules keep that contract by defaulting every such input to `null`, so a caller manages only what it
sets. Don't give one a default to "complete" the interface: the default would overwrite whatever DSM
has on the first apply.

A settings resource always exists on DSM, so it is never created or deleted. Bring one under
management by importing it with the fixed ID its provider page names (`terminal` for the SSH
service), and plan to no changes before applying anything. Destroying it leaves DSM's settings as
they are.

## Credentials stay in the environment

The provider reads the DSM password only from `SYNOLOGY_PASSWORD` or the file named in
`SYNOLOGY_PASSWORD_FILE`, never from configuration, and every other provider setting has an
environment variable too. A caller can therefore configure the provider without a `provider` block.
Pin DSM's self-signed certificate with `SYNOLOGY_TLS_SPKI_SHA256` rather than turning verification
off.

## Container Manager builds images only under new tags

Container Manager builds a project with compose's classic builder, not BuildKit. Two consequences
for a service with a `build` section:

- `dockerfile_inline` is ignored, and the build fails looking for a `Dockerfile`. Write the
  Dockerfile as a file with `files` in `synology-ptn-dsm-container-project`; `build.context` may also
  point at a folder next to the project's.
- A build only builds an image whose tag is missing. When the Dockerfile or a build argument changes
  under the same tag, the project rebuilds but the containers are recreated from the old image. Put a
  hash of the build inputs in the tag, so that every change is a new tag and the compose file changes
  with it:

```hcl
locals {
  dockerfile = file("${path.module}/Dockerfile")
}

module "project" {
  source = "git::https://github.com/emberstack/terraform.git//src/modules/synology-ptn-dsm-container-project?ref=vX.Y.Z"

  name  = "app"
  path  = "/docker/app"
  files = { Dockerfile = local.dockerfile }
  compose_content = templatefile("${path.module}/compose.yaml", {
    tag = substr(sha256(local.dockerfile), 0, 12)
  })
}
```

`build.pull: true` re-checks the base image at each build. Images under old tags stay on DSM until
they are deleted.

## Serving DSM's own interface changes the provider's certificate

Binding `system`/`default` in `synology-res-dsm-certificate`, or importing new material into the
certificate serving it, changes the certificate on the HTTPS port the provider connects to, and DSM
restarts its web server during the apply. List the new key's pin next to the old one before that
apply: a pin ignores the host name, so the endpoint can stay as it is. A certificate whose key
changes at every renewal needs a new pin each time, so once it serves DSM, move to
`SYNOLOGY_CA_FILE` and an endpoint the certificate names. Providers up to 0.4.1 refuse to bind
`system`/`default` at all.

