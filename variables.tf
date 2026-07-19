variable "link_level_interface_policy" {
  description = <<-EOT
    The ACI link level interface policy to manage (resource
    aci_link_level_interface_policy, class fabricHIfPol, DN
    uni/infra/hintfpol-{name}).

    A link level interface policy is a fabric access policy that controls the
    physical-layer behavior of a leaf/spine interface — speed, auto-negotiation,
    forward error correction, physical media type, and the debounce/startup-delay
    timers — before it is attached to a switch/interface via a policy group. It
    is created directly under the fabric's `uni/infra` container, so this module
    takes no parent DN. The minimal call (only `name`) produces the provider's
    safe, non-intrusive default posture: auto-negotiation on, speed and FEC left
    to `inherit` (no override forced onto the interface), EMI retrain disabled,
    and the standard debounce/port-delay timers — nothing that would silently
    change link behavior on an interface already in production.

    object({
      name                 = string                                     # REQUIRED. Policy name; immutable — a change forces replacement. 1-64 chars.
      auto_negotiation     = optional(string, "on")                     # off | on | on-enforce. Speed/duplex auto-exchange. On by default.
      speed                = optional(string, "inherit")                # 100M|1G|2.5G|5G|10G|25G|40G|50G|100G|200G|400G|auto|inherit. Inherit = no forced override.
      fec_mode             = optional(string, "inherit")                # auto-fec|cl74-fc-fec|cl91-rs-fec|cons16-rs-fec|disable-fec|ieee-rs-fec|inherit|kp-fec. Inherit by default.
      physical_media_type  = optional(string, "auto")                   # auto | sfp-10g-tx. Auto-detected by default.
      emi_retrain          = optional(string, "disable")                # disable | enable. Off by default; enable only in EMI-prone environments.
      link_debounce        = optional(number, 100)                      # Debounce interval in milliseconds, 0-5000. Provider default 100.
      port_delay           = optional(number, 0)                        # Interface startup delay in milliseconds, 0-10000. Provider default 0.
      annotation           = optional(string, "orchestrator:terraform") # ACI annotation marker; preserved so Terraform-managed objects are identifiable in APIC.
      name_alias           = optional(string, null)                     # Display alias shown in the APIC GUI.
      description          = optional(string, null)                     # Free-form description.
      owner_key            = optional(string, null)                     # Client key for entity correlation.
      owner_tag            = optional(string, null)                     # Client tag (e.g. who/what created the object).
      annotations          = optional(map(string), {})                  # ACI tagAnnotation {key,value} pairs, given as a {key = value} map. Empty manages none.
      tags                 = optional(map(string), {})                  # ACI tagTag {key,value} pairs, given as a {key = value} map. Empty manages none.
    })
  EOT

  type = object({
    name                = string
    auto_negotiation    = optional(string, "on")
    speed               = optional(string, "inherit")
    fec_mode            = optional(string, "inherit")
    physical_media_type = optional(string, "auto")
    emi_retrain         = optional(string, "disable")
    link_debounce       = optional(number, 100)
    port_delay          = optional(number, 0)
    annotation          = optional(string, "orchestrator:terraform")
    name_alias          = optional(string, null)
    description         = optional(string, null)
    owner_key           = optional(string, null)
    owner_tag           = optional(string, null)
    annotations         = optional(map(string), {})
    tags                = optional(map(string), {})
  })

  validation {
    condition     = length(var.link_level_interface_policy.name) >= 1 && length(var.link_level_interface_policy.name) <= 64
    error_message = "link_level_interface_policy.name must be 1-64 characters (the ACI managed-object name limit)."
  }

  validation {
    condition     = can(regex("^[a-zA-Z0-9_.:-]+$", var.link_level_interface_policy.name))
    error_message = "link_level_interface_policy.name may contain only letters, digits, and the characters _ . : - (ACI naming rules; no spaces)."
  }

  validation {
    condition     = contains(["off", "on", "on-enforce"], var.link_level_interface_policy.auto_negotiation)
    error_message = "link_level_interface_policy.auto_negotiation must be one of: off, on, on-enforce."
  }

  validation {
    condition = contains([
      "100G", "100M", "10G", "1G", "2.5G", "200G", "25G", "400G", "40G", "50G", "5G", "auto", "inherit"
    ], var.link_level_interface_policy.speed)
    error_message = "link_level_interface_policy.speed must be one of: 100G, 100M, 10G, 1G, 2.5G, 200G, 25G, 400G, 40G, 50G, 5G, auto, inherit."
  }

  validation {
    condition = contains([
      "auto-fec", "cl74-fc-fec", "cl91-rs-fec", "cons16-rs-fec", "disable-fec", "ieee-rs-fec", "inherit", "kp-fec"
    ], var.link_level_interface_policy.fec_mode)
    error_message = "link_level_interface_policy.fec_mode must be one of: auto-fec, cl74-fc-fec, cl91-rs-fec, cons16-rs-fec, disable-fec, ieee-rs-fec, inherit, kp-fec."
  }

  validation {
    condition     = contains(["auto", "sfp-10g-tx"], var.link_level_interface_policy.physical_media_type)
    error_message = "link_level_interface_policy.physical_media_type must be one of: auto, sfp-10g-tx."
  }

  validation {
    condition     = contains(["disable", "enable"], var.link_level_interface_policy.emi_retrain)
    error_message = "link_level_interface_policy.emi_retrain must be one of: disable, enable."
  }

  validation {
    condition     = var.link_level_interface_policy.link_debounce >= 0 && var.link_level_interface_policy.link_debounce <= 5000
    error_message = "link_level_interface_policy.link_debounce must be between 0 and 5000 (milliseconds)."
  }

  validation {
    condition     = var.link_level_interface_policy.port_delay >= 0 && var.link_level_interface_policy.port_delay <= 10000
    error_message = "link_level_interface_policy.port_delay must be between 0 and 10000 (milliseconds)."
  }
}
