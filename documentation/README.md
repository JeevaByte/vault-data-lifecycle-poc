# HashiCorp Vault POC - Data Lifecycle Management
## Implementation Guide

**Author:** Jeeva  
**Date:** August 9, 2025  
**Version:** 1.0

---

## Table of Contents

1. [Overview](#overview)
2. [Architecture](#architecture)
3. [Prerequisites](#prerequisites)
4. [Installation and Setup](#installation-and-setup)
5. [GitHub Authentication](#github-authentication)
6. [SSH Certificate Management](#ssh-certificate-management)
7. [Secrets Organization](#secrets-organization)
8. [Database Integration](#database-integration)
9. [Security Best Practices](#security-best-practices)
10. [Monitoring and Auditing](#monitoring-and-auditing)
11. [Troubleshooting](#troubleshooting)
12. [Next Steps](#next-steps)

---

## Overview

This POC demonstrates a comprehensive HashiCorp Vault implementation for data lifecycle management, featuring:

- **GitHub-based authentication** for seamless developer experience
- **SSH certificate management** with short-lived certificates (8-hour TTL)
- **Organized secrets hierarchy** for different environments and systems
- **Database credential rotation** with dynamic secrets
- **Comprehensive auditing** and monitoring capabilities

### Key Benefits

- **Enhanced Security**: Short-lived certificates and dynamic credentials
- **Improved Compliance**: Comprehensive audit trails and access controls
- **Developer Productivity**: GitHub integration for familiar authentication
- **Operational Excellence**: Automated rotation and monitoring

---

## Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   GitHub Org    │    │   HashiCorp     │    │   Target        │
│                 │    │     Vault       │    │   Systems       │
│  ┌───────────┐  │    │                 │    │                 │
│  │ Teams:    │  │    │ ┌─────────────┐ │    │ ┌─────────────┐ │
│  │• ssh-admins│◄─┼────┤│GitHub Auth  │ │    │ │SSH Servers  │ │
│  │• db-admins │  │    │ └─────────────┘ │    │ └─────────────┘ │
│  │• devops   │  │    │                 │    │                 │
│  └───────────┘  │    │ ┌─────────────┐ │    │ ┌─────────────┐ │
└─────────────────┘    │ │SSH Engine   │◄┼────┤│Databases    │ │
                       │ └─────────────┘ │    │ └─────────────┘ │
                       │                 │    │                 │
                       │ ┌─────────────┐ │    │ ┌─────────────┐ │
                       │ │DB Engine    │◄┼────┤│LDAP Servers │ │
                       │ └─────────────┘ │    │ └─────────────┘ │
                       │                 │    │                 │
                       │ ┌─────────────┐ │    └─────────────────┘
                       │ │KV Store     │ │
                       │ └─────────────┘ │
                       └─────────────────┘
```

---

## Prerequisites

### Software Requirements

1. **HashiCorp Vault** (v1.15+ recommended)
   ```bash
   # Download from: https://www.vaultproject.io/downloads
   ```

2. **Git** for repository access
3. **curl** or **jq** for API interactions
4. **OpenSSH client** for SSH certificate testing

### GitHub Organization Setup

1. **Create GitHub Teams** (if not existing):
   - `vault-admins` - Full Vault administrative access
   - `ssh-admins` - SSH certificate management
   - `db-admins` - Database credential management
   - `ldap-admins` - LDAP credential management
   - `devops` - Combined SSH and DB access
   - `infrastructure` - SSH, DB, and LDAP access

2. **Personal Access Tokens**:
   - Users need GitHub PATs with `read:org` scope
   - Tokens should have appropriate expiration (recommend 1-8 hours)

### Network Requirements

- Vault server accessible on `127.0.0.1:8200`
- Outbound HTTPS access to GitHub API
- Access to target SSH servers and databases

---

## Installation and Setup

### 1. Initial Vault Configuration

1. **Start Vault Server**:
   ```bash
   # Linux/macOS
   vault server -config=vault-config/vault.hcl
   
   # Windows
   vault server -config=vault-config\vault.hcl
   ```

2. **Initialize and Unseal**:
   ```bash
   # Linux/macOS
   ./scripts/01-vault-init.sh
   
   # Windows
   scripts\01-vault-init.bat
   ```

3. **Save Unseal Keys**: Store the generated keys securely (vault-keys.txt)

### 2. Environment Variables

Set the following environment variables:

```bash
# Linux/macOS
export VAULT_ADDR="http://127.0.0.1:8200"
export VAULT_TOKEN="<your-root-token>"

# Windows
set VAULT_ADDR=http://127.0.0.1:8200
set VAULT_TOKEN=<your-root-token>
```

---

## GitHub Authentication

### Setup Process

1. **Configure GitHub Authentication**:
   ```bash
   # Linux/macOS
   ./scripts/02-github-auth.sh
   
   # Windows
   scripts\02-github-auth.bat
   ```

2. **Test Authentication**:
   ```bash
   vault login -method=github token=<your-github-token>
   ```

### Team Mappings

| GitHub Team | Vault Policies | Description |
|-------------|----------------|-------------|
| vault-admins | admin-policy | Full administrative access |
| ssh-admins | ssh-policy | SSH certificate management |
| db-admins | db-policy | Database credential access |
| ldap-admins | ldap-policy | LDAP credential access |
| devops | ssh-policy, db-policy | Combined access |
| infrastructure | ssh-policy, db-policy, ldap-policy | Broad infrastructure access |

### GitHub Token Requirements

Users must create GitHub Personal Access Tokens with:
- **Scope**: `read:org`
- **Organization access**: Enabled for your organization
- **Expiration**: Recommended 1-8 hours for security

---

## SSH Certificate Management

### Configuration

1. **Setup SSH Secrets Engine**:
   ```bash
   # Linux/macOS
   ./scripts/03-ssh-setup.sh
   
   # Windows
   scripts\03-ssh-setup.bat
   ```

2. **Configure SSH Servers**:
   Add the CA public key to your SSH servers:
   ```bash
   # Copy ssh-ca-public-key.pub to your servers
   sudo cp ssh-ca-public-key.pub /etc/ssh/
   
   # Add to sshd_config
   echo "TrustedUserCAKeys /etc/ssh/ssh-ca-public-key.pub" >> /etc/ssh/sshd_config
   
   # Restart SSH service
   sudo systemctl restart sshd
   ```

### SSH Roles and TTLs

| Role | Users | TTL | Max TTL | Use Case |
|------|-------|-----|---------|----------|
| my-role | * | 8h | 24h | Regular developers |
| admin-role | root,admin,sudo | 4h | 8h | Administrative access |
| bastion-role | ec2-user,ubuntu,centos | 2h | 4h | Bastion host access |

### Certificate Generation

1. **Generate SSH Key Pair** (if needed):
   ```bash
   ssh-keygen -t rsa -b 2048 -f ~/.ssh/id_rsa
   ```

2. **Request Certificate**:
   ```bash
   vault write ssh/sign/my-role public_key=@~/.ssh/id_rsa.pub
   ```

3. **Save Certificate**:
   ```bash
   vault write -field=signed_key ssh/sign/my-role public_key=@~/.ssh/id_rsa.pub > ~/.ssh/id_rsa-cert.pub
   ```

4. **Use Certificate**:
   ```bash
   ssh -i ~/.ssh/id_rsa -o CertificateFile=~/.ssh/id_rsa-cert.pub user@server.com
   ```

### Certificate Validation

Verify certificate details:
```bash
ssh-keygen -L -f ~/.ssh/id_rsa-cert.pub
```

---

## Secrets Organization

### Hierarchy Structure

```
secret/
├── ldap/
│   ├── prod/
│   │   └── connection (server, port, bind_dn, etc.)
│   └── nonprod/
│       └── connection (dev server details)
├── db/
│   ├── oracle/
│   │   └── prod (connection_pool_size, timeout, etc.)
│   ├── postgres/
│   │   └── prod (maintenance_window, ssl_mode, etc.)
│   └── mysql/
│       └── prod (charset, connection_pool_size, etc.)
└── ssh/
    ├── bastion/
    │   └── (hosts, port, allowed_users)
    └── admin/
        └── (emergency_access, audit_required, etc.)
```

### Setup

1. **Create Secrets Organization**:
   ```bash
   ./scripts/04-secrets-organization.sh
   ```

2. **Access Secrets**:
   ```bash
   # Read LDAP production config
   vault kv get secret/ldap/prod/connection
   
   # Read database configuration
   vault kv get secret/db/oracle/prod
   ```

---

## Database Integration

### Supported Databases

- **Oracle**: Production database with readonly/readwrite roles
- **PostgreSQL**: Application database with granular permissions
- **MySQL**: Web application database with connection pooling

### Dynamic Credentials

1. **Request Database Credentials**:
   ```bash
   # Oracle readonly access (1h TTL)
   vault read database/creds/oracle-readonly
   
   # PostgreSQL readwrite access (4h TTL)
   vault read database/creds/postgres-readwrite
   ```

2. **Credential Rotation**:
   - Automatic rotation based on TTL
   - Manual revocation available
   - Audit trail for all operations

### Connection Examples

```bash
# Oracle connection
ORACLE_CREDS=$(vault read -format=json database/creds/oracle-readonly)
USERNAME=$(echo $ORACLE_CREDS | jq -r '.data.username')
PASSWORD=$(echo $ORACLE_CREDS | jq -r '.data.password')

sqlplus $USERNAME/$PASSWORD@oracle.company.com:1521/PROD

# PostgreSQL connection
PG_CREDS=$(vault read -format=json database/creds/postgres-readonly)
PG_USER=$(echo $PG_CREDS | jq -r '.data.username')
PG_PASS=$(echo $PG_CREDS | jq -r '.data.password')

psql -h postgres.company.com -U $PG_USER -d proddb
```

---

## Security Best Practices

### 1. Principle of Least Privilege

- **Team-based access**: Users only access resources their team requires
- **Time-limited credentials**: All credentials have appropriate TTLs
- **Regular reviews**: Periodic access reviews and team membership validation

### 2. Credential Hygiene

- **Short TTLs**: SSH certificates expire in 2-8 hours
- **Automatic rotation**: Database credentials rotate automatically
- **No long-lived secrets**: Eliminate static credentials where possible

### 3. Audit and Compliance

- **Comprehensive logging**: All Vault operations logged
- **Real-time monitoring**: Automated alerts for suspicious activity
- **Regular backups**: Automated daily backups with retention

### 4. Access Patterns

```bash
# Good: Use GitHub authentication
vault login -method=github token=<github-token>

# Avoid: Direct token authentication (except for automation)
vault auth <direct-token>

# Good: Request short-lived credentials
vault read database/creds/mysql-readonly

# Avoid: Storing long-lived database passwords
```

### 5. Emergency Procedures

1. **Break-glass Access**: Root token stored securely for emergencies
2. **Revocation Process**: Ability to revoke all certificates/credentials
3. **Backup Authentication**: Alternative auth method for GitHub outages

---

## Monitoring and Auditing

### Audit Configuration

1. **Enable Audit Logging**:
   ```bash
   ./scripts/05-audit-monitoring.sh
   ```

2. **Log Locations**:
   - **File audit**: `./audit-logs/vault-audit.log`
   - **Socket audit**: `127.0.0.1:9090` (TCP)

### Monitoring Scripts

1. **Health Monitoring**:
   ```bash
   ./scripts/monitor-vault.sh &
   ```

2. **Real-time Alerts**:
   ```bash
   ./scripts/vault-alerts.sh &
   ```

3. **Automated Backups**:
   ```bash
   # Run daily via cron
   ./scripts/vault-backup.sh
   ```

### Key Metrics to Monitor

- **Authentication failures**: Failed login attempts
- **Policy violations**: Permission denied errors
- **Certificate requests**: SSH certificate generation patterns
- **Database access**: Dynamic credential usage
- **Vault health**: Seal status and performance

### Sample Queries

```bash
# Failed authentication attempts
grep '"error".*"auth"' ./audit-logs/vault-audit.log

# SSH certificate requests
grep '"path":"ssh/sign"' ./audit-logs/vault-audit.log

# Database credential access
grep '"path":"database/creds"' ./audit-logs/vault-audit.log

# Root token usage
grep '"display_name":"root"' ./audit-logs/vault-audit.log
```

---

## Troubleshooting

### Common Issues

#### 1. GitHub Authentication Failures

**Symptoms**: `vault login -method=github` fails
**Solutions**:
- Verify GitHub token has `read:org` scope
- Confirm user is member of the GitHub organization
- Check team membership matches Vault policy mappings
- Validate token expiration

#### 2. SSH Certificate Issues

**Symptoms**: SSH connection with certificate fails
**Solutions**:
- Verify CA public key is configured on target server
- Check certificate validity: `ssh-keygen -L -f cert.pub`
- Confirm TTL hasn't expired
- Validate user permissions in SSH role

#### 3. Database Connection Problems

**Symptoms**: Dynamic credentials don't work
**Solutions**:
- Test database plugin connectivity
- Verify database user permissions for Vault
- Check network connectivity to database
- Validate credential TTL and expiration

#### 4. Policy Permission Errors

**Symptoms**: "permission denied" errors
**Solutions**:
- Review user's GitHub team memberships
- Validate policy mappings
- Check policy syntax and paths
- Confirm secret engine is enabled

### Debug Commands

```bash
# Check Vault status
vault status

# List auth methods
vault auth list

# List policies
vault policy list

# Test policy capabilities
vault auth -method=github token=<token>
vault token capabilities secret/ldap/prod

# View audit logs
tail -f ./audit-logs/vault-audit.log
```

### Log Analysis

Monitor these patterns in audit logs:
- High frequency of permission denied errors
- Unusual access patterns
- Failed authentication attempts
- Root token usage outside of emergencies

---

## Next Steps

### Phase 2 Enhancements

1. **High Availability**:
   - Configure Vault cluster with Consul backend
   - Implement load balancing
   - Set up automated failover

2. **Advanced Secret Engines**:
   - PKI engine for TLS certificate management
   - TOTP for multi-factor authentication
   - Transit engine for encryption as a service

3. **Integration Improvements**:
   - CI/CD pipeline integration
   - Kubernetes integration with Vault Agent
   - Cloud provider secret engines (AWS, Azure, GCP)

4. **Operational Enhancements**:
   - Terraform automation for Vault configuration
   - Ansible playbooks for deployment
   - Grafana dashboards for monitoring

### Production Considerations

1. **Infrastructure**:
   - Dedicated Vault cluster
   - Network segmentation
   - Load balancers with health checks

2. **Security Hardening**:
   - TLS encryption for all communications
   - Hardware security modules (HSM)
   - Regular security assessments

3. **Operational Procedures**:
   - Disaster recovery procedures
   - Incident response playbooks
   - Regular access reviews

4. **Compliance**:
   - SOC 2 Type II compliance
   - PCI DSS considerations
   - GDPR data protection measures

---

## Contact and Support

**POC Owner**: Jeeva  
**Email**: [Your Email]  
**Documentation Version**: 1.0  
**Last Updated**: August 9, 2025

For questions or issues with this POC implementation, please refer to:
- HashiCorp Vault Documentation: https://www.vaultproject.io/docs
- GitHub Authentication: https://docs.github.com/en/authentication
- This implementation guide and troubleshooting section

---

*This POC demonstrates enterprise-grade secret management capabilities with HashiCorp Vault, providing a foundation for production deployment and ongoing data lifecycle management.*
