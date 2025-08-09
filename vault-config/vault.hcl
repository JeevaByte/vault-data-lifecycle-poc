# HashiCorp Vault Configuration for Data Lifecycle Management POC
# Author: Jeeva
# Date: August 9, 2025

# Storage backend configuration
storage "file" {
  path = "./vault-data"
}

# HTTP listener configuration
listener "tcp" {
  address     = "127.0.0.1:8200"
  tls_disable = true
}

# API address
api_addr = "http://127.0.0.1:8200"

# Cluster address (for HA setups)
cluster_addr = "https://127.0.0.1:8201"

# UI configuration
ui = true

# Disable mlock for development (not recommended for production)
disable_mlock = true

# Default lease TTL
default_lease_ttl = "168h"  # 7 days

# Maximum lease TTL
max_lease_ttl = "720h"      # 30 days

# Log level
log_level = "Info"

# Enable raw endpoint (useful for debugging)
raw_storage_endpoint = true

# Plugin directory
plugin_directory = "./vault-plugins"
