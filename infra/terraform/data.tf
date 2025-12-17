# Get the first available availability domain
data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

# Get the latest Ubuntu 22.04 image
data "oci_core_images" "ubuntu_images" {
  compartment_id           = var.compartment_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "22.04"
  shape                    = var.instance_shape
  sort_by                  = "TIMECREATED"
  sort_order              = "DESC"
}

# Local values for calculated configurations
locals {
  availability_domain = var.availability_domain != "" ? var.availability_domain : data.oci_identity_availability_domains.ads.availability_domains[0].name
  
  # Adjust instance configuration based on shape
  instance_config = var.instance_shape == "VM.Standard.E2.1.Micro" ? {
    ocpus      = 1
    memory_gbs = 1
  } : {
    ocpus      = var.instance_ocpus
    memory_gbs = var.instance_memory_in_gbs
  }

  # Common tags
  common_tags = {
    Project     = "minecraft-server"
    Environment = "production"
    ManagedBy   = "terraform"
    CreatedOn   = formatdate("YYYY-MM-DD", timestamp())
  }
}