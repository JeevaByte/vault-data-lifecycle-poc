# LDAP Secrets Management Policy
# Allows LDAP credential rotation and management

# Allow reading LDAP credentials for production
path "ldap/creds/prod/*" {
  capabilities = ["read"]
}

# Allow reading LDAP credentials for non-production
path "ldap/creds/nonprod/*" {
  capabilities = ["read"]
}

# Allow reading LDAP configurations
path "ldap/config/*" {
  capabilities = ["read"]
}

# Allow reading LDAP roles
path "ldap/roles/*" {
  capabilities = ["read", "list"]
}

# Allow reading static secrets for LDAP configurations
path "secret/data/ldap/*" {
  capabilities = ["read", "list"]
}

# Allow managing LDAP connections for admin users
path "ldap/config/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Allow managing LDAP roles for admin users
path "ldap/roles/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}
