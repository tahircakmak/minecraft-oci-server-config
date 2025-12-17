#!/bin/bash
# Cost monitoring script for OCI Always Free resources
# Helps track usage to avoid exceeding free tier limits

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if we have terraform outputs
if [ ! -d "infra/terraform" ]; then
    echo -e "${RED}Error: Run this script from the repository root${NC}"
    exit 1
fi

cd infra/terraform

echo "💰 OCI Always Free - Resource Usage Monitor"
echo "==========================================="
echo ""

# Check if terraform state exists
if ! terraform state list >/dev/null 2>&1; then
    echo -e "${YELLOW}⚠️  No Terraform state found. Deploy infrastructure first.${NC}"
    exit 1
fi

echo -e "${BLUE}📊 Current Resource Usage:${NC}"
echo ""

# Get current resources
echo "🖥️  Compute Instances:"
INSTANCES=$(terraform state list | grep "oci_core_instance" | wc -l)
echo "   Active instances: $INSTANCES/2 (Always Free limit)"

if terraform state show oci_core_instance.minecraft_server >/dev/null 2>&1; then
    SHAPE=$(terraform state show oci_core_instance.minecraft_server | grep "shape " | awk '{print $3}' | tr -d '"')
    echo "   Instance shape: $SHAPE"
    
    if [ "$SHAPE" = "VM.Standard.A1.Flex" ]; then
        OCPUS=$(terraform state show oci_core_instance.minecraft_server | grep "ocpus " | awk '{print $3}')
        MEMORY=$(terraform state show oci_core_instance.minecraft_server | grep "memory_in_gbs " | awk '{print $3}')
        echo "   OCPUs: $OCPUS/4 (Always Free A1.Flex limit)"
        echo "   Memory: ${MEMORY}GB/24GB (Always Free A1.Flex limit)"
        
        # Check if within limits
        if [ "$OCPUS" -gt 4 ]; then
            echo -e "   ${RED}❌ OCPU usage exceeds Always Free limit!${NC}"
        else
            echo -e "   ${GREEN}✅ OCPU usage within Always Free limit${NC}"
        fi
        
        if [ "$MEMORY" -gt 24 ]; then
            echo -e "   ${RED}❌ Memory usage exceeds Always Free limit!${NC}"
        else
            echo -e "   ${GREEN}✅ Memory usage within Always Free limit${NC}"
        fi
    elif [ "$SHAPE" = "VM.Standard.E2.1.Micro" ]; then
        echo -e "   ${GREEN}✅ Using Always Free E2.Micro instance${NC}"
    else
        echo -e "   ${RED}❌ Instance shape not eligible for Always Free!${NC}"
    fi
fi

echo ""
echo "💾 Block Storage:"
if terraform state show oci_core_instance.minecraft_server >/dev/null 2>&1; then
    BOOT_SIZE=$(terraform state show oci_core_instance.minecraft_server | grep "boot_volume_size_in_gbs" | awk '{print $3}')
    echo "   Boot volume: ${BOOT_SIZE}GB/200GB (Always Free total limit)"
    
    if [ "$BOOT_SIZE" -gt 200 ]; then
        echo -e "   ${RED}❌ Storage exceeds Always Free limit!${NC}"
    else
        echo -e "   ${GREEN}✅ Storage within Always Free limit${NC}"
    fi
fi

echo ""
echo "🌐 Network Resources:"
VCNS=$(terraform state list | grep "oci_core_vcn" | wc -l)
echo "   VCNs: $VCNS/2 (Always Free limit)"

if [ "$VCNS" -gt 2 ]; then
    echo -e "   ${RED}❌ VCN count exceeds Always Free limit!${NC}"
else
    echo -e "   ${GREEN}✅ VCN count within Always Free limit${NC}"
fi

echo ""
echo -e "${BLUE}💡 Always Free Limits Summary:${NC}"
echo "================================"
echo "Compute:"
echo "  • 2 VM instances total"
echo "  • VM.Standard.E2.1.Micro: 1 OCPU, 1GB RAM (unlimited)"
echo "  • VM.Standard.A1.Flex: Up to 4 OCPUs, 24GB RAM total"
echo ""
echo "Storage:"
echo "  • 200 GB total block storage"
echo "  • Includes boot volumes and additional volumes"
echo ""
echo "Network:"
echo "  • 2 VCNs"
echo "  • 1 reserved public IP"
echo "  • Security lists, route tables (unlimited)"
echo ""

echo -e "${BLUE}🔍 Cost Monitoring Tips:${NC}"
echo "========================"
echo "1. Monitor your OCI Console billing page regularly"
echo "2. Set up billing alerts in OCI Console"
echo "3. This script only checks Terraform-managed resources"
echo "4. Other resources in your tenancy may affect limits"
echo "5. Always Free is subject to Oracle's terms and availability"
echo ""

echo -e "${BLUE}📈 Resource Optimization:${NC}"
echo "========================="
if [ -n "$SHAPE" ] && [ "$SHAPE" = "VM.Standard.A1.Flex" ]; then
    CURRENT_OCPUS=${OCPUS:-0}
    CURRENT_MEMORY=${MEMORY:-0}
    
    REMAINING_OCPUS=$((4 - CURRENT_OCPUS))
    REMAINING_MEMORY=$((24 - CURRENT_MEMORY))
    
    echo "Remaining A1.Flex capacity:"
    echo "  • OCPUs: $REMAINING_OCPUS"
    echo "  • Memory: ${REMAINING_MEMORY}GB"
    
    if [ "$REMAINING_OCPUS" -gt 0 ] && [ "$REMAINING_MEMORY" -gt 0 ]; then
        echo -e "${GREEN}✅ You can still increase instance resources${NC}"
    else
        echo -e "${YELLOW}⚠️  Instance at maximum Always Free capacity${NC}"
    fi
fi

echo ""
echo "For real-time billing information, visit:"
echo "https://cloud.oracle.com/billing"