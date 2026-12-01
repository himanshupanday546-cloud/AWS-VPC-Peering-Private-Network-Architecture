output "region" {
  value = var.aws_region
}

output "vpc_a_id" {
  value = aws_vpc.a.id
}

output "vpc_b_id" {
  value = aws_vpc.b.id
}

output "bastion_public_ip" {
  value = aws_instance.bastion.public_ip
}

output "bastion_private_ip" {
  value = aws_instance.bastion.private_ip
}

output "app_a_private_ip" {
  value = aws_instance.app_a.private_ip
}

output "app_b_private_ip" {
  value = aws_instance.app_b.private_ip
}

output "peering_connection_id" {
  value = var.enable_peering ? aws_vpc_peering_connection.a_b[0].id : null
}

output "peering_status" {
  value = var.enable_peering ? aws_vpc_peering_connection.a_b[0].accept_status : "disabled — baseline phase"
}
