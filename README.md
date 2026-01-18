# claude-sudo

Run [Claude Code](https://docs.anthropic.com/en/docs/claude-code) with temporary sudo privileges while logging all sudo commands for audit purposes.

## What It Does

`claude-sudo` is a wrapper that:

1. Grants temporary passwordless sudo access to Claude Code
2. Logs every sudo command to `~/.claude-sudo/audit.log`
3. Automatically revokes sudo access when the session ends
4. Handles cleanup on normal exit, Ctrl+C, and other termination signals

## Installation

### Quick Install

```bash
curl -sSL https://raw.githubusercontent.com/USER/claude-sudo/main/install.sh | bash
```

### Manual Install

```bash
git clone https://github.com/jordanburke/claude-sudo.git
cd claude-sudo
./install.sh
```

## Usage

```bash
# Start an interactive Claude session with sudo
claude-sudo

# Run with a prompt
claude-sudo -p "install nginx and configure it for my website"

# Continue a previous session
claude-sudo --continue

# Show help
claude-sudo --help
```

All standard Claude Code arguments are passed through.

## How It Works

### Flow

1. User runs `claude-sudo [args]`
2. Script creates a temporary sudoers rule: `$USER ALL=(ALL) NOPASSWD: ALL`
3. Script sets up a sudo logging wrapper in PATH
4. Launches `claude [args]`
5. On exit: removes sudoers rule, preserves audit logs

### Logging

All sudo commands are logged to `~/.claude-sudo/audit.log` with:

- Timestamp (ISO 8601 format)
- Username
- Working directory
- Full command

Example log output:

```
=== SESSION START ===
timestamp: 2024-01-15T10:30:00-05:00
user: jordan
claude_args: -p install nginx

---
timestamp: 2024-01-15T10:30:15-05:00
user: jordan
workdir: /home/jordan/project
command: sudo apt update

---
timestamp: 2024-01-15T10:30:45-05:00
user: jordan
workdir: /home/jordan/project
command: sudo apt install -y nginx

=== SESSION END ===
timestamp: 2024-01-15T10:31:00-05:00
exit_code: 0
```

### Safety Features

- **Signal handling**: Cleanup runs on EXIT, SIGINT (Ctrl+C), and SIGTERM
- **Sudoers validation**: Rules are validated with `visudo -c` before applying
- **Session locking**: Prevents nested claude-sudo sessions
- **First-run confirmation**: Requires explicit acknowledgment on first use

## Uninstall

```bash
curl -sSL https://raw.githubusercontent.com/USER/claude-sudo/main/uninstall.sh | bash
```

Or manually:

```bash
rm ~/.local/bin/claude-sudo
rm ~/.local/bin/sudo-logger
rm -rf ~/.claude-sudo  # Optional: removes audit logs
sudo rm -f /etc/sudoers.d/$USER-claude-sudo  # If exists
```

## File Locations

| File | Purpose |
|------|---------|
| `~/.local/bin/claude-sudo` | Main wrapper script |
| `~/.local/bin/sudo-logger` | Sudo logging wrapper |
| `~/.claude-sudo/audit.log` | Command audit log |
| `~/.claude-sudo/session.lock` | Prevents nested sessions |
| `/etc/sudoers.d/$USER-claude-sudo` | Temporary sudoers rule (removed on exit) |

## Security Considerations

**This tool grants full root access to Claude Code.** Use only in appropriate environments.

### Recommended Use Cases

- Development and testing environments
- Disposable VMs or containers
- Tasks requiring frequent privileged operations
- Environments where you trust Claude's judgment

### Not Recommended For

- Production servers
- Systems with sensitive data
- Multi-user environments
- Long-running unattended sessions

### Mitigations

- All sudo commands are logged for audit
- Sudo access is automatically revoked on exit
- Session locking prevents privilege escalation through nested sessions
- First-run warning requires explicit acknowledgment

## Requirements

- Linux (tested on Ubuntu, Debian, Fedora)
- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed
- `sudo` with existing access (for initial setup)
- `bash` 4.0+

## License

MIT License - see [LICENSE](LICENSE)

## Contributing

Issues and pull requests welcome at https://github.com/jordanburke/claude-sudo
