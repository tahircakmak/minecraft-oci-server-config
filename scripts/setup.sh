#!/bin/bash
# Quick setup script for Minecraft OCI Server Configuration
# This script helps with initial repository setup

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Helper functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_step() {
    echo -e "${BLUE}[STEP]${NC} $1"
}

# Check if we're in the right directory
if [ ! -f "Makefile" ] || [ ! -d "infra/terraform" ]; then
    log_error "Please run this script from the root of the minecraft-oci-server-config repository"
    exit 1
fi

echo "🎮 Minecraft OCI Server Configuration - Quick Setup"
echo "=================================================="
echo ""

# Step 1: Check dependencies
log_step "1. Checking dependencies..."

# Check for required tools
MISSING_TOOLS=()

if ! command -v terraform &> /dev/null; then
    MISSING_TOOLS+=("terraform")
fi

if ! command -v git &> /dev/null; then
    MISSING_TOOLS+=("git")
fi

if ! command -v ssh &> /dev/null; then
    MISSING_TOOLS+=("ssh")
fi

if ! command -v openssl &> /dev/null; then
    MISSING_TOOLS+=("openssl")
fi

if [ ${#MISSING_TOOLS[@]} -ne 0 ]; then
    log_error "Missing required tools: ${MISSING_TOOLS[*]}"
    echo ""
    echo "Please install the missing tools:"
    for tool in "${MISSING_TOOLS[@]}"; do
        echo "  - $tool"
    done
    exit 1
fi

log_info "All required tools are available ✅"

# Step 2: Setup terraform.tfvars
log_step "2. Setting up terraform.tfvars..."

if [ ! -f "infra/terraform/terraform.tfvars" ]; then
    cp "infra/terraform/terraform.tfvars.example" "infra/terraform/terraform.tfvars"
    log_info "Created terraform.tfvars from example"
else
    log_info "terraform.tfvars already exists"
fi

# Step 3: Check for OCI configuration
log_step "3. Checking OCI configuration..."

if [ ! -d "$HOME/.oci" ]; then
    log_warn "OCI configuration directory not found"
    echo ""
    echo "Creating OCI directory and generating API keys..."
    mkdir -p "$HOME/.oci"
    
    # Generate OCI API key pair
    openssl genrsa -out "$HOME/.oci/oci_api_key.pem" 2048
    openssl rsa -pubout -in "$HOME/.oci/oci_api_key.pem" -out "$HOME/.oci/oci_api_key_public.pem"
    chmod 600 "$HOME/.oci/oci_api_key.pem"
    chmod 644 "$HOME/.oci/oci_api_key_public.pem"
    
    log_info "Generated OCI API key pair at ~/.oci/"
    echo ""
    echo "📋 Next: Add the public key to OCI Console:"
    echo "   1. Go to OCI Console → Identity & Security → Users"
    echo "   2. Click your user → API Keys → Add API Key"
    echo "   3. Upload: $HOME/.oci/oci_api_key_public.pem"
    echo ""
else
    log_info "OCI configuration directory exists"
fi

# Step 4: Check for SSH keys
log_step "4. Checking SSH keys..."

SSH_KEY_PATH="$HOME/.ssh/minecraft_server_key"

if [ ! -f "$SSH_KEY_PATH" ]; then
    log_info "Generating SSH key pair for server access..."
    ssh-keygen -t rsa -b 4096 -f "$SSH_KEY_PATH" -N "" -C "minecraft-server-key"
    log_info "Generated SSH key pair: $SSH_KEY_PATH"
else
    log_info "SSH key pair already exists: $SSH_KEY_PATH"
fi

# Step 5: Show configuration summary
log_step "5. Configuration Summary"

echo ""
echo "📁 File Status:"
echo "  ✅ terraform.tfvars: $([ -f 'infra/terraform/terraform.tfvars' ] && echo 'Created' || echo 'Missing')"
echo "  ✅ OCI API Keys: $([ -f "$HOME/.oci/oci_api_key.pem" ] && echo 'Available' || echo 'Missing')"
echo "  ✅ SSH Keys: $([ -f "$SSH_KEY_PATH" ] && echo 'Available' || echo 'Missing')"

echo ""
echo "🔧 Next Steps:"
echo "1. Edit infra/terraform/terraform.tfvars with your OCI details:"
echo "   - tenancy_ocid, user_ocid, compartment_ocid"
echo "   - fingerprint (from OCI Console after uploading public key)"
echo "   - region (e.g., us-ashburn-1)"
echo ""
echo "2. Add your SSH public key to terraform.tfvars:"
echo "   ssh_authorized_keys = [\"$(cat ${SSH_KEY_PATH}.pub)\"]"
echo ""
echo "3. For GitHub Actions, add these secrets to your repository:"
echo "   Settings → Secrets and variables → Actions → New repository secret"
echo ""

# Show required GitHub secrets
echo "📋 Required GitHub Secrets:"
echo "================================"
echo ""
echo "Secret Name: OCI_TENANCY_OCID"
echo "Value: (your tenancy OCID from terraform.tfvars)"
echo ""
echo "Secret Name: OCI_USER_OCID"  
echo "Value: (your user OCID from terraform.tfvars)"
echo ""
echo "Secret Name: OCI_FINGERPRINT"
echo "Value: (API key fingerprint from OCI Console)"
echo ""
echo "Secret Name: OCI_PRIVATE_KEY"
echo "Value: (base64 encoded private key - see command below)"
echo ""
echo "Secret Name: OCI_REGION"
echo "Value: (your OCI region, e.g., us-ashburn-1)"
echo ""
echo "Secret Name: OCI_COMPARTMENT_OCID"
echo "Value: (your compartment OCID from terraform.tfvars)"
echo ""
echo "Secret Name: SSH_PUBLIC_KEY"
echo "Value: $(cat ${SSH_KEY_PATH}.pub 2>/dev/null || echo 'SSH key not found')"
echo ""
echo "Secret Name: SSH_PRIVATE_KEY"
echo "Value: (base64 encoded private key - see command below)"
echo ""

# Show encoding commands
echo "🔐 Encoding Commands for GitHub Secrets:"
echo "========================================"
echo ""
echo "# Encode OCI private key:"
echo "base64 -i $HOME/.oci/oci_api_key.pem"
echo ""
echo "# Encode SSH private key:"
echo "base64 -i $SSH_KEY_PATH"
echo ""

echo "4. Test locally:"
echo "   make init     # Initialize Terraform"
echo "   make plan     # See what will be created"
echo "   make apply    # Deploy (requires confirmation)"
echo ""

echo "5. For production deployment:"
echo "   - Push to GitHub"
echo "   - Use GitHub Actions workflows"
echo "   - Monitor deployment in Actions tab"
echo ""

log_info "Setup complete! 🎉"
echo ""
echo "📖 For detailed instructions, see README.md"
echo "❓ For help with commands, run: make help"