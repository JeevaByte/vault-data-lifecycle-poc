# Admin Policy - Full Access
# Provides administrative access to all Vault resources

# Allow all operations on auth methods
path "auth/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

# Allow all operations on secret engines
path "secret/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

# Allow all operations on SSH secrets engine
path "ssh/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

# Allow all operations on database secrets engine
path "db/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

# Allow all operations on LDAP secrets engine
path "ldap/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

# Allow all operations on policies
path "sys/policies/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

# Allow all operations on mounts
path "sys/mounts/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

# Allow all operations on audit
path "sys/audit/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

# Allow reading capabilities
path "sys/capabilities/*" {
  capabilities = ["create", "update"]
}

# Allow reading health status
path "sys/health" {
  capabilities = ["read", "sudo"]
}
