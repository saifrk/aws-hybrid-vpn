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

## Important: On-Premises Simulation

⚠️ **This project provisions the AWS side of the VPN connection only.** The on-premises side is **simulated** using placeholder values.

### What Gets Created (Real)
- AWS VPC, subnets, gateways
- Virtual Private Gateway (VPN endpoint on AWS side)
- Customer Gateway (AWS metadata representing your on-prem router)
- VPN Connection with tunnel configuration

### What Is NOT Created (Simulated)
- **No actual on-premises router is configured**
- The `onprem_public_ip` is just a placeholder (default: 203.0.113.10)
- VPN tunnels will remain "DOWN" without real router configuration
- BGP sessions won't establish without physical hardware

### To Make This Work in Production

You would need:
1. **Physical/Virtual Router** at your on-premises location (Cisco, pfSense, etc.)
2. **Static Public IP** for that router
3. **Configure IPsec** tunnels on the router using AWS outputs
4. **Configure BGP** with ASN 65000 to peer with AWS
5. **Firewall Rules** allowing UDP 500 and 4500

### For Testing Without On-Prem Hardware

You can simulate a complete setup by:
- Deploying a second VPC in another region as "on-prem"
- Launching a virtual router (Cisco CSR, pfSense) in that VPC
- Configuring that router with the VPN settings

## Prerequisites

- AWS Account with appropriate permissions
- AWS CLI configured
- Terraform >= 1.0
- (Optional) On-premises router if doing real integration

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

## What You'll See After Deployment

### Terraform Outputs

The deployment provides all the configuration you'd need for a real router:
- VPC and subnet IDs
- VPN connection ID and status
- **Tunnel 1 & 2 endpoints** (AWS public IPs to connect to)
- **Tunnel inside IPs** (BGP peer addresses)
- **Pre-shared keys** (IPsec authentication - marked sensitive)
- BGP ASN values (AWS: 64512, On-prem: 65000)

### Tunnel Status

**Without On-Prem Router Configuration:**
```bash
aws ec2 describe-vpn-connections --vpn-connection-ids <your-vpn-id>
```
Both tunnels will show: **Status: DOWN** ❌

This is **expected** because there's no actual router configured to terminate the tunnels.

**With Real On-Prem Router:**
After configuring a physical router with the provided settings, tunnels would show: **Status: UP** ✅

## Network Diagram

See `docs/diagram.mmd` for detailed network topology diagram.

## What This Project Is Good For

✅ **Learning AWS VPN Architecture** - Understand how Site-to-Site VPN works
✅ **Infrastructure Template** - Use as starting point for real deployments
✅ **AWS Side Setup** - Get the AWS infrastructure ready before buying router hardware
✅ **Testing AWS Resources** - Verify VPC, routing, and VPN resource creation
✅ **Cost Estimation** - See actual AWS costs before committing to hardware

❌ **Not a Complete Solution** - Requires real on-prem router for actual connectivity
❌ **Not for Production Use As-Is** - Needs router configuration and testing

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
