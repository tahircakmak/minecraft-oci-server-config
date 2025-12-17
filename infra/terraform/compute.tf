# Cloud-init configuration for Purpur server setup
locals {
  cloud_init_config = base64encode(templatefile("${path.module}/../../deploy/cloud-init.yml", {
    minecraft_version = var.minecraft_version
    purpur_build     = var.purpur_build
    minecraft_memory = var.minecraft_memory
    minecraft_port   = var.minecraft_port
    server_timezone  = var.server_timezone
  }))
}

# Compute Instance
resource "oci_core_instance" "minecraft_server" {
  compartment_id      = var.compartment_ocid
  availability_domain = local.availability_domain
  display_name        = var.server_name
  shape               = var.instance_shape

  # Shape configuration for flexible shapes
  dynamic "shape_config" {
    for_each = var.instance_shape == "VM.Standard.A1.Flex" ? [1] : []
    content {
      ocpus         = local.instance_config.ocpus
      memory_in_gbs = local.instance_config.memory_gbs
    }
  }

  # Instance source details
  source_details {
    source_type             = "image"
    source_id               = data.oci_core_images.ubuntu_images.images[0].id
    boot_volume_size_in_gbs = var.boot_volume_size_in_gbs
  }

  # Network configuration
  create_vnic_details {
    subnet_id                 = oci_core_subnet.minecraft_subnet.id
    display_name              = "${var.server_name}-vnic"
    assign_public_ip          = true
    assign_private_dns_record = true
    hostname_label            = replace(var.server_name, "-", "")
  }

  # Instance metadata
  metadata = {
    ssh_authorized_keys = join("\n", var.ssh_authorized_keys)
    user_data          = local.cloud_init_config
  }

  # Prevent accidental termination
  preserve_boot_volume = false

  freeform_tags = local.common_tags

  # Wait for cloud-init to complete
  provisioner "remote-exec" {
    inline = [
      "cloud-init status --wait"
    ]

    connection {
      type        = "ssh"
      host        = self.public_ip
      user        = "ubuntu"
      private_key = file("~/.ssh/id_rsa")  # Adjust path as needed
      timeout     = "10m"
    }
  }

  timeouts {
    create = "30m"
  }
}