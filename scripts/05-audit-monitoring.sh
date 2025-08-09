#!/bin/bash
# Audit and Monitoring Setup Script
# Author: Jeeva
# Date: August 9, 2025

echo "=== Audit and Monitoring Setup ==="

# Set Vault address
export VAULT_ADDR="http://127.0.0.1:8200"

# Create audit log directory
mkdir -p ./audit-logs

# Enable file audit device
echo "Enabling file audit logging..."
vault audit enable file file_path=./audit-logs/vault-audit.log

# Enable socket audit device for real-time monitoring
echo "Enabling socket audit logging..."
vault audit enable socket address=127.0.0.1:9090 socket_type=tcp

# Create monitoring script
echo "Creating monitoring script..."
cat > scripts/monitor-vault.sh << 'EOF'
#!/bin/bash
# Vault Monitoring Script

VAULT_ADDR="http://127.0.0.1:8200"
LOG_FILE="./audit-logs/vault-monitor.log"

echo "$(date): Starting Vault monitoring..." >> $LOG_FILE

while true; do
    # Check Vault health
    HEALTH=$(vault status -format=json 2>/dev/null | jq -r '.sealed')
    
    if [ "$HEALTH" = "false" ]; then
        echo "$(date): Vault is healthy and unsealed" >> $LOG_FILE
    else
        echo "$(date): WARNING - Vault is sealed or unreachable!" >> $LOG_FILE
        # Send alert (implement your alerting mechanism here)
    fi
    
    # Check for recent failed authentications
    RECENT_FAILURES=$(tail -n 100 ./audit-logs/vault-audit.log | grep -c '"type":"request".*"error"')
    if [ $RECENT_FAILURES -gt 5 ]; then
        echo "$(date): WARNING - High number of authentication failures: $RECENT_FAILURES" >> $LOG_FILE
    fi
    
    # Sleep for 5 minutes
    sleep 300
done
EOF

chmod +x scripts/monitor-vault.sh

# Create log rotation configuration
echo "Creating log rotation configuration..."
cat > vault-logrotate << 'EOF'
./audit-logs/vault-audit.log {
    daily
    rotate 30
    compress
    delaycompress
    missingok
    notifempty
    create 0644 vault vault
    postrotate
        # Reload Vault audit device if needed
        # vault audit disable file
        # vault audit enable file file_path=./audit-logs/vault-audit.log
    endscript
}
EOF

# Create alerting script template
echo "Creating alerting script template..."
cat > scripts/vault-alerts.sh << 'EOF'
#!/bin/bash
# Vault Alerting Script Template

SLACK_WEBHOOK_URL="YOUR_SLACK_WEBHOOK_URL"
EMAIL_RECIPIENT="admin@company.com"

send_slack_alert() {
    local message="$1"
    curl -X POST -H 'Content-type: application/json' \
        --data "{\"text\":\"🚨 Vault Alert: $message\"}" \
        $SLACK_WEBHOOK_URL
}

send_email_alert() {
    local message="$1"
    echo "$message" | mail -s "Vault Alert" $EMAIL_RECIPIENT
}

# Monitor for specific events
tail -f ./audit-logs/vault-audit.log | while read line; do
    # Check for root token usage
    if echo "$line" | grep -q '"display_name":"root"'; then
        send_slack_alert "Root token used for authentication"
    fi
    
    # Check for policy violations
    if echo "$line" | grep -q '"error":"permission denied"'; then
        USER=$(echo "$line" | jq -r '.auth.display_name // "unknown"')
        PATH=$(echo "$line" | jq -r '.request.path // "unknown"')
        send_slack_alert "Permission denied for user $USER accessing $PATH"
    fi
    
    # Check for failed SSH certificate requests
    if echo "$line" | grep -q '"path":"ssh/sign".*"error"'; then
        USER=$(echo "$line" | jq -r '.auth.display_name // "unknown"')
        send_slack_alert "Failed SSH certificate request from user $USER"
    fi
done
EOF

chmod +x scripts/vault-alerts.sh

# Create backup script
echo "Creating backup script..."
cat > scripts/vault-backup.sh << 'EOF'
#!/bin/bash
# Vault Backup Script

BACKUP_DIR="./backups"
DATE=$(date +%Y%m%d_%H%M%S)
VAULT_ADDR="http://127.0.0.1:8200"

mkdir -p $BACKUP_DIR

echo "Creating Vault snapshot backup..."
vault operator raft snapshot save $BACKUP_DIR/vault-snapshot-$DATE.snap

# Backup policies
echo "Backing up policies..."
mkdir -p $BACKUP_DIR/policies-$DATE
vault policy list | while read policy; do
    if [ "$policy" != "default" ] && [ "$policy" != "root" ]; then
        vault policy read $policy > $BACKUP_DIR/policies-$DATE/$policy.hcl
    fi
done

# Backup auth methods configuration
echo "Backing up auth methods..."
vault auth list -format=json > $BACKUP_DIR/auth-methods-$DATE.json

# Backup secrets engines configuration
echo "Backing up secrets engines..."
vault secrets list -format=json > $BACKUP_DIR/secrets-engines-$DATE.json

# Compress backup
tar -czf $BACKUP_DIR/vault-backup-$DATE.tar.gz \
    $BACKUP_DIR/vault-snapshot-$DATE.snap \
    $BACKUP_DIR/policies-$DATE \
    $BACKUP_DIR/auth-methods-$DATE.json \
    $BACKUP_DIR/secrets-engines-$DATE.json

# Clean up individual files
rm -rf $BACKUP_DIR/vault-snapshot-$DATE.snap \
       $BACKUP_DIR/policies-$DATE \
       $BACKUP_DIR/auth-methods-$DATE.json \
       $BACKUP_DIR/secrets-engines-$DATE.json

# Keep only last 7 backups
find $BACKUP_DIR -name "vault-backup-*.tar.gz" -mtime +7 -delete

echo "Backup completed: $BACKUP_DIR/vault-backup-$DATE.tar.gz"
EOF

chmod +x scripts/vault-backup.sh

echo "Audit and monitoring setup complete!"
echo ""
echo "Audit logging enabled to:"
echo "  File: ./audit-logs/vault-audit.log"
echo "  Socket: 127.0.0.1:9090 (TCP)"
echo ""
echo "Available monitoring scripts:"
echo "  scripts/monitor-vault.sh   - Continuous health monitoring"
echo "  scripts/vault-alerts.sh    - Real-time alerting"
echo "  scripts/vault-backup.sh    - Automated backups"
echo ""
echo "To start monitoring:"
echo "  ./scripts/monitor-vault.sh &"
echo ""
echo "To configure log rotation, copy vault-logrotate to /etc/logrotate.d/"
