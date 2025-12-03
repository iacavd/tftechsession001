# ---------------------------------------------------------------------------
# Outputs make it easy to verify values in the Azure DevOps logs
# ---------------------------------------------------------------------------

output "resource_group_name" {
  description = "Name of the created resource group."
  value       = module.resource_group.name
}

output "virtual_machine_public_ip" {
  description = "Public IP address assigned to the VM (used for RDP)."
  value       = module.public_ip.ip_address
}

output "virtual_machine_name" {
  description = "Computed VM name."
  value       = module.virtual_machine.name
}
