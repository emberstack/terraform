# DNS (RFC 2136)

Modules on `hashicorp/dns`, which writes records to any DNS server that accepts dynamic updates
([RFC 2136](https://datatracker.ietf.org/doc/html/rfc2136)), such as BIND, Knot DNS, PowerDNS,
Technitium DNS Server and Windows DNS. Use them for a server that has no provider of its own, or
for records that should not depend on one server's API.

Module names carry a platform segment, `dns-<kind>-rfc2136-<resource>`. The provider also has data
sources that only look names up; the segment marks the modules that write to a server.

## Modules

| Module | What it manages | Submodules |
|---|---|---|
| [`dns-ptn-rfc2136-zone-record-sets`](../../src/modules/dns-ptn-rfc2136-zone-record-sets/) | A, AAAA, CNAME and TXT record sets in an existing zone | — |

## A record set is owned whole

The provider's resources are record sets: every value a server holds for one name and type. A
refresh reads the whole set back, so a value another writer added there is drift, and the next
apply removes it. Destroying a set deletes every value at that name and type, whoever wrote it.

MEASURED against Technitium DNS Server 15.6.2 with provider 3.6.2: an address another client added
to a managed A set planned as a removal, and the apply removed it.

So `dns-ptn-rfc2136-zone-record-sets` takes one entry per name and type, holding all of its values,
and refuses two entries for the same pair. Keep a name and type that another writer adds values to,
such as external-dns or a second configuration, out of the module. This is the opposite of
`technitium-ptn-dns-zone-records`, which
[adds and removes only its own values](technitium.md#records-never-replace-what-others-wrote).

## Reads are ordinary lookups

The provider learns what a set holds by asking the update server for the name, signed with the
same key as its updates. It needs no zone transfer. It also cannot tell where an answer came from:
a server that answers from outside the zone returns that answer for a name the zone does not hold,
and Terraform takes those values for the set's.

MEASURED against a Technitium conditional forwarder zone: a non-recursive query for a name the
zone did not hold returned an answer from outside the zone. A name that exists nowhere reads as
missing, which is correct, so on such a zone manage only names that do not exist behind the
forwarder.

## The server decides what the key may change

The module manages records only. The zone, the TSIG key and the rule that says which names and
types the key may update belong to the server and are set there, such as `update-policy` in BIND
or a zone's dynamic update options in Technitium. An update the rule does not allow fails the
apply with the server's response code.

That rule is also the credential's reach. A key allowed one subtree and a few record types can
change nothing else, which a server's administrator API token cannot promise.

## Credentials stay in the environment

The provider reads its settings from the environment when the calling configuration has no
`provider` block, so none is needed:

| Variable | |
|---|---|
| `DNS_UPDATE_SERVER` | The server that receives the updates and answers the lookups |
| `DNS_UPDATE_PORT` | Its port; 53 when unset |
| `DNS_UPDATE_TRANSPORT` | `udp` (the default) or `tcp` |
| `DNS_UPDATE_KEYNAME` | The TSIG key's name with a trailing dot, such as `example-key.`; the provider refuses a name without it |
| `DNS_UPDATE_KEYALGORITHM` | Its algorithm, such as `hmac-sha256` |
| `DNS_UPDATE_KEYSECRET` | Its Base64 secret |

The provider can also sign with GSS-TSIG for a server that wants Kerberos, such as a Windows DNS
zone that takes secure updates only; its documentation lists those settings.

MEASURED against Technitium DNS Server 15.6.2: updates and signed lookups worked over both `udp`
and `tcp`, with an `hmac-sha256` key.

## Names and values lose their dots and quotes

The provider wants a trailing dot on the zone and on a CNAME's target, and no name at all for the
apex. The module takes the zone and names without the dot, `@` for the apex, and a CNAME target
with or without it.

TXT values are given without the surrounding quotes. The provider splits a value longer than 255
bytes into several strings and joins them again when it reads the set (MEASURED: a 302-character
value came back without a diff). It embeds each value in a quoted zone-file string, so the module
refuses a value containing a double quote or a backslash.

## Record types

The module wraps A, AAAA, CNAME and TXT. The provider also has MX, NS, PTR and SRV types, which the
module does not wrap yet, and no CAA type.

## The provider is capped below its next major

Like the rest of the tree, the module caps its provider below its next major: `>= 3.6, < 4.0`.
