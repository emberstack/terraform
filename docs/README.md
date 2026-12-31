# Documentation

Reference material for `emberstack/terraform` — a library of reusable, independently-versioned
Terraform modules for Azure, Entra ID, FortiGate, GitHub, Helm and Kubernetes.

| Guide | Read it when |
|---|---|
| [Usage](usage.md) | You want to consume a module from your own configuration |
| [Conventions](conventions.md) | You want to know how modules are named, laid out and styled |
| [Contributing](contributing.md) | You want to add or change a module |
| [Role assignments](role-assignments.md) | You are using a `role_assignments` input, or adopting a grant that already exists |

## Module reference

Each family guide explains how that provider family behaves — the patterns it follows, the quirks it
works around — and lists every module in it.

| Family | Provider |
|---|---|
| [Azure](modules/azure.md) | `Azure/azapi` |
| [CloudAMQP](modules/cloudamqp.md) | `cloudamqp/cloudamqp` |
| [DNS (RFC 2136)](modules/dns.md) | `hashicorp/dns` |
| [Entra ID](modules/entra.md) | `hashicorp/azuread` |
| [FortiGate](modules/fortios.md) | `fortinetdev/fortios` |
| [GitHub](modules/github.md) | `integrations/github` |
| [Helm](modules/helm.md) | `hashicorp/helm` |
| [Kubernetes](modules/kubernetes.md) | `hashicorp/kubernetes` |
| [Proxmox VE](modules/proxmox.md) | `bpg/proxmox` |
| [Synology](modules/synology.md) | `emberstack/synology` |
| [Technitium](modules/technitium.md) | `darkhonor/technitium`, `ilijamt/technitium` (apps) |

Nested submodules are documented alongside their parents.

## What these docs deliberately leave out

**Input and output tables are not reproduced here.** Every variable and output in the repository
carries a `description`, so `variables.tf` and `outputs.tf` already are the reference — and they
cannot drift from the code, because they *are* the code. Generated per-module pages would need a
generator and a CI check to keep them honest; `check-docs.py` verifies that every variable and output
*has* a description, not that a copy of it elsewhere still matches.

These docs cover what the code cannot state on its own: conventions, provider quirks, composition
patterns, and the reasoning behind decisions that look strange from the outside. For *"what inputs
does this module take"*, read the module.
