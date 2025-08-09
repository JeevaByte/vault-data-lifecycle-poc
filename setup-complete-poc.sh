#!/bin/bash
# Master Setup Script for HashiCorp Vault POC
# Author: Jeeva
# Date: August 9, 2025

set -euo pipefail

echo "================================================================"
echo "   HashiCorp Vault POC - Data Lifecycle Management"
echo "   Complete Setup and Configuration"
echo "================================================================"
echo

# Set Vault address
export VAULT_ADDR="http://127.0.0.1:8200"

echo "[1/6] Checking prerequisites..."

# Check if Vault is installed
if ! command -v vault &> /dev/null; then
    echo "ERROR: HashiCorp Vault not found in PATH"
    echo "Please install Vault from: https://www.vaultproject.io/downloads"
    exit 1
fi

echo "     ✓ HashiCorp Vault found"

# Check if Vault is running
if ! vault status &> /dev/null; then
    echo
    echo "ERROR: Vault server is not running"
    echo "Please start Vault server first:"
    echo "     vault server -config=vault-config/vault.hcl"
    echo
    echo "In a separate terminal window, then re-run this script."
    exit 1
fi

echo "     ✓ Vault server is running"

echo
echo "[2/6] Initializing Vault (if needed)..."
if ! bash scripts/01-vault-init.sh; then
    echo "ERROR: Vault initialization failed"
    exit 1
fi

echo
echo "[3/6] Setting up GitHub authentication..."
if ! bash scripts/02-github-auth.sh; then
    echo "ERROR: GitHub authentication setup failed"
    exit 1
fi

echo
echo "[4/6] Configuring SSH secrets engine..."
if ! bash scripts/03-ssh-setup.sh; then
    echo "ERROR: SSH setup failed"
    exit 1
fi

echo
echo "[5/6] Organizing secrets structure..."
if ! bash scripts/04-secrets-organization.sh; then
    echo "Warning: Secrets organization setup had issues"
    echo "You may need to run this manually"
fi

echo
echo "[6/6] Setting up audit and monitoring..."
if ! bash scripts/05-audit-monitoring.sh; then
    echo "Warning: Audit setup had issues"
    echo "You may need to run this manually"
fi

echo
echo "================================================================"
echo "                    SETUP COMPLETE!"
echo "================================================================"
echo
echo "Next Steps:"
echo
echo "1. Test GitHub Authentication:"
echo "   vault login -method=github token=YOUR_GITHUB_TOKEN"
echo
echo "2. Generate SSH Certificate:"
echo "   vault write ssh/sign/my-role public_key=@~/.ssh/id_rsa.pub"
echo
echo "3. Configure SSH Servers:"
echo "   Copy ssh-ca-public-key.pub to your SSH servers"
echo "   Add to /etc/ssh/sshd_config: TrustedUserCAKeys /etc/ssh/ssh-ca-public-key.pub"
echo
echo "4. Review Documentation:"
echo "   documentation/README.md         - Complete implementation guide"
echo "   documentation/QUICKSTART.md     - Quick start guide"
echo "   documentation/SSH-WORKFLOW.md   - SSH certificate workflow"
echo
echo "5. Monitor Vault:"
echo "   scripts/monitor-vault.sh         - Health monitoring"
echo "   audit-logs/vault-audit.log       - Audit trail"
echo
echo "================================================================"
echo "                 POC Ready for Testing!"
echo "================================================================"
