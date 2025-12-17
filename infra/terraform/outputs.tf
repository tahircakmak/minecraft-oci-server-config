output "instance_id" {
  description = "OCID of the created instance"
  value       = oci_core_instance.minecraft_server.id
}

output "instance_state" {
  description = "State of the instance"
  value       = oci_core_instance.minecraft_server.state
}

output "public_ip" {
  description = "Public IP address of the Minecraft server"
  value       = oci_core_instance.minecraft_server.public_ip
}

output "private_ip" {
  description = "Private IP address of the Minecraft server"
  value       = oci_core_instance.minecraft_server.private_ip
}

output "ssh_command" {
  description = "SSH command to connect to the server"
  value       = "ssh ubuntu@${oci_core_instance.minecraft_server.public_ip}"
}

output "minecraft_address" {
  description = "Minecraft server connection address"
  value       = "${oci_core_instance.minecraft_server.public_ip}:${var.minecraft_port}"
}

output "minecraft_connect_command" {
  description = "Direct connect address for Minecraft client"
  value       = oci_core_instance.minecraft_server.public_ip
}

output "server_info" {
  description = "Complete server information"
  value = {
    name            = var.server_name
    shape           = var.instance_shape
    ocpus          = local.instance_config.ocpus
    memory_gbs     = local.instance_config.memory_gbs
    boot_volume_gb = var.boot_volume_size_in_gbs
    minecraft_port = var.minecraft_port
    region         = var.region
  }
}

output "vcn_id" {
  description = "OCID of the VCN"
  value       = oci_core_vcn.minecraft_vcn.id
}

output "subnet_id" {
  description = "OCID of the subnet"
  value       = oci_core_subnet.minecraft_subnet.id
}