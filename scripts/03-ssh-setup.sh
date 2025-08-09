#!/bin/bash
# SSH Secrets Engine Configuration Script
# Author: Jeeva
# Date: August 9, 2025

echo "=== SSH Secrets Engine Setup ==="

# Set Vault address
export VAULT_ADDR="http://127.0.0.1:8200"

# Enable SSH secrets engine
echo "Enabling SSH secrets engine..."
vault secrets enable ssh

# Generate CA key pair
echo "Generating SSH CA key pair..."
vault write ssh/config/ca generate_signing_key=true

# Create SSH role for regular users
echo "Creating SSH role for regular users..."
vault write ssh/roles/my-role -<<"EOF"
{
  "key_type": "ca",
  "allow_user_certificates": true,
  "allowed_users": "*",
  "allowed_extensions": "permit-pty,permit-port-forwarding",
  "default_extensions": [
    {
      "permit-pty": ""
    }
  ],
  "ttl": "8h0m0s",
  "max_ttl": "24h0m0s",
  "allowed_critical_options": "",
  "default_critical_options": {}
}
EOF

# Create SSH role for admin users
echo "Creating SSH role for admin users..."
vault write ssh/roles/admin-role -<<"EOF"
{
  "key_type": "ca",
  "allow_user_certificates": true,
  "allowed_users": "root,admin,sudo",
  "allowed_extensions": "permit-pty,permit-port-forwarding,permit-agent-forwarding",
  "default_extensions": [
    {
      "permit-pty": "",
      "permit-port-forwarding": "",
      "permit-agent-forwarding": ""
    }
  ],
  "ttl": "4h0m0s",
  "max_ttl": "8h0m0s",
  "allowed_critical_options": "",
  "default_critical_options": {}
}
EOF

# Create SSH role for bastion hosts
echo "Creating SSH role for bastion hosts..."
vault write ssh/roles/bastion-role -<<"EOF"
{
  "key_type": "ca",
  "allow_user_certificates": true,
  "allowed_users": "ec2-user,ubuntu,centos",
  "allowed_extensions": "permit-pty",
  "default_extensions": [
    {
      "permit-pty": ""
    }
  ],
  "ttl": "2h0m0s",
  "max_ttl": "4h0m0s",
  "allowed_critical_options": "",
  "default_critical_options": {}
}
EOF

# Get the public CA key for server configuration
echo "Getting SSH CA public key..."
vault read -field=public_key ssh/config/ca > ssh-ca-public-key.pub

echo "SSH secrets engine configuration complete!"
echo ""
echo "SSH CA public key saved to: ssh-ca-public-key.pub"
echo "Add this to your SSH servers' /etc/ssh/sshd_config:"
echo "  TrustedUserCAKeys /etc/ssh/ssh-ca-public-key.pub"
echo ""
echo "Available SSH roles:"
echo "  my-role      - Regular users (8h TTL)"
echo "  admin-role   - Admin users (4h TTL)"
echo "  bastion-role - Bastion hosts (2h TTL)"
echo ""
echo "To generate SSH certificate:"
echo "  vault write ssh/sign/my-role public_key=@~/.ssh/id_rsa.pub"
