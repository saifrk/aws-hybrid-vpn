output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = aws_subnet.private[*].id
}

output "internet_gateway_id" {
  description = "Internet Gateway ID"
  value       = aws_internet_gateway.main.id
}

output "nat_gateway_id" {
  description = "NAT Gateway ID"
  value       = aws_nat_gateway.main.id
}

output "vpn_gateway_id" {
  description = "Virtual Private Gateway ID"
  value       = aws_vpn_gateway.main.id
}

output "customer_gateway_id" {
  description = "Customer Gateway ID"
  value       = aws_customer_gateway.main.id
}

output "vpn_connection_id" {
  description = "VPN Connection ID"
  value       = aws_vpn_connection.main.id
}

output "vpn_connection_status" {
  description = "VPN Connection status"
  value       = aws_vpn_connection.main.tunnel1_vgw_inside_address != null ? "configured" : "pending"
}

output "tunnel1_address" {
  description = "Tunnel 1 outside IP address (AWS endpoint)"
  value       = aws_vpn_connection.main.tunnel1_address
}

output "tunnel1_cgw_inside_address" {
  description = "Tunnel 1 inside CIDR (customer side)"
  value       = aws_vpn_connection.main.tunnel1_cgw_inside_address
}

output "tunnel1_vgw_inside_address" {
  description = "Tunnel 1 inside CIDR (AWS side)"
  value       = aws_vpn_connection.main.tunnel1_vgw_inside_address
}

output "tunnel1_preshared_key" {
  description = "Tunnel 1 pre-shared key (SENSITIVE - treat as secret)"
  value       = aws_vpn_connection.main.tunnel1_preshared_key
  sensitive   = true
}

output "tunnel2_address" {
  description = "Tunnel 2 outside IP address (AWS endpoint)"
  value       = aws_vpn_connection.main.tunnel2_address
}

output "tunnel2_cgw_inside_address" {
  description = "Tunnel 2 inside CIDR (customer side)"
  value       = aws_vpn_connection.main.tunnel2_cgw_inside_address
}

output "tunnel2_vgw_inside_address" {
  description = "Tunnel 2 inside CIDR (AWS side)"
  value       = aws_vpn_connection.main.tunnel2_vgw_inside_address
}

output "tunnel2_preshared_key" {
  description = "Tunnel 2 pre-shared key (SENSITIVE - treat as secret)"
  value       = aws_vpn_connection.main.tunnel2_preshared_key
  sensitive   = true
}

output "bgp_asn_aws" {
  description = "BGP ASN configured on AWS side (VGW)"
  value       = var.aws_asn
}

output "bgp_asn_onprem" {
  description = "BGP ASN configured for on-premises side (CGW)"
  value       = var.onprem_asn
}

output "flow_logs_log_group" {
  description = "CloudWatch Log Group for VPC Flow Logs"
  value       = aws_cloudwatch_log_group.flow_logs.name
}

