# Quick Start Guide - HashiCorp Vault POC

## Prerequisites Checklist

- [ ] HashiCorp Vault installed
- [ ] GitHub organization with appropriate teams
- [ ] GitHub personal access token with `read:org` scope
- [ ] OpenSSH client installed
- [ ] Administrative access to target SSH servers

## 10-Minute Setup

### Step 1: Start Vault Server (2 minutes)

```bash
# Navigate to POC directory
cd "C:\Users\Jeeva\Pictures\Data Lifecycle Management POC"

# Start Vault server
vault server -config=vault-config\vault.hcl
```

### Step 2: Initialize Vault (2 minutes)

Open a new terminal window:

```bash
# Windows
scripts\01-vault-init.bat

# Save the unseal keys and root token from vault-keys.txt
```

### Step 3: Configure GitHub Authentication (2 minutes)

```bash
# Windows
scripts\02-github-auth.bat

# Enter your GitHub organization name when prompted
```

### Step 4: Setup SSH Certificates (2 minutes)

```bash
# Windows
scripts\03-ssh-setup.bat

# Copy ssh-ca-public-key.pub to your SSH servers
```

### Step 5: Test Authentication (2 minutes)

```bash
# Test GitHub login
vault login -method=github token=YOUR_GITHUB_TOKEN

# Test SSH certificate generation
vault write ssh/sign/my-role public_key=@%USERPROFILE%\.ssh\id_rsa.pub
```

## Quick Test Commands

### Verify Setup
```bash
# Check Vault status
vault status

# List enabled auth methods
vault auth list

# List secrets engines
vault secrets list

# Test your permissions
vault token capabilities secret/ldap/prod
```

### Generate SSH Certificate
```bash
# Generate certificate
vault write -field=signed_key ssh/sign/my-role public_key=@%USERPROFILE%\.ssh\id_rsa.pub > %USERPROFILE%\.ssh\id_rsa-cert.pub

# View certificate details
ssh-keygen -L -f %USERPROFILE%\.ssh\id_rsa-cert.pub
```

### Access Database Credentials
```bash
# Get readonly database access
vault read database/creds/postgres-readonly

# Get readwrite access (if authorized)
vault read database/creds/postgres-readwrite
```

## Common First-Run Issues

### Issue: "GitHub authentication failed"
**Solution**: Verify your GitHub token has `read:org` scope and you're a member of the configured organization.

### Issue: "Permission denied" errors
**Solution**: Check your GitHub team membership matches the configured Vault policies.

### Issue: "SSH certificate rejected"
**Solution**: Ensure the CA public key is installed on your target SSH server.

## Next Steps

1. **Configure your SSH servers** with the generated CA public key
2. **Set up database connections** for your specific databases
3. **Create additional GitHub teams** as needed
4. **Enable monitoring** with the provided scripts
5. **Review the full documentation** in `documentation/README.md`

## Need Help?

- Check the full documentation: `documentation/README.md`
- Review troubleshooting section for common issues
- Examine audit logs: `audit-logs/vault-audit.log`

---

**Total Setup Time**: ~10 minutes  
**Prerequisites Setup**: ~15 minutes  
**Full POC Exploration**: ~1 hour
