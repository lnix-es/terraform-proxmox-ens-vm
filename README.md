# terraform-proxmox-ens-vm

Módulo de Terraform que crea una **VM en Proxmox VE con valores seguros por defecto** y la
deja lista para aplicar el bastionado ENS con Ansible.

> **Repositorio de demostración.** Muestra el enfoque de LNix para infraestructura como
> código; adapta tamaños, red y plantillas a tu entorno antes de usarlo.

## Qué garantiza por diseño

| Decisión | Por qué |
|---|---|
| Acceso **solo por clave SSH**, nunca contraseña | op.acc.6: autenticación robusta |
| `root` prohibido como usuario de acceso (validación) | op.acc.6 |
| VLAN por VM y firewall de Proxmox activado en la NIC | mp.com.4: segregación de redes |
| Credenciales de la API **por variables de entorno** | Sin secretos en el repositorio |
| Agente QEMU activo | Inventario fiable de IPs para la automatización |
| Etiquetas `ens` + `terraform` | Trazabilidad de qué está gestionado como código |

## Flujo completo

```text
terraform apply  ──►  VM con acceso por clave  ──►  ens-linux-hardening  ──►  ens-linux-audit
   (este repo)                                        (Ansible)              (evidencia)
```

1. Este módulo crea la VM.
2. [`ens-linux-hardening`](https://github.com/lnix-es/ens-linux-hardening) aplica el baseline.
3. [`ens-linux-audit`](https://github.com/lnix-es/ens-linux-audit) genera la evidencia.

## Uso

```hcl
module "web_01" {
  source = "github.com/lnix-es/terraform-proxmox-ens-vm"

  name            = "web-01"
  node_name       = "pve1"
  template_vm_id  = 9000
  vlan_id         = 20
  ipv4_cidr       = "192.0.2.21/24"
  ipv4_gateway    = "192.0.2.1"
  ssh_public_keys = [var.ssh_public_key]
}
```

```bash
export PROXMOX_VE_ENDPOINT="https://pve.example.internal:8006/"
export PROXMOX_VE_API_TOKEN="terraform@pve!lnix=<secreto>"
export TF_VAR_ssh_public_key="$(cat ~/.ssh/id_ed25519.pub)"
terraform init && terraform plan
```

Ejemplo completo en [`examples/basic`](examples/basic).

## Requisitos

- Terraform ≥ 1.6 · provider [`bpg/proxmox`](https://registry.terraform.io/providers/bpg/proxmox)
- Plantilla cloud-init en Proxmox (Debian 12, Ubuntu 24.04 o Rocky 9) con `qemu-guest-agent`
- Token de API con permisos mínimos sobre el nodo y el almacenamiento

## Entradas principales

| Variable | Defecto | Descripción |
|---|---|---|
| `name` | — | Hostname (validado) |
| `node_name` | — | Nodo de Proxmox |
| `template_vm_id` | — | Plantilla a clonar |
| `ssh_public_keys` | — | Al menos una clave |
| `cores` / `memory_mb` / `disk_gb` | `2` / `2048` / `20` | Tamaño |
| `vlan_id` | `null` | VLAN de la zona |
| `ipv4_cidr` | `dhcp` | IP fija o DHCP |

## Salidas

`vm_id`, `ipv4_addresses` y `ansible_inventory_line`, esta última lista para el inventario de Ansible.

---

[LNix](https://lnix.es) · Licencia MIT
