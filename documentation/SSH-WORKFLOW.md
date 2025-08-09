# SSH Certificate Usage Workflow

## Overview

This document details the complete workflow for using SSH certificates with HashiCorp Vault, from initial setup to daily usage patterns.

## Certificate Lifecycle

```mermaid
graph LR
    A[User Authenticates] --> B[Request Certificate]
    B --> C[Vault Validates]
    C --> D[Certificate Issued]
    D --> E[SSH Connection]
    E --> F[Certificate Expires]
    F --> A
```

## Daily Workflow

### 1. Morning Setup (Once per day)

```bash
# Authenticate with GitHub token
vault login -method=github token=YOUR_GITHUB_TOKEN

# Verify your permissions
vault token capabilities ssh/sign/my-role
```

### 2. Generate SSH Certificate

```bash
# For regular users (8-hour TTL)
vault write ssh/sign/my-role public_key=@~/.ssh/id_rsa.pub

# Save the certificate
vault write -field=signed_key ssh/sign/my-role public_key=@~/.ssh/id_rsa.pub > ~/.ssh/id_rsa-cert.pub

# For admin users (4-hour TTL)
vault write ssh/sign/admin-role public_key=@~/.ssh/id_rsa.pub
vault write -field=signed_key ssh/sign/admin-role public_key=@~/.ssh/id_rsa.pub > ~/.ssh/id_rsa-admin-cert.pub
```

### 3. Connect to Servers

```bash
# Regular connection
ssh -i ~/.ssh/id_rsa -o CertificateFile=~/.ssh/id_rsa-cert.pub user@server.com

# Admin connection
ssh -i ~/.ssh/id_rsa -o CertificateFile=~/.ssh/id_rsa-admin-cert.pub admin@server.com

# Bastion host connection
vault write ssh/sign/bastion-role public_key=@~/.ssh/id_rsa.pub
vault write -field=signed_key ssh/sign/bastion-role public_key=@~/.ssh/id_rsa.pub > ~/.ssh/id_rsa-bastion-cert.pub
ssh -i ~/.ssh/id_rsa -o CertificateFile=~/.ssh/id_rsa-bastion-cert.pub ec2-user@bastion.company.com
```

### 4. Certificate Validation

```bash
# Check certificate details
ssh-keygen -L -f ~/.ssh/id_rsa-cert.pub

# Verify expiration time
ssh-keygen -L -f ~/.ssh/id_rsa-cert.pub | grep "Valid:"

# Test certificate before use
ssh-keygen -T ~/.ssh/id_rsa-cert.pub
```

## SSH Client Configuration

### ~/.ssh/config

```ssh-config
# Default configuration for certificate-based authentication
Host *.company.com
    User your-username
    IdentityFile ~/.ssh/id_rsa
    CertificateFile ~/.ssh/id_rsa-cert.pub
    PreferredAuthentications publickey

# Admin servers
Host admin-*.company.com
    User admin
    IdentityFile ~/.ssh/id_rsa
    CertificateFile ~/.ssh/id_rsa-admin-cert.pub
    PreferredAuthentications publickey

# Bastion hosts
Host bastion*.company.com
    User ec2-user
    IdentityFile ~/.ssh/id_rsa
    CertificateFile ~/.ssh/id_rsa-bastion-cert.pub
    PreferredAuthentications publickey
```

## Automation Scripts

### Daily Certificate Renewal

```bash
#!/bin/bash
# daily-cert-renewal.sh

VAULT_ADDR="http://127.0.0.1:8200"
CERT_DIR="$HOME/.ssh"
GITHUB_TOKEN_FILE="$HOME/.github-token"

# Read GitHub token
if [ -f "$GITHUB_TOKEN_FILE" ]; then
    GITHUB_TOKEN=$(cat "$GITHUB_TOKEN_FILE")
else
    echo "GitHub token file not found: $GITHUB_TOKEN_FILE"
    exit 1
fi

# Authenticate with Vault
vault login -method=github token="$GITHUB_TOKEN"

# Generate new certificate
vault write -field=signed_key ssh/sign/my-role \
    public_key=@"$CERT_DIR/id_rsa.pub" > "$CERT_DIR/id_rsa-cert.pub"

# Verify certificate
if ssh-keygen -L -f "$CERT_DIR/id_rsa-cert.pub" > /dev/null 2>&1; then
    echo "Certificate generated successfully"
    ssh-keygen -L -f "$CERT_DIR/id_rsa-cert.pub" | grep "Valid:"
else
    echo "Certificate generation failed"
    exit 1
fi
```

### Certificate Status Check

```bash
#!/bin/bash
# check-cert-status.sh

CERT_FILE="$HOME/.ssh/id_rsa-cert.pub"

if [ ! -f "$CERT_FILE" ]; then
    echo "Certificate not found: $CERT_FILE"
    exit 1
fi

# Get certificate expiration
EXPIRY=$(ssh-keygen -L -f "$CERT_FILE" | grep "Valid:" | sed 's/.*to //')
EXPIRY_EPOCH=$(date -d "$EXPIRY" +%s 2>/dev/null)
CURRENT_EPOCH=$(date +%s)

if [ $? -ne 0 ]; then
    echo "Could not parse certificate expiration time"
    exit 1
fi

TIME_LEFT=$((EXPIRY_EPOCH - CURRENT_EPOCH))
HOURS_LEFT=$((TIME_LEFT / 3600))

if [ $TIME_LEFT -lt 0 ]; then
    echo "Certificate has EXPIRED"
    exit 2
elif [ $HOURS_LEFT -lt 1 ]; then
    echo "Certificate expires in $((TIME_LEFT / 60)) minutes"
    exit 1
elif [ $HOURS_LEFT -lt 2 ]; then
    echo "Certificate expires in $HOURS_LEFT hour(s)"
    exit 1
else
    echo "Certificate valid for $HOURS_LEFT hour(s)"
    exit 0
fi
```

## Server Configuration

### SSH Server Setup (/etc/ssh/sshd_config)

```bash
# Add Vault CA public key
TrustedUserCAKeys /etc/ssh/ssh-ca-public-key.pub

# Optional: Require certificate authentication
PubkeyAuthentication yes
AuthorizedKeysFile none

# Enhanced logging for certificate usage
LogLevel VERBOSE

# Optional: Restrict certificate permissions
AuthorizedPrincipalsFile /etc/ssh/authorized_principals/%u
```

### Certificate Validation Script

```bash
#!/bin/bash
# validate-cert-access.sh (run on SSH server)

# Log certificate details
CERT_SERIAL=$(echo "$SSH_USER_CERT" | ssh-keygen -L -f - | grep "Serial:" | awk '{print $2}')
CERT_USER=$(echo "$SSH_USER_CERT" | ssh-keygen -L -f - | grep "Valid:" | awk '{print $3}')

logger "SSH certificate login: Serial=$CERT_SERIAL User=$CERT_USER Client=$SSH_CLIENT"

# Optional: Additional validation logic
# - Check certificate serial against revocation list
# - Validate user permissions for specific servers
# - Log access for audit purposes
```

## Best Practices

### Security

1. **Regular Renewal**: Generate new certificates daily or when needed
2. **Principle of Least Privilege**: Use appropriate roles (regular vs admin vs bastion)
3. **Certificate Validation**: Always verify certificate before use
4. **Token Management**: Store GitHub tokens securely, rotate regularly

### Operational

1. **Automation**: Use scripts for daily certificate generation
2. **Monitoring**: Set up alerts for certificate expiration
3. **Backup Authentication**: Have alternative access methods available
4. **Documentation**: Keep track of server configurations and access patterns

### Troubleshooting

1. **Certificate Rejection**: Verify CA public key on target server
2. **Permission Denied**: Check role permissions and user mappings
3. **Authentication Failed**: Verify GitHub token and team membership
4. **Connection Timeout**: Check network connectivity and SSH server status

## Emergency Procedures

### Certificate Revocation

```bash
# List active certificates (admin only)
vault list ssh/certs

# Revoke specific certificate (admin only)
vault write ssh/revoke serial_number=<certificate_serial>

# Emergency: Disable SSH secrets engine
vault secrets disable ssh
```

### Alternative Access

1. **Emergency User**: Maintain break-glass SSH access
2. **Console Access**: Direct server console access
3. **Bastion Recovery**: Alternative bastion host access

---

This workflow ensures secure, auditable, and efficient SSH access management while maintaining the flexibility needed for daily operations.
