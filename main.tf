# ── Keystone: the link level interface policy ────────────────────────────────
# The link level interface policy (fabricHIfPol) is a fabric access policy created
# directly under the fixed uni/infra container; its id is the Distinguished Name
# uni/infra/hintfpol-{name}. It takes no parent DN — unlike tenant-scoped objects,
# fabricHIfPol has no separate parent module to compose under. `name` is immutable
# — a change forces a new policy. The policy is applied to interfaces indirectly,
# by reference from a leaf/spine interface policy group.
resource "aci_link_level_interface_policy" "this" {
  name = var.link_level_interface_policy.name

  # Physical-layer behavior. link_debounce / port_delay are numeric millisecond
  # values surfaced as `number` for ergonomics and rendered to the provider's
  # string-typed arguments.
  auto_negotiation    = var.link_level_interface_policy.auto_negotiation
  speed               = var.link_level_interface_policy.speed
  fec_mode            = var.link_level_interface_policy.fec_mode
  physical_media_type = var.link_level_interface_policy.physical_media_type
  emi_retrain         = var.link_level_interface_policy.emi_retrain
  link_debounce       = tostring(var.link_level_interface_policy.link_debounce)
  port_delay          = tostring(var.link_level_interface_policy.port_delay)

  # Metadata tail.
  annotation  = var.link_level_interface_policy.annotation
  name_alias  = var.link_level_interface_policy.name_alias
  description = var.link_level_interface_policy.description
  owner_key   = var.link_level_interface_policy.owner_key
  owner_tag   = var.link_level_interface_policy.owner_tag

  # ACI metadata lists (tagAnnotation / tagTag). Accepted as {key = value} maps for
  # ergonomics and converted to the provider's {key, value} object shape. Left
  # unmanaged (null) when empty so the module never fights provider-computed state.
  annotations = length(var.link_level_interface_policy.annotations) > 0 ? [
    for k, v in var.link_level_interface_policy.annotations : { key = k, value = v }
  ] : null
  tags = length(var.link_level_interface_policy.tags) > 0 ? [
    for k, v in var.link_level_interface_policy.tags : { key = k, value = v }
  ] : null
}
