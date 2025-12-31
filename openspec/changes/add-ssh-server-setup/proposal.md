# Change: Add Cross-Platform SSH Server Setup Script

## Why
Automate SSH server configuration across Linux and Windows platforms to eliminate manual setup errors and ensure consistent, secure remote access configuration.

## What Changes
- Add cross-platform SSH server setup script with platform detection
- Implement automatic firewall configuration for SSH port 22
- Include SSH service installation and configuration
- Add secure key generation and user access setup
- Provide comprehensive error handling and logging
- **BREAKING**: None - this is a new capability

## Impact
- Affected specs: platform-automation (new capability)
- Affected code: New setup script and supporting documentation
- Dependencies: Requires root/administrator privileges for installation