# Database Secrets Management Policy
# Allows database credential rotation and management

# Allow reading database credentials
path "db/creds/oracle/*" {
  capabilities = ["read"]
}

path "db/creds/postgres/*" {
  capabilities = ["read"]
}

path "db/creds/mysql/*" {
  capabilities = ["read"]
}

# Allow reading database configurations
path "db/config/*" {
  capabilities = ["read"]
}

# Allow reading database roles
path "db/roles/*" {
  capabilities = ["read", "list"]
}

# Allow managing database connections for admin users
path "db/config/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Allow managing database roles for admin users
path "db/roles/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Allow reading static secrets for database configurations
path "secret/data/db/*" {
  capabilities = ["read", "list"]
}
