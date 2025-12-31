# Cross-Platform SSH Server Setup Script

Automated SSH server installation and configuration script that supports Linux (Ubuntu/Debian/CentOS/RHEL) and Windows platforms.

## Features

- **Cross-Platform Support**: Linux (Ubuntu, Debian, CentOS, RHEL, Rocky, AlmaLinux, Fedora) and Windows
- **Automatic Platform Detection**: Detects OS and distribution automatically
- **Secure Configuration**: Applies security best practices for SSH
- **Firewall Configuration**: Automatically configures firewall rules
- **Comprehensive Logging**: Detailed logging for troubleshooting
- **Dry Run Mode**: Preview changes without making them
- **Uninstall Support**: Clean removal of SSH server

## Quick Start

### Linux

```bash
# Download and run the script
curl -fsSL https://raw.githubusercontent.com/your-org/ssh-server-setup/main/setup-ssh-server.sh -o setup-ssh-server.sh
sudo chmod +x setup-ssh-server.sh
sudo ./setup-ssh-server.sh
```

### Windows

```powershell
# Run PowerShell as Administrator
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/your-org/ssh-server-setup/main/setup-ssh-server.sh" -OutFile "setup-ssh-server.sh"
# Use Git Bash or WSL to run the script
bash setup-ssh-server.sh
```

## Usage

### Basic Installation

```bash
sudo ./setup-ssh-server.sh
```

### Custom Port

```bash
sudo ./setup-ssh-server.sh -p 2222
```

### Skip Firewall Configuration

```bash
sudo ./setup-ssh-server.sh --no-firewall
```

### Dry Run (Preview Changes)

```bash
sudo ./setup-ssh-server.sh --dry-run
```

### Uninstall SSH Server

```bash
sudo ./setup-ssh-server.sh --uninstall
```

## Command Line Options

| Option | Description |
|--------|-------------|
| `-h, --help` | Show help message |
| `-v, --version` | Show version information |
| `-p, --port PORT` | Specify SSH port (default: 22) |
| `--no-firewall` | Skip firewall configuration |
| `--dry-run` | Show what would be done without making changes |
| `--uninstall` | Remove SSH server and configuration |

## Supported Platforms

### Linux
- **Ubuntu**: 18.04, 20.04, 22.04, 24.04
- **Debian**: 10, 11, 12
- **CentOS**: 7, 8, 9
- **RHEL**: 7, 8, 9
- **Rocky Linux**: 8, 9
- **AlmaLinux**: 8, 9
- **Fedora**: 38, 39, 40

### Windows
- **Windows 10**: Version 1809 and later
- **Windows 11**: All versions
- **Windows Server**: 2019, 2022

## Requirements

### System Requirements
- **Root/Administrator Privileges**: Required for installation and configuration
- **Internet Connection**: For package installation
- **Disk Space**: ~50MB for SSH server packages

### Linux Requirements
- `apt` or `yum` package manager
- `systemd` init system
- Supported firewall (UFW, firewalld, or iptables)

### Windows Requirements
- PowerShell 5.1 or later
- Administrator privileges
- Windows Firewall access

## Security Configuration

The script applies the following security settings:

### SSH Configuration
- **Protocol**: SSH-2 only
- **Root Login**: Disabled
- **Password Authentication**: Enabled (can be disabled manually)
- **Public Key Authentication**: Enabled
- **Empty Passwords**: Disabled
- **Max Authentication Attempts**: 3
- **Client Alive Interval**: 300 seconds

### Firewall Rules
- **Port**: 22 (or custom port specified)
- **Protocol**: TCP
- **Action**: Allow

## Installation Process

### Linux (Ubuntu/Debian)
1. Update package index (`apt update`)
2. Install OpenSSH server (`apt install openssh-server`)
3. Generate SSH host keys (`ssh-keygen -A`)
4. Apply secure configuration
5. Start and enable SSH service
6. Configure firewall (UFW or iptables)

### Linux (CentOS/RHEL)
1. Update packages (`yum update`)
2. Install OpenSSH server (`yum install openssh-server`)
3. Generate SSH host keys (`ssh-keygen -A`)
4. Apply secure configuration
5. Start and enable SSH service
6. Configure firewall (firewalld or iptables)

### Windows
1. Install OpenSSH Server capability
2. Start and enable SSH service
3. Configure Windows Firewall rule
4. Apply secure configuration

## Troubleshooting

### Common Issues

#### Permission Denied
```bash
# Error: This script requires root privileges
sudo ./setup-ssh-server.sh
```

#### Package Installation Failed
```bash
# Check internet connection
ping google.com

# Update package index
sudo apt update  # Ubuntu/Debian
sudo yum update  # CentOS/RHEL
```

#### Firewall Configuration Failed
```bash
# Check firewall status
sudo ufw status        # Ubuntu/Debian
sudo firewall-cmd --state  # CentOS/RHEL

# Manually configure if needed
sudo ufw allow 22/tcp
sudo firewall-cmd --add-service=ssh --permanent
```

#### SSH Service Not Starting
```bash
# Check service status
sudo systemctl status sshd

# View logs
sudo journalctl -u sshd

# Restart service
sudo systemctl restart sshd
```

### Log Files

- **Script Log**: `/tmp/ssh-server-setup.log`
- **SSH Service Log**: 
  - Linux: `/var/log/auth.log` or `journalctl -u sshd`
  - Windows: Windows Event Viewer

## Manual Configuration

After installation, you can manually customize SSH settings:

### Edit SSH Configuration
```bash
sudo nano /etc/ssh/sshd_config
```

### Restart SSH Service
```bash
sudo systemctl restart sshd
```

### Common Customizations
```bash
# Disable password authentication (key-only access)
PasswordAuthentication no

# Allow specific users
AllowUsers username1 username2

# Change default port
Port 2222

# Set custom banner
Banner /etc/ssh/banner
```

## Security Considerations

### Recommendations
1. **Use Key-Based Authentication**: Disable password authentication for enhanced security
2. **Regular Updates**: Keep SSH server and system packages updated
3. **Monitor Logs**: Regularly check SSH access logs
4. **Fail2Ban**: Consider installing fail2ban for brute force protection
5. **Network Security**: Use VPN or firewall rules to restrict access

### Security Best Practices
- Change default SSH port
- Disable root login
- Use strong passwords or key-based authentication
- Implement intrusion detection
- Regular security audits

## Uninstallation

To completely remove the SSH server:

```bash
sudo ./setup-ssh-server.sh --uninstall
```

This will:
- Stop and disable SSH service
- Remove SSH packages
- Remove firewall rules
- Delete configuration files

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test on multiple platforms
5. Submit a pull request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

- **Issues**: [GitHub Issues](https://github.com/your-org/ssh-server-setup/issues)
- **Documentation**: [Wiki](https://github.com/your-org/ssh-server-setup/wiki)
- **Discussions**: [GitHub Discussions](https://github.com/your-org/ssh-server-setup/discussions)

## Changelog

### v1.0.0
- Initial release
- Cross-platform support (Linux and Windows)
- Automatic platform detection
- Secure SSH configuration
- Firewall configuration
- Comprehensive logging
- Uninstall support