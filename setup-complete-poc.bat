@echo off
REM Master Setup Script for HashiCorp Vault POC
REM Author: Jeeva
REM Date: August 9, 2025

echo ================================================================
echo    HashiCorp Vault POC - Data Lifecycle Management
echo    Complete Setup and Configuration
echo ================================================================
echo.

REM Set Vault address
set VAULT_ADDR=http://127.0.0.1:8200

echo [1/6] Checking prerequisites...
vault version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: HashiCorp Vault not found in PATH
    echo Please install Vault from: https://www.vaultproject.io/downloads
    pause
    exit /b 1
)

echo     ✓ HashiCorp Vault found

REM Check if Vault is running
vault status >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo ERROR: Vault server is not running
    echo Please start Vault server first:
    echo     vault server -config=vault-config\vault.hcl
    echo.
    echo In a separate terminal window, then re-run this script.
    pause
    exit /b 1
)

echo     ✓ Vault server is running

echo.
echo [2/6] Initializing Vault (if needed)...
call scripts\01-vault-init.bat
if %errorlevel% neq 0 (
    echo ERROR: Vault initialization failed
    pause
    exit /b 1
)

echo.
echo [3/6] Setting up GitHub authentication...
call scripts\02-github-auth.bat
if %errorlevel% neq 0 (
    echo ERROR: GitHub authentication setup failed
    pause
    exit /b 1
)

echo.
echo [4/6] Configuring SSH secrets engine...
call scripts\03-ssh-setup.bat
if %errorlevel% neq 0 (
    echo ERROR: SSH setup failed
    pause
    exit /b 1
)

echo.
echo [5/6] Organizing secrets structure...
call scripts\04-secrets-organization.sh
if %errorlevel% neq 0 (
    echo Warning: Secrets organization setup had issues
    echo You may need to run this manually
)

echo.
echo [6/6] Setting up audit and monitoring...
call scripts\05-audit-monitoring.sh
if %errorlevel% neq 0 (
    echo Warning: Audit setup had issues
    echo You may need to run this manually
)

echo.
echo ================================================================
echo                    SETUP COMPLETE!
echo ================================================================
echo.
echo Next Steps:
echo.
echo 1. Test GitHub Authentication:
echo    vault login -method=github token=YOUR_GITHUB_TOKEN
echo.
echo 2. Generate SSH Certificate:
echo    vault write ssh/sign/my-role public_key=@%USERPROFILE%\.ssh\id_rsa.pub
echo.
echo 3. Configure SSH Servers:
echo    Copy ssh-ca-public-key.pub to your SSH servers
echo    Add to /etc/ssh/sshd_config: TrustedUserCAKeys /etc/ssh/ssh-ca-public-key.pub
echo.
echo 4. Review Documentation:
echo    documentation\README.md         - Complete implementation guide
echo    documentation\QUICKSTART.md     - Quick start guide
echo    documentation\SSH-WORKFLOW.md   - SSH certificate workflow
echo.
echo 5. Monitor Vault:
echo    scripts\monitor-vault.sh         - Health monitoring
echo    audit-logs\vault-audit.log       - Audit trail
echo.
echo ================================================================
echo                 POC Ready for Testing!
echo ================================================================

pause
