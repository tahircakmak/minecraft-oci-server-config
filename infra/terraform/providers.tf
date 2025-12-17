terraform {
  required_version = ">= 1.6"
  
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 5.0"
    }
  }

  # Remote state backend configuration
  # Uncomment and configure one of the following backends:
  
  # Option 1: OCI Object Storage (recommended)
  # backend "s3" {
  #   endpoint                    = "https://${var.namespace}.compat.objectstorage.${var.region}.oraclecloud.com"
  #   bucket                      = "terraform-state"
  #   key                         = "minecraft-server/terraform.tfstate"
  #   region                      = var.region
  #   skip_credentials_validation = true
  #   skip_metadata_api_check     = true
  #   skip_region_validation      = true
  #   force_path_style           = true
  # }

  # Option 2: Terraform Cloud
  # cloud {
  #   organization = "your-org"
  #   workspaces {
  #     name = "minecraft-oci-server"
  #   }
  # }
}

# Configure OCI Provider
provider "oci" {
  # Authentication via environment variables or ~/.oci/config
  # When running in GitHub Actions, these will be set via secrets
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  fingerprint      = var.fingerprint
  private_key      = var.private_key
  region           = var.region
}