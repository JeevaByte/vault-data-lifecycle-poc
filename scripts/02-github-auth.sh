#!/bin/bash
# GitHub Authentication Configuration Script
# Author: Jeeva
# Date: August 9, 2025

echo "=== GitHub Authentication Setup ==="

# Set Vault address
export VAULT_ADDR="http://127.0.0.1:8200"

# Enable GitHub auth method
echo "Enabling GitHub authentication method..."
vault auth enable github

# Configure GitHub organization
echo "Please enter your GitHub organization name:"
read GITHUB_ORG

vault write auth/github/config organization=$GITHUB_ORG

# Upload policies
echo "Uploading Vault policies..."
vault policy write admin-policy policies/admin-policy.hcl
vault policy write ssh-policy policies/ssh-policy.hcl
vault policy write db-policy policies/db-policy.hcl
vault policy write ldap-policy policies/ldap-policy.hcl

# Map GitHub teams to policies
echo "Mapping GitHub teams to Vault policies..."

# Admin team mapping
vault write auth/github/map/teams/vault-admins value=admin-policy

# SSH team mapping
vault write auth/github/map/teams/ssh-admins value=ssh-policy

# Database team mapping
vault write auth/github/map/teams/db-admins value=db-policy

# LDAP team mapping
vault write auth/github/map/teams/ldap-admins value=ldap-policy

# Create combined policies for cross-functional teams
echo "Creating combined policies..."

# DevOps team gets SSH and DB access
vault write auth/github/map/teams/devops value=ssh-policy,db-policy

# Infrastructure team gets all access except admin
vault write auth/github/map/teams/infrastructure value=ssh-policy,db-policy,ldap-policy

echo "GitHub authentication configuration complete!"
echo ""
echo "Team Mappings:"
echo "  vault-admins    -> admin-policy"
echo "  ssh-admins      -> ssh-policy"
echo "  db-admins       -> db-policy"
echo "  ldap-admins     -> ldap-policy"
echo "  devops          -> ssh-policy,db-policy"
echo "  infrastructure  -> ssh-policy,db-policy,ldap-policy"
echo ""
echo "Users can now authenticate using:"
echo "  vault login -method=github token=<github-personal-token>"
