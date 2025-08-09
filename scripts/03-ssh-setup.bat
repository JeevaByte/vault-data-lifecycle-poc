@echo off
REM SSH Secrets Engine Configuration Script for Windows
REM Author: Jeeva
REM Date: August 9, 2025

echo === SSH Secrets Engine Setup ===

REM Set Vault address
set VAULT_ADDR=http://127.0.0.1:8200

REM Enable SSH secrets engine
echo Enabling SSH secrets engine...
vault secrets enable ssh

REM Generate CA key pair
echo Generating SSH CA key pair...
vault write ssh/config/ca generate_signing_key=true

REM Create SSH role for regular users
echo Creating SSH role for regular users...
echo {                                                                     > ssh-role-config.json
echo   "key_type": "ca",                                                  >> ssh-role-config.json
echo   "allow_user_certificates": true,                                   >> ssh-role-config.json
echo   "allowed_users": "*",                                              >> ssh-role-config.json
echo   "allowed_extensions": "permit-pty,permit-port-forwarding",         >> ssh-role-config.json
echo   "default_extensions": [                                            >> ssh-role-config.json
echo     {                                                                >> ssh-role-config.json
echo       "permit-pty": ""                                               >> ssh-role-config.json
echo     }                                                                >> ssh-role-config.json
echo   ],                                                                 >> ssh-role-config.json
echo   "ttl": "8h0m0s",                                                   >> ssh-role-config.json
echo   "max_ttl": "24h0m0s",                                              >> ssh-role-config.json
echo   "allowed_critical_options": "",                                    >> ssh-role-config.json
echo   "default_critical_options": {}                                     >> ssh-role-config.json
echo }                                                                    >> ssh-role-config.json

vault write ssh/roles/my-role @ssh-role-config.json

REM Create SSH role for admin users
echo Creating SSH role for admin users...
echo {                                                                               > ssh-admin-role-config.json
echo   "key_type": "ca",                                                            >> ssh-admin-role-config.json
echo   "allow_user_certificates": true,                                             >> ssh-admin-role-config.json
echo   "allowed_users": "root,admin,sudo",                                          >> ssh-admin-role-config.json
echo   "allowed_extensions": "permit-pty,permit-port-forwarding,permit-agent-forwarding", >> ssh-admin-role-config.json
echo   "default_extensions": [                                                      >> ssh-admin-role-config.json
echo     {                                                                          >> ssh-admin-role-config.json
echo       "permit-pty": "",                                                        >> ssh-admin-role-config.json
echo       "permit-port-forwarding": "",                                            >> ssh-admin-role-config.json
echo       "permit-agent-forwarding": ""                                            >> ssh-admin-role-config.json
echo     }                                                                          >> ssh-admin-role-config.json
echo   ],                                                                           >> ssh-admin-role-config.json
echo   "ttl": "4h0m0s",                                                             >> ssh-admin-role-config.json
echo   "max_ttl": "8h0m0s",                                                         >> ssh-admin-role-config.json
echo   "allowed_critical_options": "",                                              >> ssh-admin-role-config.json
echo   "default_critical_options": {}                                               >> ssh-admin-role-config.json
echo }                                                                              >> ssh-admin-role-config.json

vault write ssh/roles/admin-role @ssh-admin-role-config.json

REM Get the public CA key for server configuration
echo Getting SSH CA public key...
vault read -field=public_key ssh/config/ca > ssh-ca-public-key.pub

REM Clean up temporary files
del ssh-role-config.json
del ssh-admin-role-config.json

echo SSH secrets engine configuration complete!
echo.
echo SSH CA public key saved to: ssh-ca-public-key.pub
echo Add this to your SSH servers' /etc/ssh/sshd_config:
echo   TrustedUserCAKeys /etc/ssh/ssh-ca-public-key.pub
echo.
echo Available SSH roles:
echo   my-role      - Regular users (8h TTL)
echo   admin-role   - Admin users (4h TTL)
echo.
echo To generate SSH certificate:
echo   vault write ssh/sign/my-role public_key=@~/.ssh/id_rsa.pub

pause
