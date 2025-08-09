#!/bin/bash
# HashiCorp Vault Initial Setup Script for Data Lifecycle Management POC
# Author: Jeeva
# Date: August 9, 2025

echo "=== HashiCorp Vault POC Setup ==="
echo "Setting up Vault for Data Lifecycle Management"

# Set Vault address
export VAULT_ADDR="http://127.0.0.1:8200"

# Check if Vault is running
echo "Checking Vault status..."
vault status 2>/dev/null
if [ $? -ne 0 ]; then
    echo "Error: Vault is not running. Please start Vault first."
    echo "Run: vault server -config=vault-config/vault.hcl"
    exit 1
fi

# Initialize Vault if not already initialized
echo "Checking if Vault is initialized..."
vault status | grep -q "Initialized.*true"
if [ $? -ne 0 ]; then
    echo "Initializing Vault..."
    vault operator init -key-shares=5 -key-threshold=3 > vault-keys.txt
    echo "Vault keys saved to vault-keys.txt - KEEP THIS SECURE!"
    
    # Extract unseal keys
    UNSEAL_KEY_1=$(grep 'Unseal Key 1:' vault-keys.txt | awk '{print $4}')
    UNSEAL_KEY_2=$(grep 'Unseal Key 2:' vault-keys.txt | awk '{print $4}')
    UNSEAL_KEY_3=$(grep 'Unseal Key 3:' vault-keys.txt | awk '{print $4}')
    
    # Unseal Vault
    echo "Unsealing Vault..."
    vault operator unseal $UNSEAL_KEY_1
    vault operator unseal $UNSEAL_KEY_2
    vault operator unseal $UNSEAL_KEY_3
    
    # Extract root token
    ROOT_TOKEN=$(grep 'Initial Root Token:' vault-keys.txt | awk '{print $4}')
    echo "Root token: $ROOT_TOKEN"
    
    # Authenticate with root token
    vault auth $ROOT_TOKEN
else
    echo "Vault is already initialized."
    echo "Please unseal Vault and authenticate before proceeding."
fi

echo "=== Vault Setup Complete ==="
