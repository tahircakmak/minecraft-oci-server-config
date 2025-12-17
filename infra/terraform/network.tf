# Virtual Cloud Network (VCN)
resource "oci_core_vcn" "minecraft_vcn" {
  compartment_id = var.compartment_ocid
  display_name   = "${var.server_name}-vcn"
  cidr_blocks    = ["10.0.0.0/16"]
  dns_label      = replace(var.server_name, "-", "")

  freeform_tags = local.common_tags
}

# Internet Gateway
resource "oci_core_internet_gateway" "minecraft_igw" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.minecraft_vcn.id
  display_name   = "${var.server_name}-igw"
  enabled        = true

  freeform_tags = local.common_tags
}

# Route Table
resource "oci_core_default_route_table" "minecraft_rt" {
  manage_default_resource_id = oci_core_vcn.minecraft_vcn.default_route_table_id
  display_name               = "${var.server_name}-rt"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.minecraft_igw.id
  }

  freeform_tags = local.common_tags
}

# Security List
resource "oci_core_security_list" "minecraft_sl" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.minecraft_vcn.id
  display_name   = "${var.server_name}-sl"

  # Ingress rules
  ingress_security_rules {
    description = "SSH access"
    protocol    = "6" # TCP
    source      = var.allowed_ssh_cidr
    source_type = "CIDR_BLOCK"
    stateless   = false

    tcp_options {
      min = 22
      max = 22
    }
  }

  ingress_security_rules {
    description = "Minecraft server access"
    protocol    = "6" # TCP
    source      = var.allowed_minecraft_cidr
    source_type = "CIDR_BLOCK"
    stateless   = false

    tcp_options {
      min = var.minecraft_port
      max = var.minecraft_port
    }
  }

  ingress_security_rules {
    description = "ICMP ping"
    protocol    = "1" # ICMP
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    stateless   = false

    icmp_options {
      type = 3
      code = 4
    }
  }

  ingress_security_rules {
    description = "ICMP ping"
    protocol    = "1" # ICMP
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    stateless   = false

    icmp_options {
      type = 8
    }
  }

  # Egress rules
  egress_security_rules {
    description      = "All outbound traffic"
    protocol         = "all"
    destination      = "0.0.0.0/0"
    destination_type = "CIDR_BLOCK"
    stateless        = false
  }

  freeform_tags = local.common_tags
}

# Subnet
resource "oci_core_subnet" "minecraft_subnet" {
  compartment_id      = var.compartment_ocid
  vcn_id              = oci_core_vcn.minecraft_vcn.id
  cidr_block          = "10.0.1.0/24"
  display_name        = "${var.server_name}-subnet"
  dns_label           = "minecraftsub"
  security_list_ids   = [oci_core_security_list.minecraft_sl.id]
  route_table_id      = oci_core_vcn.minecraft_vcn.default_route_table_id
  dhcp_options_id     = oci_core_vcn.minecraft_vcn.default_dhcp_options_id
  availability_domain = local.availability_domain

  freeform_tags = local.common_tags
}