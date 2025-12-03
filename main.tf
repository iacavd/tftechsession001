# ---------------------------------------------------------------------------
# Core infrastructure for the Windows 11 training VM
# This example intentionally uses Azure Verified Modules (AVM) to demonstrate
# composable building blocks.
# ---------------------------------------------------------------------------

# Resource group
module "resource_group" {
  source  = "Azure/avm-res-resources-resourcegroup/azurerm"
  version = "0.3.0"

  name     = local.names.resource_group
  location = var.location
  tags     = local.tags
}

# Storage account for diagnostics
module "storage_account" {
  source  = "Azure/avm-res-storage-storageaccount/azurerm"
  version = "0.2.0"

  name                       = substr(local.names.storage, 0, 24) # storage account names must be 3-24 and globally unique
  location                   = module.resource_group.location
  resource_group_name        = module.resource_group.name
  account_tier               = "Standard"
  account_replication_type   = "LRS"
  public_network_access_enabled = true
  tags                       = local.tags
}

# Virtual network with a single subnet for the VM
module "virtual_network" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "0.3.0"

  name                = local.names.vnet
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  address_space       = var.address_space
  subnets = [
    {
      name             = local.names.subnet
      address_prefixes = [var.subnet_prefixes[0]]
    }
  ]
  tags = local.tags
}

# Network security group allowing RDP from the internet (lab only!)
module "network_security_group" {
  source  = "Azure/avm-res-network-networksecuritygroup/azurerm"
  version = "0.1.2"

  name                = local.names.nsg
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  security_rules = [
    {
      name                       = "rdp"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "3389"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    }
  ]
  tags = local.tags
}

# Public IP for RDP access
module "public_ip" {
  source  = "Azure/avm-res-network-publicipaddress/azurerm"
  version = "0.1.1"

  name                = local.names.public_ip
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.tags
}

# Network interface wired to subnet, NSG, and public IP
module "network_interface" {
  source  = "Azure/avm-res-network-networkinterface/azurerm"
  version = "0.2.0"

  name                = local.names.nic
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name

  ip_configurations = [
    {
      name                          = "ipconfig1"
      subnet_id                     = module.virtual_network.subnets[0].id
      private_ip_address_allocation = "Dynamic"
      public_ip_address_id          = module.public_ip.id
    }
  ]

  network_security_group_association = {
    id = module.network_security_group.id
  }

  tags = local.tags
}

# Windows 11 VM (25H2)
module "virtual_machine" {
  source  = "Azure/avm-res-compute-virtualmachine/azurerm"
  version = "0.8.0"

  name                  = local.names.vm
  location              = module.resource_group.location
  resource_group_name   = module.resource_group.name
  size                  = var.vm_size
  network_interface_ids = [module.network_interface.id]

  os_type = "Windows"

  admin_username = var.admin_username
  admin_password = var.admin_password

  # Marketplace image reference for Windows 11 25H2
  source_image_reference = {
    publisher = "microsoftwindowsdesktop"
    offer     = "windows-11"
    sku       = "win11-25h2-pro"
    version   = "latest"
  }

  enable_automatic_updates = true
  time_zone                = "UTC"

  tags = local.tags
}

# Connect the VM to the diagnostics storage account
resource "azurerm_monitor_diagnostic_setting" "vm" {
  name                       = "vm-diag"
  target_resource_id         = module.virtual_machine.id
  storage_account_id         = module.storage_account.id
  log_analytics_workspace_id = null

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}
