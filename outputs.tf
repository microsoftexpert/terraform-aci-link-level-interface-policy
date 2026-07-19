output "id" {
  description = <<-EOT
    Distinguished Name (DN) of the link level interface policy —
    uni/infra/hintfpol-{name}. This is the primary cross-module reference: pass
    it as the link-level-policy relation input to a leaf/spine interface policy
    group module.
  EOT
  value       = aci_link_level_interface_policy.this.id
}

output "name" {
  description = "The link level interface policy name (fabricHIfPol.name)."
  value       = aci_link_level_interface_policy.this.name
}
