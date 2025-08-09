#!/bin/bash
# Secrets Organization and Database Setup Script
# Author: Jeeva
# Date: August 9, 2025

echo "=== Secrets Organization and Database Setup ==="

# Set Vault address
export VAULT_ADDR="http://127.0.0.1:8200"

# Enable KV v2 secrets engine for static secrets
echo "Enabling KV v2 secrets engine..."
vault secrets enable -path=secret kv-v2

# Create secret hierarchy structure
echo "Creating secret hierarchy structure..."

# LDAP secrets organization
echo "Setting up LDAP secrets..."
vault kv put secret/ldap/prod/connection \
    server="ldap.company.com" \
    port="636" \
    bind_dn="cn=vault,ou=service,dc=company,dc=com" \
    bind_password="example-password" \
    user_base="ou=users,dc=company,dc=com" \
    group_base="ou=groups,dc=company,dc=com"

vault kv put secret/ldap/nonprod/connection \
    server="ldap-dev.company.com" \
    port="389" \
    bind_dn="cn=vault,ou=service,dc=dev,dc=company,dc=com" \
    bind_password="dev-password" \
    user_base="ou=users,dc=dev,dc=company,dc=com" \
    group_base="ou=groups,dc=dev,dc=company,dc=com"

# Enable database secrets engine
echo "Enabling database secrets engine..."
vault secrets enable database

# Configure Oracle database connection
echo "Configuring Oracle database..."
vault write database/config/oracle-prod \
    plugin_name="oracle-database-plugin" \
    connection_url="oracle://{{username}}:{{password}}@oracle.company.com:1521/PROD" \
    allowed_roles="oracle-readonly,oracle-readwrite" \
    username="vault_user" \
    password="oracle-vault-password"

# Configure PostgreSQL database connection
echo "Configuring PostgreSQL database..."
vault write database/config/postgres-prod \
    plugin_name="postgresql-database-plugin" \
    connection_url="postgresql://{{username}}:{{password}}@postgres.company.com:5432/proddb?sslmode=require" \
    allowed_roles="postgres-readonly,postgres-readwrite" \
    username="vault_user" \
    password="postgres-vault-password"

# Configure MySQL database connection
echo "Configuring MySQL database..."
vault write database/config/mysql-prod \
    plugin_name="mysql-database-plugin" \
    connection_url="{{username}}:{{password}}@tcp(mysql.company.com:3306)/" \
    allowed_roles="mysql-readonly,mysql-readwrite" \
    username="vault_user" \
    password="mysql-vault-password"

# Create database roles
echo "Creating database roles..."

# Oracle roles
vault write database/roles/oracle-readonly \
    db_name="oracle-prod" \
    creation_statements="CREATE USER {{name}} IDENTIFIED BY \"{{password}}\"; GRANT SELECT ON schema.* TO {{name}};" \
    default_ttl="1h" \
    max_ttl="24h"

vault write database/roles/oracle-readwrite \
    db_name="oracle-prod" \
    creation_statements="CREATE USER {{name}} IDENTIFIED BY \"{{password}}\"; GRANT SELECT, INSERT, UPDATE, DELETE ON schema.* TO {{name}};" \
    default_ttl="4h" \
    max_ttl="8h"

# PostgreSQL roles
vault write database/roles/postgres-readonly \
    db_name="postgres-prod" \
    creation_statements="CREATE ROLE \"{{name}}\" WITH LOGIN PASSWORD '{{password}}' VALID UNTIL '{{expiration}}'; GRANT SELECT ON ALL TABLES IN SCHEMA public TO \"{{name}}\";" \
    default_ttl="1h" \
    max_ttl="24h"

vault write database/roles/postgres-readwrite \
    db_name="postgres-prod" \
    creation_statements="CREATE ROLE \"{{name}}\" WITH LOGIN PASSWORD '{{password}}' VALID UNTIL '{{expiration}}'; GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO \"{{name}}\";" \
    default_ttl="4h" \
    max_ttl="8h"

# MySQL roles
vault write database/roles/mysql-readonly \
    db_name="mysql-prod" \
    creation_statements="CREATE USER '{{name}}'@'%' IDENTIFIED BY '{{password}}'; GRANT SELECT ON *.* TO '{{name}}'@'%';" \
    default_ttl="1h" \
    max_ttl="24h"

vault write database/roles/mysql-readwrite \
    db_name="mysql-prod" \
    creation_statements="CREATE USER '{{name}}'@'%' IDENTIFIED BY '{{password}}'; GRANT SELECT, INSERT, UPDATE, DELETE ON *.* TO '{{name}}'@'%';" \
    default_ttl="4h" \
    max_ttl="8h"

# Store additional database configuration secrets
echo "Storing additional database secrets..."
vault kv put secret/db/oracle/prod \
    connection_pool_size="10" \
    timeout="30" \
    ssl_mode="required" \
    backup_retention="30d"

vault kv put secret/db/postgres/prod \
    connection_pool_size="20" \
    timeout="30" \
    ssl_mode="require" \
    maintenance_window="02:00-04:00"

vault kv put secret/db/mysql/prod \
    connection_pool_size="15" \
    timeout="30" \
    ssl_mode="REQUIRED" \
    charset="utf8mb4"

# Store SSH configuration secrets
echo "Storing SSH configuration secrets..."
vault kv put secret/ssh/bastion \
    hosts="bastion1.company.com,bastion2.company.com" \
    port="22" \
    allowed_users="ec2-user,ubuntu" \
    jump_host="true"

vault kv put secret/ssh/admin \
    emergency_access="true" \
    audit_required="true" \
    session_recording="enabled" \
    max_session_time="4h"

echo "Secrets organization setup complete!"
echo ""
echo "Secret Structure Created:"
echo "  secret/"
echo "  ├── ldap/"
echo "  │   ├── prod/"
echo "  │   └── nonprod/"
echo "  ├── db/"
echo "  │   ├── oracle/"
echo "  │   ├── postgres/"
echo "  │   └── mysql/"
echo "  └── ssh/"
echo "      ├── bastion/"
echo "      └── admin/"
echo ""
echo "Database roles created with TTLs:"
echo "  *-readonly: 1h default, 24h max"
echo "  *-readwrite: 4h default, 8h max"
