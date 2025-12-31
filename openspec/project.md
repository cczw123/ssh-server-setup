# Project Context

## Purpose
Cross-platform SSH server setup automation that detects the operating system and configures SSH services with appropriate firewall rules for both Linux and Windows environments.

## Tech Stack
- **Shell Scripting**: Bash (Linux), PowerShell/Batch (Windows)
- **SSH Software**: OpenSSH (Linux), OpenSSH for Windows (Windows)
- **Firewall Management**: UFW/iptables (Linux), Windows Firewall (Windows)
- **Platform Detection**: OS-specific commands and environment variables

## Project Conventions

### Code Style
- Use clear, descriptive function names with snake_case
- Add comprehensive comments for all platform-specific operations
- Use consistent indentation (4 spaces)
- Include error handling and logging for all critical operations
- Follow shell script best practices (set -euo pipefail for bash)

### Architecture Patterns
- **Modular Design**: Separate functions for platform detection, SSH setup, and firewall configuration
- **Idempotent Operations**: Scripts should be safe to run multiple times
- **Graceful Degradation**: Provide helpful error messages when operations fail
- **Cross-Platform Compatibility**: Single entry point with platform-specific branches

### Testing Strategy
- Manual testing on target platforms (Ubuntu/Debian, CentOS/RHEL, Windows 10/11, Windows Server)
- Verification of SSH service status and connectivity
- Firewall rule validation
- User permission and access testing

### Git Workflow
- Feature branches for new platform support
- Clear commit messages describing platform and functionality changes
- Tag releases for stable versions

## Domain Context
This project automates SSH server setup for system administrators and developers who need to quickly configure remote access. The script handles platform differences, service installation, key generation, and firewall configuration in a single execution.

## Important Constraints
- **Root/Administrator Privileges**: Required for service installation and firewall configuration
- **Network Access**: Internet connection needed for package installation
- **Security**: Must generate secure SSH keys and configure appropriate access controls
- **Compatibility**: Support for major Linux distributions and Windows versions

## External Dependencies
- **Linux**: apt/yum package managers, systemd/init systems
- **Windows**: OpenSSH installer, Windows Firewall administration tools
- **Common**: Standard system utilities (ps, grep, netstat, etc.)
