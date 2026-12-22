resource "proxmox_virtual_environment_vm" "this" {
  name      = var.name
  node_name = var.node_name
  tags      = sort(distinct(concat(["ens", "terraform"], var.tags)))

  clone {
    vm_id = var.template_vm_id
    full  = true
  }

  # Agente QEMU: inventario fiable de IPs para Ansible
  agent {
    enabled = true
  }

  cpu {
    cores = var.cores
    type  = "x86-64-v2-AES"
  }

  memory {
    dedicated = var.memory_mb
  }

  disk {
    datastore_id = var.datastore_id
    interface    = "scsi0"
    size         = var.disk_gb
    discard      = "on"
  }

  network_device {
    bridge   = var.bridge
    vlan_id  = var.vlan_id
    firewall = true
  }

  initialization {
    datastore_id = var.datastore_id

    ip_config {
      ipv4 {
        address = var.ipv4_cidr
        gateway = var.ipv4_cidr == "dhcp" ? null : var.ipv4_gateway
      }
    }

    user_account {
      username = var.admin_user
      keys     = var.ssh_public_keys
    }
  }

  # La VM nace con acceso solo por clave; el bastionado completo lo aplica
  # ens-linux-hardening (Ansible) en el siguiente paso del pipeline.
  lifecycle {
    ignore_changes = [initialization]
  }
}
