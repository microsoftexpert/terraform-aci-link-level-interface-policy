# 💙 Cisco ACI **Link Level Interface Policy** Terraform Module

> Manage a Cisco ACI **link level interface policy** — a fabric access policy (class `fabricHIfPol`, DN `uni/infra/hintfpol-{name}`) controlling interface speed, auto-negotiation, FEC, physical media type, EMI retrain, and debounce/startup timers — as a typed, secure-by-default building block targeting `CiscoDevNet/aci ~> 2.20`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.3.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/CiscoDevNet%2Faci-~%3E%202.20-00BCEB?logo=cisco&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)

## 🧩 Overview

This module manages a single ACI link level interface policy and its metadata tail as one coherent,
secure-by-default unit:

- 🔌 **The link level interface policy** (`aci_link_level_interface_policy.this`) — a fabric access policy in
  the ACI Management Information Tree (MIT), addressed by the Distinguished Name `uni/infra/hintfpol-{name}`,
  that governs the physical-layer behavior of the leaf/spine interface it is eventually bound to.
- ⚡ **Physical-layer controls** — `auto_negotiation`, `speed`, `fec_mode` (forward error correction),
  `physical_media_type`, `emi_retrain`, and the `link_debounce` / `port_delay` timers.
- 🏷️ **The ACI metadata tail** — `annotation` (preserved as `orchestrator:terraform` so Terraform-managed
  objects are identifiable in APIC), `name_alias`, and `description`, plus `owner_key` / `owner_tag` and the
  `annotations` / `tags` key-value lists.
- 🔑 **Scope, not credentials** — the policy is a fabric-infra object created directly under `uni/infra` with
  no parent DN; authentication and the APIC URL are the caller's provider concern and are never module
  variables.

> 💡 **Why it matters:** interface-level physical behavior — auto-negotiation, forced speed, FEC — is a
> common source of link flaps and mismatched-neighbor issues in a fabric. A single, reviewable, versioned
> policy that leaves defaults at `inherit`/`auto` unless deliberately overridden keeps interface behavior
> predictable and auditable across the fabric's leaf/spine interface policy groups.

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support
in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules
actively maintained and continually improving. Thank you for being part of the community!

## 🗺️ Where this fits in the family

```mermaid
graph LR
  apic["Cisco APIC fabric (provider auth, out of band)"]:::ext
  llp["terraform-aci-link-level-interface-policy (this module)"]:::this
  fhip["aci_link_level_interface_policy - class fabricHIfPol - DN uni/infra/hintfpol-{name}"]:::keystone
  cdp["terraform-aci-cdp-interface-policy"]:::sib
  lldp["terraform-aci-lldp-interface-policy"]:::sib
  mcp["terraform-aci-mcp-interface-policy"]:::sib
  lacp["terraform-aci-lacp-policy"]:::sib
  lapg["terraform-aci-leaf-access-port-policy-group"]:::sib
  labpg["terraform-aci-leaf-access-bundle-policy-group"]:::sib
  sapg["terraform-aci-spine-access-port-policy-group"]:::sib

  apic -->|"provider configured by caller"| llp
  llp -->|"manages"| fhip
  llp -->|"policy id (DN)"| lapg
  llp -->|"policy id (DN)"| labpg
  llp -->|"policy id (DN)"| sapg
  cdp -->|"policy id (DN)"| lapg
  lldp -->|"policy id (DN)"| lapg
  mcp -->|"policy id (DN)"| lapg
  lacp -->|"policy id (DN)"| labpg

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef keystone fill:#0D274D,color:#fff,stroke:#0D274D;
  classDef sib fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef ext fill:#eeeeff,color:#333,stroke:#9999ff;
```

The link level interface policy is a fabric-infra object created directly under `uni/infra` — it takes no
parent DN. It emits an `id` (its DN, `uni/infra/hintfpol-{name}`) that leaf/spine interface policy group
modules consume, alongside sibling interface policies (CDP, LLDP, MCP, LACP, and others), when composing a
switch's interface behavior.

## 🧬 What this module builds

```mermaid
graph TD
  n["link_level_interface_policy.name (required, immutable)"]:::in
  phys["auto_negotiation / speed / fec_mode / physical_media_type / emi_retrain"]:::in
  timers["link_debounce / port_delay (ms, range-validated)"]:::in
  meta["annotation / name_alias / description / owner_key / owner_tag"]:::in
  at["annotations / tags (key/value maps)"]:::in
  this["aci_link_level_interface_policy.this (keystone, fabricHIfPol)"]:::this
  oid["output: id (DN uni/infra/hintfpol-{name})"]:::out
  onm["output: name"]:::out

  n --> this
  phys --> this
  timers --> this
  meta --> this
  at --> this
  this --> oid
  this --> onm

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef in fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef out fill:#eeeeff,color:#333,stroke:#9999ff;
```

**Resource inventory**

| Resource | Name | Cardinality | Role |
|---|---|---|---|
| `aci_link_level_interface_policy` | `this` | 1 (keystone) | The link level interface policy / physical-layer access policy (`fabricHIfPol`). |

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.3.0` (uses `optional()` object defaults) |
| Provider | `CiscoDevNet/aci ~> 2.20` |
| Provider block | **None in this module** — the caller configures and authenticates the provider (username/password, X.509 signature, or login domain) out of band. |
| Scope | None — the policy is created directly under the fabric's `uni/infra` container (no parent DN). |

**Schema notes that bite** (verified against the live provider schema):

- 🔒 **`link_level_interface_policy.name` is immutable.** Changing it forces replacement — any interface
  policy group still referencing the old DN by relation must be reconciled.
- ℹ️ **`aci_link_level_interface_policy` is a migrated (plugin-framework) resource** in this provider line.
  `annotations` and `tags` are typed `{ key, value }` set attributes, assigned with `=`, not HCL `block {}`
  stanzas.
- ⚠️ **No `parent_dn` (or `tenant_dn`) argument exists on this resource at all.** Unlike tenant-scoped
  objects, `fabricHIfPol` is created directly under the fixed `uni/infra` container from `name` alone — this
  module intentionally exposes no parent DN variable.
- ⚠️ **`link_debounce` (0-5000 ms) and `port_delay` (0-10000 ms) are provider string-typed arguments** even
  though they represent integer millisecond values. This module surfaces them as `number`, range-validates
  them at plan time, and converts to string before they reach the resource.
- ℹ️ **Every enum field is a closed set enforced by the provider** — `auto_negotiation` (`off` / `on` /
  `on-enforce`), `speed` (twelve discrete rates plus `auto` / `inherit`), `fec_mode` (eight modes including
  `inherit`), `physical_media_type` (`auto` / `sfp-10g-tx`), and `emi_retrain` (`disable` / `enable`) — all
  validated here against the values confirmed live against the provider.
- ℹ️ **`annotation` (singular) and `annotations` (plural) are different fields.** `annotation` is the single
  orchestrator marker (defaults to `orchestrator:terraform`); `annotations` is the separate user-defined
  tagAnnotation list. This module manages both.
- ℹ️ **The policy has no effect on its own.** It only changes interface behavior once bound into a leaf/spine
  (or access/leaf-access-port/spine-access-port) interface policy group — a separate module's concern.

## 🔑 Required APIC Roles & Privileges

Scope the caller's APIC login to the least privilege this module needs:

- **Create / modify / delete the policy:** the `admin` role, or a custom role with **fabric-infra-policy**
  (access policy) **write** privilege scoped to the `all` (or an appropriately delegated infrastructure)
  security domain. Interface policies are fabric-wide access-policy objects, not tenant-scoped.
- **Reference from a policy group:** **read** on this policy for whichever role manages the leaf/spine
  interface policy groups that bind it.

The module never sees a credential — authentication is a provider/caller concern supplied out of band (e.g.
`ACI_USERNAME` / `ACI_PASSWORD`, or `ACI_PRIVATE_KEY` / `ACI_CERT_NAME` for signature-based auth).

## Cisco ACI Prerequisites

- A reachable Cisco APIC (`ACI_URL`) whose version is compatible with the `~> 2.20` provider, with the
  provider configured and authenticated by the caller.
- In production, the provider should be configured with `insecure = false` and proper CA trust — the
  provider's own default (`insecure = true`, skip TLS verification) is not a safe steady state.
- No parent object is required beyond the fabric's built-in `uni/infra` container, which always exists on a
  running APIC.
- To take effect on an interface, the policy's DN must be bound into a leaf/spine interface policy group —
  out of this module's scope, but a prerequisite for the policy to influence anything.

## 📁 Module Structure

```
terraform-aci-link-level-interface-policy/
├── providers.tf     # terraform{} + required_providers (aci ~> 2.20); no provider block
├── variables.tf     # the link_level_interface_policy object — deeply typed, secure defaults, heredoc schema, validations
├── main.tf          # aci_link_level_interface_policy.this (keystone) + physical-layer knobs + metadata tail
├── outputs.tf       # id (the DN) first, then name
├── README.md        # this document
├── SCOPE.md         # cross-module contract (scope, consumes/emits, roles, prerequisites)
├── LICENSE          # MIT
└── .gitignore       # canonical library ignore set
```

## ⚙️ Quick Start

```hcl
# The caller configures the provider (authentication is out of band).
provider "aci" {
  # username / password, or private_key + cert_name for signature auth;
  # url = "https://apic.example.com"; set insecure = false in production.
}

module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"

  link_level_interface_policy = {
    name = "leaf-100g-default"
  }
}

output "link_level_policy_dn" {
  value = module.link_level_policy.id # pass to a leaf/spine interface policy group module
}
```

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Typical source |
|---|---|---|
| `link_level_interface_policy` | `object({...})` | caller (name + physical-layer posture + metadata tail) |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Link level interface policy DN (`uni/infra/hintfpol-{name}`) — primary reference | leaf/spine interface policy group modules (as the link-level-policy relation) |
| `name` | Policy name | composition / audit |

## 📚 Example Library

<details><summary><strong>1 · Minimal — a link level policy with secure defaults</strong></summary>

```hcl
module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"

  link_level_interface_policy = {
    name = "leaf-default"
  }
}
```

> 💡 The minimal call creates only the policy. Auto-negotiation is on, `speed` and `fec_mode` stay at
> `inherit`, `physical_media_type` stays `auto`, and `annotation` is preserved as `orchestrator:terraform` —
> nothing overrides an interface's existing physical-layer behavior.
</details>

<details><summary><strong>2 · Description and GUI alias</strong></summary>

```hcl
module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"

  link_level_interface_policy = {
    name        = "leaf-default"
    name_alias  = "Leaf Default Link Policy"
    description = "Default link-level policy for standard leaf-facing interfaces"
  }
}
```

> ℹ️ `name_alias` is a display alias shown in the APIC GUI; `name` remains the immutable identity encoded in
> the DN.
</details>

<details><summary><strong>3 · A custom annotation marker</strong></summary>

```hcl
module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"

  link_level_interface_policy = {
    name       = "leaf-default"
    annotation = "orchestrator:terraform:network-platform"
  }
}
```

> 🔒 Keep the `orchestrator:terraform` prefix so Terraform-managed objects stay identifiable in APIC. This
> suite defaults `annotation` to `orchestrator:terraform`; override it only to extend, not to erase, that
> marker.
</details>

<details><summary><strong>4 · User metadata via the annotations (tagAnnotation) list</strong></summary>

```hcl
module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"

  link_level_interface_policy = {
    name = "leaf-default"
    annotations = {
      "cost-center" = "CC-4021"
      "environment" = "production"
      "owner"       = "network-platform"
    }
  }
}
```

> ℹ️ `annotations` is given as an ergonomic `{ key = value }` map and rendered as the ACI `tagAnnotation`
> `{key, value}` list. Keys are unique by construction.
</details>

<details><summary><strong>5 · Classification tags (tagTag) list</strong></summary>

```hcl
module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"

  link_level_interface_policy = {
    name = "leaf-default"
    tags = {
      "tier" = "gold"
      "role" = "leaf-facing"
    }
  }
}
```

> ℹ️ `tags` maps to the ACI `tagTag` list — use it for classification/labeling distinct from the free-form
> `annotations`.
</details>

<details><summary><strong>6 · Ownership and correlation keys</strong></summary>

```hcl
module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"

  link_level_interface_policy = {
    name      = "leaf-default"
    owner_key = "cmdb-9931"
    owner_tag = "provisioned-by-network-automation"
  }
}
```

> ℹ️ `owner_key` and `owner_tag` let external systems correlate this object with their own records — neither
> carries security posture.
</details>

<details><summary><strong>7 · Forcing a fixed speed on a DCI/uplink interface</strong></summary>

```hcl
module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"

  link_level_interface_policy = {
    name  = "spine-uplink-100g"
    speed = "100G"
  }
}
```

> ⚠️ Forcing `speed` away from `inherit` overrides whatever the interface/transceiver would otherwise
> negotiate. Use only where the far-end speed is known and fixed (e.g. a DCI link or fixed-speed transceiver).
</details>

<details><summary><strong>8 · Strict auto-negotiation enforcement</strong></summary>

```hcl
module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"

  link_level_interface_policy = {
    name             = "leaf-strict-autoneg"
    auto_negotiation = "on-enforce"
  }
}
```

> ℹ️ `on-enforce` requires the link partner to also auto-negotiate; use where mismatched manual
> speed/duplex configuration on the peer is a known risk.
</details>

<details><summary><strong>9 · Explicit forward error correction for long-haul optics</strong></summary>

```hcl
module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"

  link_level_interface_policy = {
    name     = "spine-25g-fec"
    speed    = "25G"
    fec_mode = "cl74-fc-fec"
  }
}
```

> 💡 Some optics/cable combinations require a specific FEC mode to link up reliably at higher speeds; verify
> against the transceiver's data sheet before overriding `inherit`.
</details>

<details><summary><strong>10 · Explicit physical media type for a copper transceiver</strong></summary>

```hcl
module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"

  link_level_interface_policy = {
    name                = "leaf-copper-10g"
    speed               = "10G"
    physical_media_type = "sfp-10g-tx"
  }
}
```

> ℹ️ `physical_media_type` is `auto` by default; set it explicitly only when the platform cannot reliably
> auto-detect the installed transceiver type.
</details>

<details><summary><strong>11 · Enabling EMI retrain in an EMI-prone environment</strong></summary>

```hcl
module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"

  link_level_interface_policy = {
    name        = "leaf-emi-retrain"
    emi_retrain = "enable"
  }
}
```

> ⚠️ `emi_retrain` is `disable` by default. Enable it only where electromagnetic interference has been
> observed causing link instability — it is not a general-purpose setting.
</details>

<details><summary><strong>12 · Tuning debounce and port-delay timers for a fast-converging uplink</strong></summary>

```hcl
module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"

  link_level_interface_policy = {
    name          = "spine-fast-converge"
    link_debounce = 0
    port_delay    = 0
  }
}
```

> ⚠️ Reducing `link_debounce` below the provider default (100 ms) makes the interface report link-up/down
> events faster but more sensitive to transient flaps. Validate against the fabric's link-flap monitoring
> policy before deploying broadly.
</details>

<details><summary><strong>13 · Least-privilege operating model (documentation variant)</strong></summary>

```hcl
# Configure the provider with a login scoped to fabric access-policy management only —
# not a full fabric-wide admin — for day-2 changes to interface policies.
provider "aci" {
  # username    = "svc-infra-policy-admin"  # a custom role with fabric-infra-policy write
  # private_key = var.apic_private_key       # signature auth avoids login-rate limits
  # cert_name   = "terraform-cert"
  # url         = "https://apic.example.com"
  # insecure    = false
}

module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"
  link_level_interface_policy = { name = "leaf-default" }
}
```

> 🔒 Interface access policies are fabric-wide objects; scope the login to a role with
> fabric-infra-policy write privilege rather than a blanket `admin` login. Prefer signature-based (X.509)
> auth for automation to avoid APIC login-rate thresholds.
</details>

<details><summary><strong>14 · Many link-level policies from one definition (caller-side for_each)</strong></summary>

```hcl
locals {
  link_level_policies = {
    "leaf-default"       = { name = "leaf-default" }
    "leaf-copper-10g"    = { name = "leaf-copper-10g", speed = "10G", physical_media_type = "sfp-10g-tx" }
    "spine-uplink-100g"  = { name = "spine-uplink-100g", speed = "100G" }
  }
}

module "link_level_policies" {
  source   = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"
  for_each = local.link_level_policies

  link_level_interface_policy = each.value
}

output "link_level_policy_dns" {
  value = { for k, m in module.link_level_policies : k => m.id }
}
```

> 💡 Instantiate the module with `for_each` to manage a fleet of link-level policies from a single, auditable
> map.
</details>

<details><summary><strong>15 · 🏗️ End-to-end composition — link level policy → leaf access port policy group → leaf interface profile</strong></summary>

```hcl
provider "aci" {
  # configured + authenticated by the caller; insecure = false in production
}

# 1) The link-level policy — reusable physical-layer posture for a class of interfaces.
module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"
  link_level_interface_policy = {
    name = "leaf-server-facing"
  }
}

# 2) A sibling CDP interface policy, composed alongside it.
module "cdp_policy" {
  source              = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"
  cdp_interface_policy = { name = "cdp-enabled" }
}

# 3) A leaf access port policy group binding both interface policies.
module "leaf_access_port_policy_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-leaf-access-port-policy-group.git?ref=v1.0.0"

  leaf_access_port_policy_group = {
    name = "server-facing-ppg"
    relation_to_link_level_policy = { link_level_interface_policy_dn = module.link_level_policy.id }
    relation_to_cdp_interface_policy = { cdp_interface_policy_dn = module.cdp_policy.id }
  }
}

# 4) A leaf interface profile referencing the policy group against a physical port selector.
module "leaf_interface_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-leaf-interface-profile.git?ref=v1.0.0"

  leaf_interface_profile = {
    name = "server-facing-profile"
  }
  # Port selectors bound to module.leaf_access_port_policy_group.id are configured by that module's own
  # selector inputs, per its SCOPE.md contract.
}

output "link_level_policy_dn" { value = module.link_level_policy.id }
```

> 🏗️ One link-level policy in; a reusable, versioned physical-layer posture out. The interface policy group
> module is the composition point where this policy joins its siblings (CDP, LLDP, LACP, MCP, …) before being
> applied to physical ports through an interface profile.
</details>

## 📥 Inputs

| Name | Type | Required | Default | Description |
|---|---|:--:|---|---|
| `link_level_interface_policy` | `object({...})` | ✅ | — | The policy: `name` (required, immutable) plus the physical-layer knobs and the metadata tail. |

<details><summary><strong>Full input schema (from <code>variables.tf</code>)</strong></summary>

```hcl
variable "link_level_interface_policy" {
  type = object({
    name                = string                                     # REQUIRED, immutable (force-new), 1-64 chars
    auto_negotiation    = optional(string, "on")                     # off | on | on-enforce
    speed               = optional(string, "inherit")                # 100M|1G|2.5G|5G|10G|25G|40G|50G|100G|200G|400G|auto|inherit
    fec_mode            = optional(string, "inherit")                # auto-fec|cl74-fc-fec|cl91-rs-fec|cons16-rs-fec|disable-fec|ieee-rs-fec|inherit|kp-fec
    physical_media_type = optional(string, "auto")                   # auto | sfp-10g-tx
    emi_retrain         = optional(string, "disable")                # disable | enable
    link_debounce       = optional(number, 100)                      # milliseconds, 0-5000
    port_delay          = optional(number, 0)                        # milliseconds, 0-10000
    annotation          = optional(string, "orchestrator:terraform") # ACI annotation marker (kept identifiable)
    name_alias          = optional(string, null)                     # GUI display alias
    description         = optional(string, null)                     # free-form description
    owner_key           = optional(string, null)                     # client correlation key
    owner_tag           = optional(string, null)                     # client correlation tag
    annotations         = optional(map(string), {})                  # tagAnnotation {key,value} pairs as a {key = value} map
    tags                = optional(map(string), {})                  # tagTag {key,value} pairs as a {key = value} map
  })
  # validation: name is 1-64 chars and matches ^[a-zA-Z0-9_.:-]+$ (ACI naming rules);
  # every enum field validated against the live provider schema; link_debounce and
  # port_delay range-validated (0-5000 / 0-10000 respectively)
}
```

</details>

## 🧾 Outputs

| Output | Description | Notes |
|---|---|---|
| `id` | Link level interface policy Distinguished Name (`uni/infra/hintfpol-{name}`) | Primary cross-module reference — pass to a leaf/spine interface policy group's link-level-policy relation. |
| `name` | Policy name | For composition / audit. |

## 🧠 Architecture Notes

- **One keystone, no children.** `aci_link_level_interface_policy.this` is the single resource. The policy
  is a reusable physical-layer posture; the object that actually applies it to an interface (a leaf/spine
  interface policy group) is owned by its own module and references this policy by DN — keeping this module
  small and composable.
- **No parent DN by design.** Unlike tenant-scoped objects, `fabricHIfPol` lives directly under the fabric's
  fixed `uni/infra` container and exposes no `parent_dn`/`tenant_dn` argument at all — this module correctly
  takes no parent variable, unlike composite modules that wire a `tenant_dn` into their keystone.
- **Migrated (plugin-framework) shape.** `annotations` and `tags` are typed attributes, not HCL blocks. The
  module accepts them as `{ key = value }` maps and converts each to the provider's `[{ key, value }]` list
  form — ergonomic for callers, faithful to the schema for the provider.
- **Numeric timers modeled as `number`.** `link_debounce` and `port_delay` are provider string-typed
  arguments; this module types them as `number`, range-validates them at plan time, and converts with
  `tostring()` in `main.tf` so the contract stays typed rather than an unconstrained string.
- **Unmanaged when empty.** When `annotations` / `tags` are empty the module passes `null` rather than an
  empty list, so it never fights provider-computed state or produces a spurious diff.
- **Immutable identity.** `link_level_interface_policy.name` is force-new: a rename destroys and recreates
  the policy. The two `validation` blocks reject names that violate the ACI length/character rules at plan
  time, not apply time.
- **Secure by omission.** The minimal call preserves the `orchestrator:terraform` annotation and leaves every
  physical-layer knob at its non-intrusive default (`inherit`/`auto`/`on`/`disable`) — nothing overrides
  existing interface behavior by default.

## 🧱 Design Principles

| Concern | Secure default | How to opt out (deliberately) |
|---|---|---|
| `link_level_interface_policy.annotation` | `orchestrator:terraform` — Terraform-managed objects stay identifiable in APIC | Extend the marker (e.g. add a team suffix); do not blank it. |
| `speed` / `fec_mode` | `inherit` — no forced override of existing physical-layer negotiation | Set an explicit value only when the far-end/transceiver requires it. |
| `physical_media_type` | `auto` — media type auto-detected | Set explicitly only when the platform cannot reliably auto-detect. |
| `emi_retrain` | `disable` — no unnecessary retraining | Enable only in confirmed EMI-prone environments. |
| `link_debounce` / `port_delay` | Provider defaults (`100` ms / `0` ms) — standard flap protection | Tune only with a validated need (e.g. faster convergence on a monitored uplink). |
| `annotations` / `tags` | `{}` — no user metadata managed, no spurious diffs | Populate the maps explicitly. |
| Transport (provider) | This suite instructs callers to set `insecure = false` with CA trust | The provider default is `insecure = true`; do not keep it as a steady state. |
| Secrets | None accepted or emitted | n/a — the policy carries no secret material; credentials are provider config. |

## 🚀 Runbook

```bash
# From the module directory (offline, no credentials, no backend):
terraform init -backend=false
terraform validate
terraform fmt -check
```

- Pin the module by immutable tag: `?ref=v1.0.0` — never a branch.
- This module is plan-only from the library's perspective. A human runs `terraform plan` / `apply` against a
  sub-production APIC from their own pipeline, with a login scoped to the permissions above. No cloud apply
  happens here.

## 🧪 Testing

The offline proof gate for this module:

- ✅ `terraform validate` — parses the module, resolves the `link_level_interface_policy` object type, runs
  every `name`/enum/range validation, and confirms every argument exists in the provider schema.
- ✅ `terraform fmt -check` — canonical formatting.
- ⛔ **Not exercised offline** (only a real `plan` / `apply` against an APIC covers these): whether a chosen
  `speed` / `fec_mode` combination is actually supported by the installed transceiver, APIC-side name-
  collision checks, and the computed DN returned as `id`.

## 💬 Example Output

```text
$ terraform output
id   = "uni/infra/hintfpol-leaf-default"
name = "leaf-default"
```

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `link_level_interface_policy.name must be 1-64 characters` | Name is empty or too long | Use a 1-64 character name. |
| `link_level_interface_policy.name may contain only letters, digits, and the characters _ . : -` | Name has spaces or unsupported characters | Remove spaces/special characters (ACI naming rules). |
| `link_level_interface_policy.speed must be one of: ...` | An unsupported speed string was passed | Use one of the validated values (e.g. `10G`, `25G`, `auto`, `inherit`). |
| `link_level_interface_policy.link_debounce must be between 0 and 5000` | Value out of range | Use a value from 0-5000 milliseconds. |
| Changing `name` wants to destroy/recreate the policy | `name` is immutable (force-new) | Treat a rename as a migration; reconcile any interface policy group still referencing the old DN. |
| Policy exists but interface behavior is unchanged | The policy is not yet bound into an interface policy group | Reference this policy's `id` from the leaf/spine interface policy group module. |
| `Post ... 401` / authentication error | Provider not configured or wrong credentials | Configure the `aci` provider with valid credentials and `url`; prefer signature auth for automation. |
| TLS verification error against the APIC | `insecure = false` (correct) but no CA trust | Install the APIC's CA chain in the caller's trust store rather than reverting to `insecure = true`. |

## 🔗 Related Docs

- Cisco ACI provider — [`aci_link_level_interface_policy`](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/link_level_interface_policy)
- Cisco ACI provider — [provider configuration & authentication](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs)
- Cisco APIC object model — class `fabricHIfPol` (the link level interface access policy).
- Sibling modules: `terraform-aci-cdp-interface-policy`, `terraform-aci-lldp-interface-policy`,
  `terraform-aci-mcp-interface-policy`, `terraform-aci-lacp-policy`, `terraform-aci-leaf-access-port-policy-group`,
  `terraform-aci-leaf-access-bundle-policy-group`, `terraform-aci-spine-access-port-policy-group`,
  `terraform-aci-leaf-interface-profile`.
- This module's `SCOPE.md` — the cross-module contract.

---

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*
