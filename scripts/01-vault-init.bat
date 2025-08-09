@echo off
REM HashiCorp Vault Initial Setup Script for Windows
REM Author: Jeeva
REM Date: August 9, 2025

echo === HashiCorp Vault POC Setup ===
echo Setting up Vault for Data Lifecycle Management

REM Set Vault address
set VAULT_ADDR=http://127.0.0.1:8200

REM Check if Vault is running
echo Checking Vault status...
vault status >nul 2>&1
if %errorlevel% neq 0 (
    echo Error: Vault is not running. Please start Vault first.
    echo Run: vault server -config=vault-config/vault.hcl
    exit /b 1
)

REM Check if Vault is initialized
echo Checking if Vault is initialized...
vault status | findstr "Initialized.*true" >nul
if %errorlevel% neq 0 (
    echo Initializing Vault...
    vault operator init -key-shares=5 -key-threshold=3 > vault-keys.txt
    echo Vault keys saved to vault-keys.txt - KEEP THIS SECURE!
    
    echo Please manually unseal Vault using the keys from vault-keys.txt
    echo Run the following commands:
    echo vault operator unseal ^<key1^>
    echo vault operator unseal ^<key2^>
    echo vault operator unseal ^<key3^>
    echo.
    echo Then authenticate using the root token:
    echo vault auth ^<root-token^>
) else (
    echo Vault is already initialized.
    echo Please unseal Vault and authenticate before proceeding.
)

echo === Vault Setup Complete ===
pause
