# OCI Authentication Variables
variable "tenancy_ocid" {
  description = "OCID of the tenancy"
  type        = string
  sensitive   = true
}

variable "user_ocid" {
  description = "OCID of the user"
  type        = string
  sensitive   = true
}

variable "fingerprint" {
  description = "Fingerprint of the API key"
  type        = string
  sensitive   = true
}

variable "private_key" {
  description = "Private key content for API authentication"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "OCI region"
  type        = string
  default     = "us-ashburn-1"
}

variable "compartment_ocid" {
  description = "OCID of the compartment where resources will be created"
  type        = string
  sensitive   = true
}

# Infrastructure Variables
variable "server_name" {
  description = "Name for the Minecraft server and resources"
  type        = string
  default     = "minecraft-purpur"
}

variable "availability_domain" {
  description = "Availability domain for the instance (leave empty for automatic selection)"
  type        = string
  default     = ""
}

# Instance Configuration
variable "instance_shape" {
  description = "Shape of the compute instance (Always Free eligible)"
  type        = string
  default     = "VM.Standard.A1.Flex"
  validation {
    condition = contains([
      "VM.Standard.E2.1.Micro",
      "VM.Standard.A1.Flex"
    ], var.instance_shape)
    error_message = "Instance shape must be Always Free eligible: VM.Standard.E2.1.Micro or VM.Standard.A1.Flex."
  }
}

variable "instance_ocpus" {
  description = "Number of OCPUs for the instance (Always Free: max 4 for A1.Flex, 1 for E2.1.Micro)"
  type        = number
  default     = 2
  validation {
    condition     = var.instance_ocpus >= 1 && var.instance_ocpus <= 4
    error_message = "OCPUs must be between 1 and 4 for Always Free eligibility."
  }
}

variable "instance_memory_in_gbs" {
  description = "Amount of memory in GBs (Always Free: max 24GB for A1.Flex, 1GB for E2.1.Micro)"
  type        = number
  default     = 12
  validation {
    condition     = var.instance_memory_in_gbs >= 1 && var.instance_memory_in_gbs <= 24
    error_message = "Memory must be between 1 and 24 GBs for Always Free eligibility."
  }
}

variable "boot_volume_size_in_gbs" {
  description = "Size of the boot volume in GBs (Always Free: max 200GB total across all volumes)"
  type        = number
  default     = 50
  validation {
    condition     = var.boot_volume_size_in_gbs >= 50 && var.boot_volume_size_in_gbs <= 200
    error_message = "Boot volume size must be between 50 and 200 GBs."
  }
}

# Network Security Variables
variable "ssh_authorized_keys" {
  description = "Public SSH keys for instance access"
  type        = list(string)
}

variable "allowed_ssh_cidr" {
  description = "CIDR block allowed for SSH access (default restricts to your IP)"
  type        = string
  default     = "0.0.0.0/0"  # Change this to your IP for better security
}

variable "allowed_minecraft_cidr" {
  description = "CIDR block allowed for Minecraft access"
  type        = string
  default     = "0.0.0.0/0"
}

variable "minecraft_port" {
  description = "Port for Minecraft server"
  type        = number
  default     = 25565
  validation {
    condition     = var.minecraft_port >= 1024 && var.minecraft_port <= 65535
    error_message = "Minecraft port must be between 1024 and 65535."
  }
}

# Minecraft Server Configuration
variable "minecraft_version" {
  description = "Minecraft version for Purpur server"
  type        = string
  default     = "1.20.4"
}

variable "purpur_build" {
  description = "Purpur build number (latest if empty)"
  type        = string
  default     = ""
}

variable "minecraft_memory" {
  description = "Memory allocation for Minecraft server (e.g., 4G, 8G)"
  type        = string
  default     = "4G"
}

variable "server_timezone" {
  description = "Timezone for the server"
  type        = string
  default     = "UTC"
}