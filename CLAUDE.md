# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

claude-sudo is a bash wrapper that runs Claude Code with temporary passwordless sudo privileges while logging all sudo commands for audit purposes.

## Architecture

Two bash scripts work together:

- **bin/claude-sudo**: Main wrapper that manages the sudo session lifecycle
  - Creates temporary sudoers rule in `/etc/sudoers.d/$USER-claude-sudo`
  - Places `sudo-logger` in PATH as `sudo` to intercept sudo calls
  - Handles cleanup via EXIT/SIGINT/SIGTERM traps
  - Uses lock file (`~/.claude-sudo/session.lock`) to prevent nested sessions

- **bin/sudo-logger**: PATH-intercepting wrapper that logs sudo commands
  - Logs timestamp, user, workdir, and command to `~/.claude-sudo/audit.log`
  - Passes through to real `/usr/bin/sudo`

## Development Commands

```bash
# Validate bash syntax
bash -n bin/claude-sudo
bash -n bin/sudo-logger

# Test locally without installing
./bin/claude-sudo --help

# Install locally from source
./install.sh

# Test installed version
claude-sudo --help
```

## Key Files

| Path | Purpose |
|------|---------|
| `~/.claude-sudo/audit.log` | Runtime audit log |
| `~/.claude-sudo/session.lock` | PID lock file |
| `~/.claude-sudo/.first-run-complete` | First-run confirmation marker |
| `/etc/sudoers.d/$USER-claude-sudo` | Temporary sudoers rule (removed on exit) |
