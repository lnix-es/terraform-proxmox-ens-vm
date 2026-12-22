variable "name" {
  description = "Nombre de la VM (hostname)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{1,63}$", var.name))
    error_message = "Solo minúsculas, dígitos y guiones (máx. 63)."
  }
}

variable "node_name" {
  description = "Nodo de Proxmox donde se crea la VM."
  type        = string
}

variable "template_vm_id" {
  description = "ID de la plantilla cloud-init a clonar (Debian 12 / Ubuntu / Rocky 9)."
  type        = number
}

variable "cores" {
  description = "Núcleos de CPU."
  type        = number
  default     = 2
}

variable "memory_mb" {
  description = "Memoria RAM en MB."
  type        = number
  default     = 2048
}

variable "disk_gb" {
  description = "Tamaño del disco principal en GB."
  type        = number
  default     = 20
}

variable "datastore_id" {
  description = "Almacenamiento para el disco y cloud-init."
  type        = string
  default     = "local-lvm"
}

variable "bridge" {
  description = "Bridge de red."
  type        = string
  default     = "vmbr0"
}

variable "vlan_id" {
  description = "VLAN (null = sin etiquetar). Segmentar por zonas es parte del ENS (mp.com.4)."
  type        = number
  default     = null
}

variable "ipv4_cidr" {
  description = "IP en formato CIDR (ej. 192.0.2.10/24) o \"dhcp\"."
  type        = string
  default     = "dhcp"
}

variable "ipv4_gateway" {
  description = "Puerta de enlace (ignorado con DHCP)."
  type        = string
  default     = null
}

variable "admin_user" {
  description = "Usuario administrador creado por cloud-init (nunca root)."
  type        = string
  default     = "admin"

  validation {
    condition     = var.admin_user != "root"
    error_message = "No se permite root como usuario de acceso (op.acc.6)."
  }
}

variable "ssh_public_keys" {
  description = "Claves públicas SSH autorizadas. Sin contraseñas: solo acceso por clave."
  type        = list(string)

  validation {
    condition     = length(var.ssh_public_keys) > 0
    error_message = "Se necesita al menos una clave SSH."
  }
}

variable "tags" {
  description = "Etiquetas de la VM en Proxmox."
  type        = list(string)
  default     = []
}
