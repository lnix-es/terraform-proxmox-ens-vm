output "vm_id" {
  description = "ID de la VM en Proxmox."
  value       = proxmox_virtual_environment_vm.this.vm_id
}

output "ipv4_addresses" {
  description = "IPs IPv4 reportadas por el agente QEMU."
  value       = proxmox_virtual_environment_vm.this.ipv4_addresses
}

output "ansible_inventory_line" {
  description = "Línea lista para pegar en el inventario de ens-linux-hardening."
  value = format(
    "%s ansible_host=%s ansible_user=%s",
    var.name,
    var.ipv4_cidr == "dhcp" ? "<ip-por-dhcp>" : split("/", var.ipv4_cidr)[0],
    var.admin_user,
  )
}
