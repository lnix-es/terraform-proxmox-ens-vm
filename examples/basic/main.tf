terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.60"
    }
  }
}

# Credenciales por variables de entorno, nunca en el código:
#   export PROXMOX_VE_ENDPOINT="https://pve.example.internal:8006/"
#   export PROXMOX_VE_API_TOKEN="terraform@pve!lnix=<secreto>"
provider "proxmox" {}

# export TF_VAR_ssh_public_key="$(cat ~/.ssh/id_ed25519.pub)"
variable "ssh_public_key" {
  type = string
}

module "web_01" {
  source = "../.."

  name           = "web-01"
  node_name      = "pve1"
  template_vm_id = 9000
  cores          = 2
  memory_mb      = 2048
  vlan_id        = 20
  ipv4_cidr      = "192.0.2.21/24"
  ipv4_gateway   = "192.0.2.1"

  ssh_public_keys = [var.ssh_public_key]
  tags            = ["web", "demo"]
}

output "inventory" {
  value = module.web_01.ansible_inventory_line
}
