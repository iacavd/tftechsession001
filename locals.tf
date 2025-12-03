# ---------------------------------------------------------------------------
# Local values for naming and tagging
# ---------------------------------------------------------------------------

resource "random_string" "suffix" {
  length  = 5
  upper   = false
  special = false
}

locals {
  base_name = lower(join("-", [var.prefix, var.environment, random_string.suffix.result]))

  # Centralized tags to keep resources discoverable
  tags = {
    environment = var.environment
    owner       = "terraform-demo"
    workload    = "student-lab"
  }

  names = {
    resource_group = "${local.base_name}-rg"
    vnet           = "${local.base_name}-vnet"
    subnet         = "${local.base_name}-snet"
    nsg            = "${local.base_name}-nsg"
    public_ip      = "${local.base_name}-pip"
    nic            = "${local.base_name}-nic"
    storage        = "${replace(local.base_name, "-", "") }sa"
    vm             = "${local.base_name}-vm"
  }
}
