# claude-sudo

Run [Claude Code](https://docs.anthropic.com/en/docs/claude-code) with temporary sudo privileges while logging all sudo commands for audit purposes.

---

## :warning: Security Warning

**This tool grants FULL ROOT ACCESS to Claude Code for the duration of your session.**

This means Claude can execute ANY command as root without prompting you for a password. While all commands are logged for transparency, Claude will have unrestricted access to:

- Install, modify, or delete any software
- Read, write, or delete any file on the system
- Modify system configurations
- Access all user data
- Change network settings
- Manage services and processes

**Only use this tool on machines where you accept these risks.**

---

## Appropriate Use Cases

This tool is designed for:

| Environment | Why It's Appropriate |
|-------------|---------------------|
| **Disposable VMs/containers** | Can be destroyed and recreated; no persistent risk |
| **Fresh development machines** | No sensitive data; easy to reinstall if needed |
| **CI/CD pipelines** | Ephemeral environments that are torn down after use |
| **Dedicated test systems** | Isolated from production and personal data |
| **Local dev with backups** | You have recent backups and accept the risk |

## Do NOT Use On

| Environment | Why It's Risky |
|-------------|----------------|
| **Production servers** | Could affect live users and services |
| **Machines with sensitive data** | Personal files, credentials, financial data at risk |
| **Shared/multi-user systems** | Could affect other users |
| **Your only computer** | No fallback if something goes wrong |
| **Corporate machines** | May violate security policies |

---

## What This Tool Does (Transparency)

Here's exactly what happens when you run `claude-sudo`:

### On Startup

1. **Verifies prerequisites** - Checks that `claude` and `sudo` are available
2. **Checks for existing sessions** - Prevents nested sessions via lock file
3. **Prompts for confirmation** - First run requires you to acknowledge the risks
4. **Creates sudoers rule** - Adds `$USER ALL=(ALL) NOPASSWD: ALL` to `/etc/sudoers.d/$USER-claude-sudo`
5. **Sets up command logging** - Places a `sudo` wrapper in PATH that logs before executing
6. **Launches Claude Code** - Starts Claude with your arguments

### During Session

- Every `sudo` command is intercepted by the logging wrapper
- Commands are logged to `~/.claude-sudo/audit.log` with timestamp, working directory, and full command
- The real `sudo` is then executed without password prompt

### On Exit (normal, Ctrl+C, or crash)

1. **Removes sudoers rule** - Deletes `/etc/sudoers.d/$USER-claude-sudo`
2. **Removes lock file** - Cleans up `~/.claude-sudo/session.lock`
3. **Preserves audit log** - `~/.claude-sudo/audit.log` is kept for your review

---

## Installation

### Quick Install

```bash
curl -sSL https://raw.githubusercontent.com/jordanburke/claude-sudo/main/install.sh | bash
```

### Manual Install

```bash
git clone https://github.com/jordanburke/claude-sudo.git
cd claude-sudo
./install.sh
```

## Usage

```bash
claude-sudo                          # Start interactive session
claude-sudo -p "install nginx"       # Run with a prompt
claude-sudo --continue               # Continue previous session
claude-sudo --help                   # Show help
```

All standard Claude Code arguments are passed through.

## Reviewing the Audit Log

After each session, review what commands were executed:

```bash
cat ~/.claude-sudo/audit.log
```

Example output:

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

## Safety Mechanisms

| Mechanism | Purpose |
|-----------|---------|
| **First-run confirmation** | Forces acknowledgment before first use |
| **Session locking** | Prevents nested sessions that could complicate cleanup |
| **Sudoers validation** | Rules are validated with `visudo -c` before applying |
| **Signal trapping** | Cleanup runs on EXIT, SIGINT (Ctrl+C), and SIGTERM |
| **Command logging** | Every sudo command is logged for audit |
| **Automatic revocation** | Sudo access is removed when session ends |

## File Locations

| File | Purpose |
|------|---------|
| `~/.local/bin/claude-sudo` | Main wrapper script |
| `~/.local/bin/sudo-logger` | Sudo logging wrapper |
| `~/.claude-sudo/audit.log` | Command audit log (preserved) |
| `~/.claude-sudo/session.lock` | Prevents nested sessions (temporary) |
| `/etc/sudoers.d/$USER-claude-sudo` | Sudoers rule (temporary, removed on exit) |

## Uninstall

```bash
curl -sSL https://raw.githubusercontent.com/jordanburke/claude-sudo/main/uninstall.sh | bash
```

Or manually:

```bash
rm ~/.local/bin/claude-sudo
rm ~/.local/bin/sudo-logger
rm -rf ~/.claude-sudo  # Optional: removes audit logs
sudo rm -f /etc/sudoers.d/$USER-claude-sudo  # If leftover from crash
```

## Requirements

- Linux (tested on Ubuntu, Debian, Fedora, Linux Mint)
- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed
- `sudo` with existing access (for initial setup)
- `bash` 4.0+

## License

MIT License - see [LICENSE](LICENSE)

## Contributing

Issues and pull requests welcome at https://github.com/jordanburke/claude-sudo
