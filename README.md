# Minecraft OCI Server Configuration

A production-ready Infrastructure-as-Code solution for deploying a Minecraft Java Purpur server on Oracle Cloud Infrastructure (OCI) Always Free tier using Terraform and automated CI/CD with GitHub Actions.

## 🎯 Features

- **Always Free Eligible**: Designed to run within OCI Always Free limits
- **Automated Deployment**: Full CI/CD pipeline with GitHub Actions
- **Production Ready**: Includes monitoring, backups, and security best practices
- **Purpur Server**: Latest Minecraft server with performance optimizations
- **Infrastructure as Code**: Complete Terraform configuration
- **Security Focused**: Proper network isolation and access controls

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        OCI Tenancy                          │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │                    Compartment                          │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │                      VCN                           │ │ │
│  │  │  ┌─────────────────────────────────────────────────┐ │ │ │
│  │  │  │                   Subnet                       │ │ │ │
│  │  │  │  ┌─────────────────────────────────────────────┐ │ │ │ │
│  │  │  │  │        Compute Instance                    │ │ │ │ │
│  │  │  │  │  - Ubuntu 22.04                           │ │ │ │ │
│  │  │  │  │  - Java 21                                 │ │ │ │ │
│  │  │  │  │  - Purpur Server                           │ │ │ │ │
│  │  │  │  │  - Systemd Service                         │ │ │ │ │
│  │  │  │  └─────────────────────────────────────────────┘ │ │ │ │
│  │  │  └─────────────────────────────────────────────────┘ │ │ │
│  │  │                                                     │ │ │
│  │  │  Security Lists: SSH (22), Minecraft (25565)        │ │ │
│  │  │  Internet Gateway + Route Table                     │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └─────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

## 📋 Prerequisites

### OCI Account Setup

1. **OCI Account**: Sign up for Oracle Cloud Infrastructure (free tier available)
2. **Compartment**: Create or identify a compartment for resources
3. **API Keys**: Generate API key pair for authentication
4. **Always Free Resources**: Ensure you haven't exceeded Always Free limits

### Local Development

- **Terraform**: >= 1.6
- **Git**: Latest version
- **SSH**: Key pair for server access

## 🚀 Quick Start

### 1. Fork and Clone Repository

```bash
git clone https://github.com/yourusername/minecraft-oci-server-config.git
cd minecraft-oci-server-config
```

### 2. Configure OCI API Keys

#### Generate API Key Pair

```bash
# Create directory for OCI config
mkdir -p ~/.oci

# Generate private key
openssl genrsa -out ~/.oci/oci_api_key.pem 2048

# Generate public key
openssl rsa -pubout -in ~/.oci/oci_api_key.pem -out ~/.oci/oci_api_key_public.pem

# Set proper permissions
chmod 600 ~/.oci/oci_api_key.pem
chmod 644 ~/.oci/oci_api_key_public.pem
```

#### Add Public Key to OCI

1. Log in to OCI Console
2. Go to **Identity & Security** → **Users**
3. Click your username
4. Click **API Keys** → **Add API Key**
5. Upload the public key file (`oci_api_key_public.pem`)
6. Save the fingerprint shown

#### Get Required OCIDs

Find these values in the OCI Console:

- **Tenancy OCID**: Tenancy Details page
- **User OCID**: User Details page
- **Compartment OCID**: Compartments page
- **Region**: Current region (e.g., `us-ashburn-1`)

### 3. Generate SSH Keys

```bash
# Generate SSH key pair for server access
ssh-keygen -t rsa -b 4096 -f ~/.ssh/minecraft_server_key -N ""

# Display public key (copy this)
cat ~/.ssh/minecraft_server_key.pub
```

### 4. Configure GitHub Secrets

Go to your repository **Settings** → **Secrets and variables** → **Actions** and add:

#### Required Secrets

- `OCI_TENANCY_OCID`: Your tenancy OCID
- `OCI_USER_OCID`: Your user OCID
- `OCI_FINGERPRINT`: API key fingerprint
- `OCI_PRIVATE_KEY`: Base64 encoded private key content
- `OCI_REGION`: OCI region (e.g., `us-ashburn-1`)
- `OCI_COMPARTMENT_OCID`: Compartment OCID
- `SSH_PUBLIC_KEY`: SSH public key content
- `SSH_PRIVATE_KEY`: Base64 encoded SSH private key

#### Encoding Keys for GitHub Secrets

```bash
# Encode OCI private key
base64 -i ~/.oci/oci_api_key.pem

# Encode SSH private key
base64 -i ~/.ssh/minecraft_server_key
```

#### Optional Variables

Configure in **Settings** → **Secrets and variables** → **Actions** → **Variables**:

- `SERVER_NAME`: minecraft-purpur
- `MINECRAFT_VERSION`: 1.20.4
- `MINECRAFT_MEMORY`: 4G
- `INSTANCE_SHAPE`: VM.Standard.A1.Flex
- `INSTANCE_OCPUS`: 2
- `INSTANCE_MEMORY_IN_GBS`: 12
- `ALLOWED_SSH_CIDR`: 0.0.0.0/0 (restrict to your IP for security)

### 5. Deploy Infrastructure

#### Option A: Automatic Deployment

Push changes to the `main` branch to trigger automatic deployment.

#### Option B: Manual Deployment

1. Go to **Actions** tab in GitHub
2. Select **Terraform Apply** workflow
3. Click **Run workflow**
4. Type `apply` to confirm
5. Click **Run workflow**

### 6. Connect to Your Server

After deployment completes (5-10 minutes), check the workflow output for:

- **Public IP Address**
- **SSH Command**
- **Minecraft Connection Address**

```bash
# SSH to server (replace with actual IP)
ssh ubuntu@<PUBLIC_IP>

# Check server status
sudo systemctl status purpur

# View server logs
sudo journalctl -u purpur -f
```

### 7. Connect with Minecraft Client

1. Open Minecraft Java Edition
2. Click **Multiplayer** → **Add Server**
3. Enter your server's public IP address
4. Click **Done** and **Join Server**

## 🛠️ Configuration

### Always Free Limits

This configuration is designed to stay within OCI Always Free limits:

| Resource          | Always Free Limit | This Config |
| ----------------- | ----------------- | ----------- |
| Compute Instances | 2 instances       | 1 instance  |
| OCPUs (A1.Flex)   | 4 OCPUs total     | 2 OCPUs     |
| Memory (A1.Flex)  | 24 GB total       | 12 GB       |
| Block Storage     | 200 GB total      | 50 GB       |
| VCNs              | 2 VCNs            | 1 VCN       |

### Instance Shapes

#### VM.Standard.A1.Flex (Recommended)

- **CPU**: ARM-based Ampere A1 processors
- **Always Free**: Up to 4 OCPUs and 24 GB RAM
- **Performance**: Excellent for Minecraft servers
- **Cost**: Free within limits

#### VM.Standard.E2.1.Micro

- **CPU**: AMD EPYC processors
- **Always Free**: 1 OCPU and 1 GB RAM
- **Performance**: Limited for Minecraft
- **Use Case**: Testing only

### Customizing Server Configuration

Edit `infra/terraform/terraform.tfvars`:

```hcl
# Server sizing (stay within Always Free limits)
instance_shape = "VM.Standard.A1.Flex"
instance_ocpus = 4                    # Max for Always Free
instance_memory_in_gbs = 24           # Max for Always Free

# Security
allowed_ssh_cidr = "YOUR_IP/32"       # Restrict SSH access
allowed_minecraft_cidr = "0.0.0.0/0"  # Allow Minecraft globally

# Minecraft settings
minecraft_version = "1.20.4"
minecraft_memory = "8G"               # Adjust based on available RAM
minecraft_port = 25565
```

## 🔧 Server Management

### Using the Management Script

```bash
# SSH to server first
ssh ubuntu@<PUBLIC_IP>

# Use the management script
sudo /opt/minecraft/manage-server.sh [command]

# Available commands:
sudo /opt/minecraft/manage-server.sh status    # Show server status
sudo /opt/minecraft/manage-server.sh start     # Start server
sudo /opt/minecraft/manage-server.sh stop      # Stop server
sudo /opt/minecraft/manage-server.sh restart   # Restart server
sudo /opt/minecraft/manage-server.sh logs      # Show live logs
sudo /opt/minecraft/manage-server.sh backup    # Create backup
sudo /opt/minecraft/manage-server.sh update    # Update Purpur
sudo /opt/minecraft/manage-server.sh info      # Show server info
```

### Manual Server Management

```bash
# Systemd service control
sudo systemctl start purpur
sudo systemctl stop purpur
sudo systemctl restart purpur
sudo systemctl status purpur

# View logs
sudo journalctl -u purpur -f
sudo journalctl -u purpur --since "1 hour ago"

# Check server files
ls -la /opt/minecraft/
cat /opt/minecraft/server.properties

# Monitor performance
htop
df -h
free -h
```

### Updating Purpur Server

```bash
# Automatic update (recommended)
sudo -u minecraft /opt/minecraft/update-purpur.sh

# Manual update
sudo systemctl stop purpur
cd /opt/minecraft
sudo -u minecraft ./download-purpur.sh
sudo systemctl start purpur
```

### Backup and Restore

```bash
# Create backup
sudo /opt/minecraft/manage-server.sh backup

# List backups
ls -la /opt/minecraft/backups/

# Manual backup
sudo systemctl stop purpur
sudo tar -czf minecraft_backup_$(date +%Y%m%d).tar.gz -C /opt/minecraft .
sudo systemctl start purpur
```

## 🔒 Security Best Practices

### Network Security

- **Restrict SSH Access**: Set `allowed_ssh_cidr` to your IP address
- **Firewall Rules**: Only allow necessary ports (22, 25565)
- **Security Lists**: Properly configured OCI security lists

### Server Security

- **Non-root User**: Minecraft runs as dedicated user
- **SSH Keys**: Key-based authentication only
- **UFW Firewall**: Host-level firewall configuration
- **Regular Updates**: Automated system updates via cloud-init

### Access Control

- **GitHub Environments**: Production environment protection
- **Secrets Management**: Sensitive data in GitHub Secrets
- **API Keys**: Proper OCI IAM permissions

## 📊 Monitoring and Troubleshooting

### Common Issues

#### Server Not Starting

```bash
# Check service status
sudo systemctl status purpur

# View detailed logs
sudo journalctl -u purpur --no-pager

# Check Java installation
java -version

# Verify server files
ls -la /opt/minecraft/
```

#### Connection Issues

```bash
# Check if port is open
sudo netstat -tlnp | grep 25565
sudo ufw status

# Check OCI security list
# Verify in OCI Console: Networking → Virtual Cloud Networks
```

#### Performance Issues

```bash
# Monitor resources
htop
free -h
df -h

# Check server performance in logs
sudo journalctl -u purpur | grep -i "tps\|performance\|lag"

# Adjust memory allocation
sudo systemctl stop purpur
# Edit /opt/minecraft/server.properties
# Modify Xmx value in /etc/systemd/system/purpur.service
sudo systemctl daemon-reload
sudo systemctl start purpur
```

#### Cloud-init Issues

```bash
# Check cloud-init status
cloud-init status
cloud-init status --wait

# View cloud-init logs
sudo cat /var/log/cloud-init-output.log
sudo journalctl -u cloud-init
```

### Log Locations

- **Purpur Server**: `sudo journalctl -u purpur`
- **System Logs**: `/var/log/syslog`
- **Cloud-init**: `/var/log/cloud-init-output.log`
- **SSH**: `/var/log/auth.log`

### Performance Monitoring

```bash
# Server TPS (in-game command)
/tps

# System resources
htop
iostat -x 1
vmstat 1

# Network connections
ss -tuln
netstat -i
```

## 🏗️ CI/CD Pipeline

### Workflow Overview

1. **terraform-plan.yml**: Runs on pull requests

   - Validates Terraform code
   - Generates execution plan
   - Posts plan as PR comment

2. **terraform-apply.yml**: Runs on main branch push

   - Deploys infrastructure
   - Configures server
   - Provides connection details

3. **terraform-destroy.yml**: Manual trigger only
   - Safely destroys infrastructure
   - Requires confirmation
   - Creates backup before destruction

### Pipeline Security

- **Environment Protection**: Production environment requires approval
- **Secrets Management**: All sensitive data in GitHub Secrets
- **Confirmation Required**: Manual workflows require explicit confirmation
- **Audit Trail**: All actions logged in GitHub

### Customizing Workflows

Edit workflow files in `.github/workflows/` to:

- Change Terraform version
- Modify deployment steps
- Add custom validation
- Configure notifications

## 💰 Cost Management

### Always Free Resources

This setup uses only Always Free resources:

- **Compute**: ARM A1.Flex instance (4 OCPU, 24GB RAM limit)
- **Storage**: 50GB boot volume (200GB total limit)
- **Network**: VCN, subnet, security lists (free)
- **Public IP**: 1 reserved public IP (free)

### Monitoring Costs

- **OCI Console**: Check billing and cost analysis
- **Resource Limits**: Monitor Always Free usage
- **Alerts**: Set up billing alerts in OCI

### Avoiding Charges

- Stay within Always Free limits
- Don't upgrade instance shapes beyond free tier
- Monitor total storage usage across all resources
- Avoid premium features or services

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test with your own OCI account
5. Submit a pull request

### Development Setup

```bash
# Clone your fork
git clone https://github.com/yourusername/minecraft-oci-server-config.git
cd minecraft-oci-server-config

# Create terraform.tfvars for local testing
cp infra/terraform/terraform.tfvars.example infra/terraform/terraform.tfvars
# Edit terraform.tfvars with your values

# Test Terraform locally
cd infra/terraform
terraform init
terraform plan
```

## 📚 Additional Resources

### OCI Documentation

- [OCI Always Free](https://www.oracle.com/cloud/free/)
- [OCI Terraform Provider](https://registry.terraform.io/providers/oracle/oci/latest/docs)
- [OCI API Keys](https://docs.oracle.com/en-us/iaas/Content/API/Concepts/apisigningkey.htm)

### Minecraft Server

- [Purpur Server](https://purpurmc.org/)
- [Minecraft System Requirements](https://help.minecraft.net/hc/en-us/articles/4409225939853)
- [Server Performance Optimization](https://github.com/YouHaveTrouble/minecraft-optimization)

### Terraform

- [Terraform Documentation](https://www.terraform.io/docs)
- [Terraform Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices/index.html)

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## ⚠️ Disclaimer

This project is for educational and personal use. Oracle Cloud Infrastructure Always Free resources are subject to Oracle's terms and conditions. Monitor your usage to avoid unexpected charges.

---

**Happy Gaming! 🎮**
