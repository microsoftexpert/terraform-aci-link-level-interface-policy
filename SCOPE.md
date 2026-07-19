# SCOPE.md — terraform-aci-link-level-interface-policy

## Design intent

This module manages a single Cisco ACI **link level interface policy** (`aci_link_level_interface_policy`,
class `fabricHIfPol`, DN `uni/infra/hintfpol-{name}`) — a fabric access policy that controls the
physical-layer behavior of a leaf/spine interface: speed, auto-negotiation, forward error correction (FEC),
physical media type, EMI retrain, and the debounce/startup-delay timers. It is created directly under the
fabric's fixed `uni/infra` container rather than under a tenant or another access-policy object, so it takes
no parent DN. This module keeps the policy small, identifiable, and secure by default, and emits the
policy's DN for consumption by the interface/leaf policy-group modules that reference it.

## In scope

- `aci_link_level_interface_policy.this` — the link level interface policy (single keystone). Includes the
  physical-layer knobs (`auto_negotiation`, `speed`, `fec_mode`, `physical_media_type`, `emi_retrain`,
  `link_debounce`, `port_delay`), the metadata tail (`annotation`, `name_alias`, `description`, `owner_key`,
  `owner_tag`), and the `annotations` / `tags` key-value lists.

## Out of scope / consumed by DN

- The leaf/spine interface (or access/leaf-access/spine-access) policy group that references this policy —
  owned by its own module and consumes this policy's `id` (DN) by reference.
- Any other interface policy bound alongside this one in the same policy group (CDP, LLDP, LACP, MCP,
  storm-control, etc.) — each owned by its own module.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `link_level_interface_policy` | `object({...})` | caller (name + physical-layer posture + metadata tail) |

This policy is a fabric access object created directly under `uni/infra` — it takes **no** parent DN, and
it never takes credentials or the APIC URL (those are provider/caller configuration).

## 🔑 Required APIC Roles & Privileges

- **Create / modify / delete the policy:** the `admin` role, or a custom role with **fabric-infra-policy**
  (access policy) **write** privilege scoped to the `all` (or an appropriately delegated infrastructure)
  security domain. Interface policies are fabric-wide access-policy objects, not tenant-scoped.
- **Reference from a policy group:** **read** on this policy for whichever role manages the leaf/spine
  interface policy groups that bind it.

## Cisco ACI Prerequisites

- A reachable Cisco APIC (`ACI_URL`) whose version is compatible with the `~> 2.20` provider, with the
  provider configured and authenticated by the caller.
- In production, the provider should be configured with `insecure = false` and proper CA trust — the
  provider's own default (`insecure = true`, skip TLS verification) is not a safe steady state.
- No parent object is required beyond the fabric's built-in `uni/infra` container, which always exists on a
  running APIC. To take effect on an interface, the policy must be bound into a leaf/spine interface policy
  group, which is out of this module's scope.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | Link level interface policy DN (`uni/infra/hintfpol-{name}`) | leaf/spine interface policy group modules (as the link-level-policy relation) |
| `name` | Policy name | composition / audit |

## Provider gotchas

- `name` is immutable (force-new) — a change replaces the policy, and any policy group still referencing it
  by relation must be reconciled.
- `aci_link_level_interface_policy` is a migrated (plugin-framework) resource: `annotations` / `tags` are
  typed `{key, value}` set attributes, assigned with `=`, not HCL `block {}` stanzas.
- `link_debounce` (0-5000 ms) and `port_delay` (0-10000 ms) are provider **string**-typed arguments even
  though they represent integer millisecond values; this module surfaces them as `number` for ergonomics and
  range-validates them at plan time, converting to string before they reach the resource.
- The policy is created directly under `uni/infra` — there is no `parent_dn`/`tenant_dn` argument on this
  resource at all (unlike tenant-scoped objects), so this module intentionally exposes no parent DN variable.
- The policy has no effect until it is bound into a leaf/spine interface (or access/leaf-access-port /
  spine-access-port) policy group; `validate_relation_dn` (provider default `true`) fails apply from the
  referencing side if this policy's DN does not yet exist.

## Design decisions

- Per this module suite's standalone-keystone convention, the single resource is
  `aci_link_level_interface_policy.this` and the policy `id` (its DN) is emitted first for cross-module
  wiring.
- Per this suite's secure-by-default convention, the minimal call preserves the `orchestrator:terraform`
  annotation and leaves `speed` / `fec_mode` at `inherit` and `physical_media_type` at `auto` — nothing
  forces an override onto an interface's existing physical-layer behavior.
- Per this suite's type-is-the-contract convention, every closed enum (`auto_negotiation`, `speed`,
  `fec_mode`, `physical_media_type`, `emi_retrain`) is validated at plan time against the live provider
  schema, and `annotations` / `tags` are accepted as `{key = value}` maps and converted to the provider's
  list shape.
- Per this suite's scope convention, a fabric access object created directly under `uni/infra` takes no
  parent DN and no provider configuration — scope is the object's own DN, and authentication is the caller's
  concern.
