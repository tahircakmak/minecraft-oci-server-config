# Minecraft OCI Server Configuration - Makefile
# Convenience commands for local development and management

.PHONY: help init plan apply destroy validate fmt clean check-vars ssh logs backup status info

# Default target
help: ## Show this help message
	@echo "Minecraft OCI Server Configuration"
	@echo "=================================="
	@echo ""
	@echo "Available commands:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'
	@echo ""
	@echo "Examples:"
	@echo "  make init          # Initialize Terraform"
	@echo "  make plan          # Create deployment plan"
	@echo "  make apply         # Deploy infrastructure"
	@echo "  make ssh           # Connect to server"
	@echo "  make status        # Check server status"
	@echo ""

# Configuration
TF_DIR = infra/terraform
DEPLOY_DIR = deploy

# Check if terraform.tfvars exists
check-vars: ## Check if terraform.tfvars exists
	@if [ ! -f "$(TF_DIR)/terraform.tfvars" ]; then \
		echo "❌ terraform.tfvars not found"; \
		echo "📋 Copy terraform.tfvars.example and customize it:"; \
		echo "   cp $(TF_DIR)/terraform.tfvars.example $(TF_DIR)/terraform.tfvars"; \
		exit 1; \
	fi
	@echo "✅ terraform.tfvars found"

# Terraform commands
init: ## Initialize Terraform
	@echo "🚀 Initializing Terraform..."
	@cd $(TF_DIR) && terraform init

validate: check-vars ## Validate Terraform configuration
	@echo "🔍 Validating Terraform configuration..."
	@cd $(TF_DIR) && terraform validate

fmt: ## Format Terraform code
	@echo "🎨 Formatting Terraform code..."
	@cd $(TF_DIR) && terraform fmt -recursive

plan: check-vars ## Create Terraform deployment plan
	@echo "📋 Creating deployment plan..."
	@cd $(TF_DIR) && terraform plan

apply: check-vars ## Apply Terraform configuration (deploy infrastructure)
	@echo "🚀 Deploying infrastructure..."
	@echo "⚠️  This will create real resources in OCI!"
	@read -p "Continue? (y/N): " confirm && [ "$$confirm" = "y" ]
	@cd $(TF_DIR) && terraform apply

destroy: ## Destroy all infrastructure
	@echo "💥 Destroying infrastructure..."
	@echo "⚠️  This will permanently delete all resources!"
	@read -p "Are you sure? Type 'destroy' to confirm: " confirm && [ "$$confirm" = "destroy" ]
	@cd $(TF_DIR) && terraform destroy

# Server management (requires deployed infrastructure)
get-ip: ## Get server public IP
	@cd $(TF_DIR) && terraform output -raw public_ip 2>/dev/null || echo "No server deployed"

ssh: ## SSH into the Minecraft server
	@echo "🔌 Connecting to server..."
	@PUBLIC_IP=$$(cd $(TF_DIR) && terraform output -raw public_ip 2>/dev/null); \
	if [ -z "$$PUBLIC_IP" ]; then \
		echo "❌ No server found. Deploy first with 'make apply'"; \
		exit 1; \
	fi; \
	echo "Connecting to: $$PUBLIC_IP"; \
	ssh ubuntu@$$PUBLIC_IP

status: ## Check Minecraft server status
	@echo "📊 Checking server status..."
	@PUBLIC_IP=$$(cd $(TF_DIR) && terraform output -raw public_ip 2>/dev/null); \
	if [ -z "$$PUBLIC_IP" ]; then \
		echo "❌ No server found. Deploy first with 'make apply'"; \
		exit 1; \
	fi; \
	echo "Server IP: $$PUBLIC_IP"; \
	ssh ubuntu@$$PUBLIC_IP "sudo systemctl status purpur --no-pager; echo ''; echo 'Recent logs:'; sudo journalctl -u purpur --no-pager -n 10"

logs: ## View server logs
	@echo "📄 Viewing server logs..."
	@PUBLIC_IP=$$(cd $(TF_DIR) && terraform output -raw public_ip 2>/dev/null); \
	if [ -z "$$PUBLIC_IP" ]; then \
		echo "❌ No server found. Deploy first with 'make apply'"; \
		exit 1; \
	fi; \
	ssh ubuntu@$$PUBLIC_IP "sudo journalctl -u purpur -f"

info: ## Show server information
	@echo "ℹ️  Server information..."
	@PUBLIC_IP=$$(cd $(TF_DIR) && terraform output -raw public_ip 2>/dev/null); \
	if [ -z "$$PUBLIC_IP" ]; then \
		echo "❌ No server found. Deploy first with 'make apply'"; \
		exit 1; \
	fi; \
	MINECRAFT_ADDRESS=$$(cd $(TF_DIR) && terraform output -raw minecraft_address 2>/dev/null); \
	SSH_COMMAND=$$(cd $(TF_DIR) && terraform output -raw ssh_command 2>/dev/null); \
	echo ""; \
	echo "🎮 Minecraft Server Info"; \
	echo "========================"; \
	echo "Public IP:       $$PUBLIC_IP"; \
	echo "Minecraft:       $$MINECRAFT_ADDRESS"; \
	echo "SSH Command:     $$SSH_COMMAND"; \
	echo ""; \
	echo "📊 Server Status:"; \
	ssh ubuntu@$$PUBLIC_IP "sudo /opt/minecraft/manage-server.sh info" 2>/dev/null || echo "Could not retrieve server info"

backup: ## Create server backup
	@echo "💾 Creating server backup..."
	@PUBLIC_IP=$$(cd $(TF_DIR) && terraform output -raw public_ip 2>/dev/null); \
	if [ -z "$$PUBLIC_IP" ]; then \
		echo "❌ No server found. Deploy first with 'make apply'"; \
		exit 1; \
	fi; \
	ssh ubuntu@$$PUBLIC_IP "sudo /opt/minecraft/manage-server.sh backup"

restart: ## Restart Minecraft server
	@echo "🔄 Restarting Minecraft server..."
	@PUBLIC_IP=$$(cd $(TF_DIR) && terraform output -raw public_ip 2>/dev/null); \
	if [ -z "$$PUBLIC_IP" ]; then \
		echo "❌ No server found. Deploy first with 'make apply'"; \
		exit 1; \
	fi; \
	ssh ubuntu@$$PUBLIC_IP "sudo systemctl restart purpur && sleep 5 && sudo systemctl status purpur --no-pager"

update: ## Update Purpur server
	@echo "⬆️  Updating Purpur server..."
	@PUBLIC_IP=$$(cd $(TF_DIR) && terraform output -raw public_ip 2>/dev/null); \
	if [ -z "$$PUBLIC_IP" ]; then \
		echo "❌ No server found. Deploy first with 'make apply'"; \
		exit 1; \
	fi; \
	ssh ubuntu@$$PUBLIC_IP "sudo -u minecraft /opt/minecraft/update-purpur.sh"

# Development commands
clean: ## Clean Terraform cache and state backups
	@echo "🧹 Cleaning up..."
	@cd $(TF_DIR) && rm -rf .terraform/
	@cd $(TF_DIR) && rm -f terraform.tfstate.backup
	@cd $(TF_DIR) && rm -f tfplan
	@cd $(TF_DIR) && rm -f destroy.tfplan
	@echo "✅ Cleanup complete"

setup: ## Initial setup - copy example files and show next steps
	@echo "🛠️  Initial setup..."
	@if [ ! -f "$(TF_DIR)/terraform.tfvars" ]; then \
		cp "$(TF_DIR)/terraform.tfvars.example" "$(TF_DIR)/terraform.tfvars"; \
		echo "✅ Created terraform.tfvars from example"; \
	else \
		echo "ℹ️  terraform.tfvars already exists"; \
	fi
	@echo ""
	@echo "📋 Next steps:"
	@echo "1. Edit $(TF_DIR)/terraform.tfvars with your OCI details"
	@echo "2. Generate OCI API keys and SSH keys (see README.md)"
	@echo "3. Run 'make init' to initialize Terraform"
	@echo "4. Run 'make plan' to see what will be created"
	@echo "5. Run 'make apply' to deploy the server"

# Validation commands  
check: fmt validate ## Run all checks (format and validate)
	@echo "✅ All checks passed"

test-connection: ## Test connection to deployed server
	@echo "🧪 Testing server connection..."
	@PUBLIC_IP=$$(cd $(TF_DIR) && terraform output -raw public_ip 2>/dev/null); \
	if [ -z "$$PUBLIC_IP" ]; then \
		echo "❌ No server found. Deploy first with 'make apply'"; \
		exit 1; \
	fi; \
	echo "Testing SSH connection to $$PUBLIC_IP..."; \
	if ssh -o ConnectTimeout=10 -o BatchMode=yes ubuntu@$$PUBLIC_IP "echo 'SSH connection successful'"; then \
		echo "✅ SSH connection working"; \
	else \
		echo "❌ SSH connection failed"; \
		exit 1; \
	fi; \
	echo "Testing Minecraft port..."; \
	if nc -z -w5 $$PUBLIC_IP 25565; then \
		echo "✅ Minecraft port is open"; \
	else \
		echo "⚠️  Minecraft port not accessible (server may still be starting)"; \
	fi

# Show current state
state: ## Show current Terraform state
	@cd $(TF_DIR) && terraform state list 2>/dev/null || echo "No Terraform state found"

outputs: ## Show Terraform outputs
	@cd $(TF_DIR) && terraform output 2>/dev/null || echo "No outputs available"

# Quick deployment
quick-deploy: init plan apply info ## Quick deployment: init, plan, apply, and show info
	@echo "🎉 Quick deployment complete!"

# Full setup from scratch
full-setup: setup init check quick-deploy ## Complete setup from scratch
	@echo "🎊 Full setup complete! Your Minecraft server is ready!"