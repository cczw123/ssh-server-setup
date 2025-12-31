#!/bin/bash

# Cross-Platform SSH Server Setup Script
# Supports: Linux (Ubuntu/Debian/CentOS/RHEL) and Windows (via PowerShell)
# Author: SSH Server Setup Project
# Version: 1.0

set -euo pipefail  # Exit on error, undefined variables, and pipe failures

# Script configuration
SCRIPT_NAME="SSH Server Setup"
SCRIPT_VERSION="1.0"
SSH_PORT=22
LOG_FILE="/tmp/ssh-server-setup.log"

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging function
log() {
    local level="$1"
    shift
    local message="$*"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "${timestamp} [${level}] ${message}" | tee -a "$LOG_FILE"
}

# Output functions
info() {
    log "INFO" "$@"
    echo -e "${BLUE}[INFO]${NC} $*"
}

success() {
    log "SUCCESS" "$@"
    echo -e "${GREEN}[SUCCESS]${NC} $*"
}

warning() {
    log "WARNING" "$@"
    echo -e "${YELLOW}[WARNING]${NC} $*"
}

error() {
    log "ERROR" "$@"
    echo -e "${RED}[ERROR]${NC} $*" >&2
}

# Check if running with required privileges
check_privileges() {
    info "Checking system privileges..."
    
    if [[ "$EUID" -eq 0 ]]; then
        success "Running with root privileges"
        return 0
    else
        error "This script requires root privileges to install SSH server and configure firewall"
        info "Please run: sudo $0 $*"
        exit 1
    fi
}

# Detect operating system and distribution
detect_platform() {
    info "Detecting operating system..."
    
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux detection
        if [[ -f /etc/os-release ]]; then
            source /etc/os-release
            OS="Linux"
            DISTRO="$ID"
            DISTRO_VERSION="$VERSION_ID"
            info "Detected Linux: $DISTRO $DISTRO_VERSION"
            
            case "$DISTRO" in
                ubuntu|debian)
                    PLATFORM="ubuntu-debian"
                    ;;
                centos|rhel|rocky|almalinux)
                    PLATFORM="centos-rhel"
                    ;;
                fedora)
                    PLATFORM="centos-rhel"
                    ;;
                *)
                    error "Unsupported Linux distribution: $DISTRO"
                    info "Supported distributions: Ubuntu, Debian, CentOS, RHEL, Rocky, AlmaLinux, Fedora"
                    exit 1
                    ;;
            esac
        else
            error "Cannot determine Linux distribution (missing /etc/os-release)"
            exit 1
        fi
    elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]]; then
        # Windows via Git Bash or Cygwin
        OS="Windows"
        PLATFORM="windows"
        info "Detected Windows (via Git Bash/Cygwin)"
    else
        error "Unsupported operating system: $OSTYPE"
        info "Supported operating systems: Linux, Windows"
        exit 1
    fi
    
    success "Platform detected: $PLATFORM"
}

# Check if SSH is already installed and configured
check_ssh_status() {
    info "Checking SSH server status..."
    
    if command -v sshd >/dev/null 2>&1; then
        if systemctl is-active --quiet sshd 2>/dev/null; then
            success "SSH server is installed and running"
            return 0
        else
            warning "SSH server is installed but not running"
            return 1
        fi
    else
        info "SSH server is not installed"
        return 2
    fi
}

# Display help information
show_help() {
    cat << EOF
$SCRIPT_NAME v$SCRIPT_VERSION

Cross-platform SSH server setup script for Linux and Windows.

USAGE:
    sudo $0 [OPTIONS]

OPTIONS:
    -h, --help          Show this help message
    -v, --version       Show version information
    -p, --port PORT     Specify SSH port (default: $SSH_PORT)
    --no-firewall       Skip firewall configuration
    --dry-run           Show what would be done without making changes
    --uninstall         Remove SSH server and configuration

EXAMPLES:
    sudo $0                    # Install SSH server with default settings
    sudo $0 -p 2222            # Install SSH server on port 2222
    sudo $0 --no-firewall      # Install without configuring firewall
    sudo $0 --dry-run          # Preview installation steps

SUPPORTED PLATFORMS:
    - Linux: Ubuntu, Debian, CentOS, RHEL, Rocky, AlmaLinux, Fedora
    - Windows: Windows 10/11, Windows Server (via PowerShell)

REQUIREMENTS:
    - Root/administrator privileges
    - Internet connection for package installation
    - Supported operating system

For more information, see the documentation at: https://github.com/your-org/ssh-server-setup

EOF
}

# Parse command line arguments
parse_arguments() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            -v|--version)
                echo "$SCRIPT_NAME v$SCRIPT_VERSION"
                exit 0
                ;;
            -p|--port)
                SSH_PORT="$2"
                shift
                ;;
            --no-firewall)
                SKIP_FIREWALL=true
                ;;
            --dry-run)
                DRY_RUN=true
                ;;
            --uninstall)
                UNINSTALL=true
                ;;
            *)
                error "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
        shift
    done
}

# Install SSH server on Ubuntu/Debian systems
install_ssh_ubuntu_debian() {
    info "Installing SSH server on Ubuntu/Debian system..."
    
    # Update package index
    info "Updating package index..."
    if [[ "${DRY_RUN:-false}" == "true" ]]; then
        info "[DRY RUN] Would run: apt update"
    else
        apt update || {
            error "Failed to update package index"
            exit 1
        }
    fi
    
    # Install OpenSSH server
    info "Installing OpenSSH server package..."
    if [[ "${DRY_RUN:-false}" == "true" ]]; then
        info "[DRY RUN] Would run: apt install -y openssh-server"
    else
        apt install -y openssh-server || {
            error "Failed to install OpenSSH server"
            exit 1
        }
    fi
    
    # Generate SSH host keys if they don't exist
    if [[ ! -f /etc/ssh/ssh_host_rsa_key ]]; then
        info "Generating SSH host keys..."
        if [[ "${DRY_RUN:-false}" == "true" ]]; then
            info "[DRY RUN] Would run: ssh-keygen -A"
        else
            ssh-keygen -A || {
                error "Failed to generate SSH host keys"
                exit 1
            }
        fi
    fi
    
    # Configure SSH server
    configure_ssh_server
    
    # Start and enable SSH service
    info "Starting and enabling SSH service..."
    if [[ "${DRY_RUN:-false}" == "true" ]]; then
        info "[DRY RUN] Would run: systemctl enable sshd"
        info "[DRY RUN] Would run: systemctl start sshd"
    else
        systemctl enable sshd || {
            error "Failed to enable SSH service"
            exit 1
        }
        systemctl start sshd || {
            error "Failed to start SSH service"
            exit 1
        }
    fi
    
    # Configure firewall if not skipped
    if [[ "${SKIP_FIREWALL:-false}" != "true" ]]; then
        configure_firewall_ubuntu_debian
    fi
    
    success "SSH server installation completed for Ubuntu/Debian"
}

# Install SSH server on CentOS/RHEL systems
install_ssh_centos_rhel() {
    info "Installing SSH server on CentOS/RHEL system..."
    
    # Update package index
    info "Updating package index..."
    if [[ "${DRY_RUN:-false}" == "true" ]]; then
        info "[DRY RUN] Would run: yum update -y"
    else
        yum update -y || {
            error "Failed to update package index"
            exit 1
        }
    fi
    
    # Install OpenSSH server
    info "Installing OpenSSH server package..."
    if [[ "${DRY_RUN:-false}" == "true" ]]; then
        info "[DRY RUN] Would run: yum install -y openssh-server"
    else
        yum install -y openssh-server || {
            error "Failed to install OpenSSH server"
            exit 1
        }
    fi
    
    # Generate SSH host keys if they don't exist
    if [[ ! -f /etc/ssh/ssh_host_rsa_key ]]; then
        info "Generating SSH host keys..."
        if [[ "${DRY_RUN:-false}" == "true" ]]; then
            info "[DRY RUN] Would run: ssh-keygen -A"
        else
            ssh-keygen -A || {
                error "Failed to generate SSH host keys"
                exit 1
            }
        fi
    fi
    
    # Configure SSH server
    configure_ssh_server
    
    # Start and enable SSH service
    info "Starting and enabling SSH service..."
    if [[ "${DRY_RUN:-false}" == "true" ]]; then
        info "[DRY RUN] Would run: systemctl enable sshd"
        info "[DRY RUN] Would run: systemctl start sshd"
    else
        systemctl enable sshd || {
            error "Failed to enable SSH service"
            exit 1
        }
        systemctl start sshd || {
            error "Failed to start SSH service"
            exit 1
        }
    fi
    
    # Configure firewall if not skipped
    if [[ "${SKIP_FIREWALL:-false}" != "true" ]]; then
        configure_firewall_centos_rhel
    fi
    
    success "SSH server installation completed for CentOS/RHEL"
}

# Configure SSH server with secure settings
configure_ssh_server() {
    info "Configuring SSH server with secure settings..."
    
    local ssh_config="/etc/ssh/sshd_config"
    local backup_config="/etc/ssh/sshd_config.backup.$(date +%Y%m%d_%H%M%S)"
    
    # Backup original configuration
    if [[ -f "$ssh_config" ]]; then
        if [[ "${DRY_RUN:-false}" == "true" ]]; then
            info "[DRY RUN] Would backup SSH config to: $backup_config"
        else
            cp "$ssh_config" "$backup_config" || {
                error "Failed to backup SSH configuration"
                exit 1
            }
            info "SSH configuration backed up to: $backup_config"
        fi
    fi
    
    # Create secure SSH configuration
    local secure_config=$(cat << EOF
# SSH Server Configuration - Generated by SSH Server Setup Script
# Port configuration
Port $SSH_PORT

# Protocol version (only SSH-2 is secure)
Protocol 2

# Host key algorithms
HostKey /etc/ssh/ssh_host_rsa_key
HostKey /etc/ssh/ssh_host_ecdsa_key
HostKey /etc/ssh/ssh_host_ed25519_key

# Logging
SyslogFacility AUTH
LogLevel INFO

# Authentication settings
LoginGraceTime 120
PermitRootLogin no
StrictModes yes

# Public key authentication
PubkeyAuthentication yes
AuthorizedKeysFile .ssh/authorized_keys

# Password authentication (can be disabled for key-only access)
PasswordAuthentication yes
PermitEmptyPasswords no

# Challenge response authentication
ChallengeResponseAuthentication no

# Kerberos options
KerberosAuthentication no
KerberosGetAFSToken no
KerberosOrLocalPasswd no
KerberosTicketCleanup yes

# GSSAPI options
GSSAPIAuthentication no
GSSAPICleanupCredentials yes

# X11 forwarding
X11Forwarding no
X11UseLocalhost yes

# Print last login
PrintMotd no
PrintLastLog yes

# TCP keep alive
TCPKeepAlive yes

# Use PAM authentication
UsePAM yes

# Subsystem configuration
Subsystem sftp /usr/lib/openssh/sftp-server

# Client alive interval (helps prevent connection drops)
ClientAliveInterval 300
ClientAliveCountMax 2

# Max authentication attempts
MaxAuthTries 3

# Max sessions
MaxSessions 10

# Banner (optional - can be customized)
# Banner /etc/ssh/banner

# Allow specific users (uncomment and customize as needed)
# AllowUsers sshuser admin

# Deny specific users (uncomment and customize as needed)
# DenyUsers root guest nobody
EOF
)
    
    # Write new configuration
    if [[ "${DRY_RUN:-false}" == "true" ]]; then
        info "[DRY RUN] Would write secure SSH configuration to: $ssh_config"
    else
        echo "$secure_config" > "$ssh_config" || {
            error "Failed to write SSH configuration"
            exit 1
        }
        info "SSH configuration updated with secure settings"
    fi
    
    # Set proper permissions on SSH configuration
    if [[ "${DRY_RUN:-false}" != "true" ]]; then
        chmod 600 "$ssh_config" || {
            error "Failed to set SSH configuration permissions"
            exit 1
        }
        chown root:root "$ssh_config" || {
            error "Failed to set SSH configuration ownership"
            exit 1
        }
    fi
}

# Install SSH server on Windows systems
install_ssh_windows() {
    info "Installing SSH server on Windows system..."
    
    # Check if PowerShell is available
    if ! command -v powershell.exe >/dev/null 2>&1; then
        error "PowerShell is required for Windows SSH setup"
        exit 1
    fi
    
    # Create PowerShell script for Windows setup
    local powershell_script=$(cat << 'EOF'
# Windows SSH Server Setup PowerShell Script
Write-Host "Starting Windows SSH server setup..." -ForegroundColor Blue

# Check if running as Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "Error: This script requires Administrator privileges" -ForegroundColor Red
    Write-Host "Please run PowerShell as Administrator and try again" -ForegroundColor Yellow
    exit 1
}

# Check if OpenSSH is already installed
$sshService = Get-Service -Name sshd -ErrorAction SilentlyContinue
if ($sshService) {
    Write-Host "SSH service is already installed" -ForegroundColor Green
} else {
    Write-Host "Installing OpenSSH Server..." -ForegroundColor Blue
    
    # Install OpenSSH Server
    try {
        Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
        Write-Host "OpenSSH Server installed successfully" -ForegroundColor Green
    } catch {
        Write-Host "Failed to install OpenSSH Server: $_" -ForegroundColor Red
        exit 1
    }
}

# Start and enable SSH service
Write-Host "Starting and enabling SSH service..." -ForegroundColor Blue
try {
    Start-Service sshd
    Set-Service -Name sshd -StartupType 'Automatic'
    Write-Host "SSH service started and enabled" -ForegroundColor Green
} catch {
    Write-Host "Failed to start SSH service: $_" -ForegroundColor Red
    exit 1
}

# Configure Windows Firewall
if ($env:SKIP_FIREWALL -ne "true") {
    Write-Host "Configuring Windows Firewall..." -ForegroundColor Blue
    try {
        # Check if firewall rule already exists
        $firewallRule = Get-NetFirewallRule -DisplayName "SSH Server" -ErrorAction SilentlyContinue
        if (-not $firewallRule) {
            New-NetFirewallRule -DisplayName "SSH Server" -Direction Inbound -LocalPort 22 -Protocol TCP -Action Allow
            Write-Host "Windows Firewall rule created for SSH" -ForegroundColor Green
        } else {
            Write-Host "Windows Firewall rule already exists for SSH" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "Failed to configure Windows Firewall: $_" -ForegroundColor Red
        Write-Host "You may need to manually configure firewall rules" -ForegroundColor Yellow
    }
}

Write-Host "Windows SSH server setup completed successfully!" -ForegroundColor Green
Write-Host "SSH server is running on port 22" -ForegroundColor Blue
EOF
)
    
    # Write PowerShell script to temporary file
    local temp_script="/tmp/windows-ssh-setup.ps1"
    echo "$powershell_script" > "$temp_script"
    
    # Execute PowerShell script
    if [[ "${DRY_RUN:-false}" == "true" ]]; then
        info "[DRY RUN] Would execute PowerShell script for Windows SSH setup"
    else
        info "Executing Windows SSH setup via PowerShell..."
        powershell.exe -ExecutionPolicy Bypass -File "$temp_script" || {
            error "Failed to execute Windows SSH setup"
            rm -f "$temp_script"
            exit 1
        }
        rm -f "$temp_script"
    fi
    
    success "SSH server installation completed for Windows"
}

# Configure firewall on Ubuntu/Debian systems
configure_firewall_ubuntu_debian() {
    info "Configuring firewall on Ubuntu/Debian system..."
    
    # Check if UFW is available
    if command -v ufw >/dev/null 2>&1; then
        info "Using UFW (Uncomplicated Firewall)..."
        
        # Enable UFW if not already enabled
        if ! ufw status | grep -q "Status: active"; then
            info "Enabling UFW firewall..."
            if [[ "${DRY_RUN:-false}" == "true" ]]; then
                info "[DRY RUN] Would run: ufw --force enable"
            else
                ufw --force enable || {
                    error "Failed to enable UFW firewall"
                    exit 1
                }
            fi
        fi
        
        # Add SSH rule
        info "Adding SSH rule to UFW..."
        if [[ "${DRY_RUN:-false}" == "true" ]]; then
            info "[DRY RUN] Would run: ufw allow $SSH_PORT/tcp"
        else
            ufw allow "$SSH_PORT/tcp" || {
                error "Failed to add SSH rule to UFW"
                exit 1
            }
        fi
        
        success "UFW firewall configured for SSH on port $SSH_PORT"
        
    elif command -v iptables >/dev/null 2>&1; then
        info "Using iptables for firewall configuration..."
        
        # Add iptables rule for SSH
        if [[ "${DRY_RUN:-false}" == "true" ]]; then
            info "[DRY RUN] Would run: iptables -A INPUT -p tcp --dport $SSH_PORT -j ACCEPT"
            info "[DRY RUN] Would run: iptables-save > /etc/iptables/rules.v4"
        else
            iptables -A INPUT -p tcp --dport "$SSH_PORT" -j ACCEPT || {
                error "Failed to add SSH rule to iptables"
                exit 1
            }
            
            # Save iptables rules (if iptables-persistent is available)
            if command -v iptables-save >/dev/null 2>&1; then
                mkdir -p /etc/iptables
                iptables-save > /etc/iptables/rules.v4 || {
                    warning "Failed to save iptables rules"
                }
            fi
        fi
        
        success "iptables configured for SSH on port $SSH_PORT"
        
    else
        warning "No supported firewall found (UFW or iptables)"
        info "Please manually configure firewall to allow SSH on port $SSH_PORT"
    fi
}

# Configure firewall on CentOS/RHEL systems
configure_firewall_centos_rhel() {
    info "Configuring firewall on CentOS/RHEL system..."
    
    # Check if firewalld is available
    if command -v firewall-cmd >/dev/null 2>&1; then
        info "Using firewalld..."
        
        # Check if firewalld is running
        if ! systemctl is-active --quiet firewalld; then
            info "Starting firewalld service..."
            if [[ "${DRY_RUN:-false}" == "true" ]]; then
                info "[DRY RUN] Would run: systemctl start firewalld"
                info "[DRY RUN] Would run: systemctl enable firewalld"
            else
                systemctl start firewalld || {
                    error "Failed to start firewalld"
                    exit 1
                }
                systemctl enable firewalld || {
                    error "Failed to enable firewalld"
                    exit 1
                }
            fi
        fi
        
        # Add SSH service
        info "Adding SSH service to firewalld..."
        if [[ "${DRY_RUN:-false}" == "true" ]]; then
            info "[DRY RUN] Would run: firewall-cmd --permanent --add-service=ssh"
            info "[DRY RUN] Would run: firewall-cmd --reload"
        else
            firewall-cmd --permanent --add-service=ssh || {
                error "Failed to add SSH service to firewalld"
                exit 1
            }
            firewall-cmd --reload || {
                error "Failed to reload firewalld configuration"
                exit 1
            }
        fi
        
        success "firewalld configured for SSH"
        
    elif command -v iptables >/dev/null 2>&1; then
        info "Using iptables for firewall configuration..."
        
        # Add iptables rule for SSH
        if [[ "${DRY_RUN:-false}" == "true" ]]; then
            info "[DRY RUN] Would run: iptables -A INPUT -p tcp --dport $SSH_PORT -j ACCEPT"
            info "[DRY RUN] Would run: service iptables save"
        else
            iptables -A INPUT -p tcp --dport "$SSH_PORT" -j ACCEPT || {
                error "Failed to add SSH rule to iptables"
                exit 1
            }
            
            # Save iptables rules
            if command -v service >/dev/null 2>&1; then
                service iptables save || {
                    warning "Failed to save iptables rules"
                }
            fi
        fi
        
        success "iptables configured for SSH on port $SSH_PORT"
        
    else
        warning "No supported firewall found (firewalld or iptables)"
        info "Please manually configure firewall to allow SSH on port $SSH_PORT"
    fi
}

# Main installation function
install_ssh_server() {
    info "Starting SSH server installation..."
    
    case "$PLATFORM" in
        ubuntu-debian)
            install_ssh_ubuntu_debian
            ;;
        centos-rhel)
            install_ssh_centos_rhel
            ;;
        windows)
            install_ssh_windows
            ;;
        *)
            error "Unsupported platform: $PLATFORM"
            exit 1
            ;;
    esac
}

# Uninstall SSH server
uninstall_ssh_server() {
    info "Uninstalling SSH server..."
    
    case "$PLATFORM" in
        ubuntu-debian)
            uninstall_ssh_ubuntu_debian
            ;;
        centos-rhel)
            uninstall_ssh_centos_rhel
            ;;
        windows)
            uninstall_ssh_windows
            ;;
        *)
            error "Unsupported platform: $PLATFORM"
            exit 1
            ;;
    esac
    
    success "SSH server uninstalled successfully"
}

# Uninstall SSH server on Ubuntu/Debian
uninstall_ssh_ubuntu_debian() {
    info "Removing SSH server from Ubuntu/Debian system..."
    
    # Stop and disable SSH service
    if systemctl is-active --quiet sshd; then
        info "Stopping SSH service..."
        systemctl stop sshd || warning "Failed to stop SSH service"
    fi
    
    if systemctl is-enabled --quiet sshd; then
        info "Disabling SSH service..."
        systemctl disable sshd || warning "Failed to disable SSH service"
    fi
    
    # Remove SSH package
    info "Removing OpenSSH server package..."
    apt remove --purge -y openssh-server || {
        error "Failed to remove OpenSSH server"
        exit 1
    }
    
    # Remove firewall rules
    if command -v ufw >/dev/null 2>&1; then
        info "Removing SSH rule from UFW..."
        ufw delete allow "$SSH_PORT/tcp" || warning "Failed to remove UFW SSH rule"
    fi
    
    # Remove SSH configuration directory
    if [[ -d /etc/ssh ]]; then
        info "Removing SSH configuration directory..."
        rm -rf /etc/ssh || warning "Failed to remove SSH configuration directory"
    fi
}

# Uninstall SSH server on CentOS/RHEL
uninstall_ssh_centos_rhel() {
    info "Removing SSH server from CentOS/RHEL system..."
    
    # Stop and disable SSH service
    if systemctl is-active --quiet sshd; then
        info "Stopping SSH service..."
        systemctl stop sshd || warning "Failed to stop SSH service"
    fi
    
    if systemctl is-enabled --quiet sshd; then
        info "Disabling SSH service..."
        systemctl disable sshd || warning "Failed to disable SSH service"
    fi
    
    # Remove SSH package
    info "Removing OpenSSH server package..."
    yum remove -y openssh-server || {
        error "Failed to remove OpenSSH server"
        exit 1
    }
    
    # Remove firewall rules
    if command -v firewall-cmd >/dev/null 2>&1; then
        info "Removing SSH service from firewalld..."
        firewall-cmd --permanent --remove-service=ssh || warning "Failed to remove firewalld SSH service"
        firewall-cmd --reload || warning "Failed to reload firewalld"
    fi
    
    # Remove SSH configuration directory
    if [[ -d /etc/ssh ]]; then
        info "Removing SSH configuration directory..."
        rm -rf /etc/ssh || warning "Failed to remove SSH configuration directory"
    fi
}

# Uninstall SSH server on Windows
uninstall_ssh_windows() {
    info "Removing SSH server from Windows system..."
    
    # Create PowerShell script for Windows uninstall
    local powershell_script=$(cat << 'EOF'
# Windows SSH Server Uninstall PowerShell Script
Write-Host "Removing SSH server from Windows..." -ForegroundColor Blue

# Check if running as Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "Error: This script requires Administrator privileges" -ForegroundColor Red
    exit 1
}

# Stop and disable SSH service
$sshService = Get-Service -Name sshd -ErrorAction SilentlyContinue
if ($sshService) {
    Write-Host "Stopping SSH service..." -ForegroundColor Blue
    Stop-Service sshd -ErrorAction SilentlyContinue
    Set-Service -Name sshd -StartupType 'Disabled'
    Write-Host "SSH service stopped and disabled" -ForegroundColor Green
}

# Remove Windows Firewall rule
$firewallRule = Get-NetFirewallRule -DisplayName "SSH Server" -ErrorAction SilentlyContinue
if ($firewallRule) {
    Write-Host "Removing Windows Firewall rule..." -ForegroundColor Blue
    Remove-NetFirewallRule -DisplayName "SSH Server"
    Write-Host "Windows Firewall rule removed" -ForegroundColor Green
}

# Remove OpenSSH Server capability
Write-Host "Removing OpenSSH Server capability..." -ForegroundColor Blue
try {
    Remove-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
    Write-Host "OpenSSH Server removed successfully" -ForegroundColor Green
} catch {
    Write-Host "Failed to remove OpenSSH Server: $_" -ForegroundColor Red
}

Write-Host "Windows SSH server uninstall completed!" -ForegroundColor Green
EOF
)
    
    # Write PowerShell script to temporary file
    local temp_script="/tmp/windows-ssh-uninstall.ps1"
    echo "$powershell_script" > "$temp_script"
    
    # Execute PowerShell script
    info "Executing Windows SSH uninstall via PowerShell..."
    powershell.exe -ExecutionPolicy Bypass -File "$temp_script" || {
        error "Failed to execute Windows SSH uninstall"
        rm -f "$temp_script"
        exit 1
    }
    rm -f "$temp_script"
}

# Main function
main() {
    info "Starting $SCRIPT_NAME v$SCRIPT_VERSION"
    
    # Parse command line arguments
    parse_arguments "$@"
    
    # Check privileges
    check_privileges
    
    # Handle uninstall mode
    if [[ "${UNINSTALL:-false}" == "true" ]]; then
        detect_platform
        uninstall_ssh_server
        exit 0
    fi
    
    # Detect platform
    detect_platform
    
    # Check current SSH status
    check_ssh_status || true
    
    # Install SSH server
    install_ssh_server
    
    success "SSH server setup completed successfully!"
    info "SSH server is running on port $SSH_PORT"
    info "Log file available at: $LOG_FILE"
}

# Run main function with all arguments
main "$@"