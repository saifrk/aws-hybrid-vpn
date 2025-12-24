# Hybrid Cloud Network Architecture

AWS VPC with Site-to-Site VPN connection to on-premises network using BGP dynamic routing.

## Architecture

- **VPC**: 10.0.0.0/16 across 2 Availability Zones
- **Public Subnets**: 2 subnets with Internet Gateway
- **Private Subnets**: 2 subnets with NAT Gateway
- **Virtual Private Gateway**: BGP ASN 64512
- **Customer Gateway**: Represents on-premises router (BGP ASN 65000)
- **Site-to-Site VPN**: Dual redundant tunnels with BGP enabled
- **VPC Flow Logs**: CloudWatch logging enabled

## BGP Redundancy

AWS automatically creates two VPN tunnels to different endpoints. BGP manages route exchange and automatic failover:

- **Normal Operation**: Both tunnels active with BGP sessions established
- **Failover**: If one tunnel fails, traffic automatically routes through the other
- **Convergence Time**: 60-120 seconds
- **Route Propagation**: Enabled on private route table

## Prerequisites

- AWS Account with appropriate permissions
- AWS CLI configured
- Terraform >= 1.0
- On-premises router public IP address

## Deployment

### 1. Configure Variables

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and update `onprem_public_ip` with your router's actual public IP.

### 2. Deploy Infrastructure

```bash
terraform init
terraform plan
terraform apply
```

### 3. Get VPN Configuration

```bash
# View outputs
terraform output

# Get pre-shared keys (sensitive)
terraform output tunnel1_preshared_key
terraform output tunnel2_preshared_key
```

### 4. Configure On-Premises Router

1. Download VPN configuration from AWS Console:
   - VPC → Site-to-Site VPN Connections → Select VPN → Download Configuration
2. Apply configuration to your on-premises router
3. Verify both tunnels are UP and BGP sessions established

## Outputs

The deployment provides:
- VPC and subnet IDs
- VPN connection details
- Tunnel endpoints (outside IPs)
- Tunnel inside IPs for BGP peering
- Pre-shared keys (marked sensitive)
- BGP ASN values

## Network Diagram

See `docs/diagram.mmd` for detailed network topology diagram.

## Cleanup

```bash
terraform destroy
```

## Cost Estimate

Monthly costs (us-east-1):
- VPN Connection: ~$36.50
- NAT Gateway: ~$32.85 + data transfer
- VPC Flow Logs: ~$0.50/GB
- **Total**: ~$70-100/month

## Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `region` | us-east-1 | AWS region |
| `vpc_cidr` | 10.0.0.0/16 | VPC CIDR block |
| `onprem_public_ip` | 203.0.113.10 | On-prem router public IP (MUST UPDATE) |
| `onprem_cidr` | 192.168.0.0/16 | On-premises network CIDR |
| `onprem_asn` | 65000 | BGP ASN for on-premises |
| `aws_asn` | 64512 | BGP ASN for AWS VGW |

See `terraform/variables.tf` for all available variables.

## Verification

```bash
# Check VPN status
aws ec2 describe-vpn-connections \
  --vpn-connection-ids $(terraform output -raw vpn_connection_id)

# Check tunnel status
aws ec2 describe-vpn-connections \
  --vpn-connection-ids $(terraform output -raw vpn_connection_id) \
  --query 'VpnConnections[0].VgwTelemetry'
```

Both tunnels should show "UP" status after router configuration.

## Troubleshooting

**Tunnels won't come UP:**
- Verify `onprem_public_ip` is correct
- Check firewall allows UDP ports 500 and 4500
- Verify IPsec configuration matches AWS settings

**BGP not establishing:**
- Confirm BGP ASN on router matches configuration
- Verify inside IP addresses are correct
- Check BGP neighbor configuration

**No routes propagating:**
- Verify route propagation enabled in private route table
- Check BGP route advertisements on router

## Resources Created

~20 AWS resources including:
- VPC with DNS enabled
- 4 subnets (2 public, 2 private)
- Internet Gateway
- NAT Gateway with Elastic IP
- 2 route tables with associations
- Virtual Private Gateway
- Customer Gateway
- VPN Connection
- VPC Flow Log with CloudWatch Log Group
- IAM role for Flow Logs
