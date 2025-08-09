# SSH Certificate Management Policy
# Allows SSH certificate generation and management

# Allow signing SSH certificates
path "ssh/sign/my-role" {
  capabilities = ["create", "update"]
}

# Allow listing SSH certificates
path "ssh/creds/my-role" {
  capabilities = ["read", "list"]
}

# Allow reading SSH CA public key
path "ssh/public_key" {
  capabilities = ["read"]
}

# Allow reading SSH role configuration
path "ssh/roles/my-role" {
  capabilities = ["read"]
}

# Allow managing SSH certificates for admin users
path "ssh/sign/admin-role" {
  capabilities = ["create", "update"]
}

# Allow listing SSH roles
path "ssh/roles" {
  capabilities = ["list"]
}

# Allow reading SSH configuration
path "ssh/config/ca" {
  capabilities = ["read"]
}
