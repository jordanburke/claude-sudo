#!/bin/bash
#
# claude-sudo uninstaller
#
# Usage: curl -sSL https://raw.githubusercontent.com/USER/claude-sudo/main/uninstall.sh | bash

set -e

# Configuration
INSTALL_DIR="${HOME}/.local/bin"
CONFIG_DIR="${HOME}/.claude-sudo"
SUDOERS_FILE="/etc/sudoers.d/${USER}-claude-sudo"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_info() {
    echo -e "${GREEN}[uninstaller]${NC} $1"
}

print_warn() {
    echo -e "${YELLOW}[uninstaller]${NC} $1"
}

print_error() {
    echo -e "${RED}[uninstaller]${NC} $1"
}

# Check for active sessions
check_active_sessions() {
    local lock_file="${CONFIG_DIR}/session.lock"

    if [[ -f "$lock_file" ]]; then
        local pid
        pid=$(cat "$lock_file" 2>/dev/null || echo "")
        if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then
            print_error "A claude-sudo session is currently running (PID: $pid)"
            print_error "Please exit the session before uninstalling"
            exit 1
        fi
    fi
}

# Remove scripts
remove_scripts() {
    print_info "Removing scripts..."

    if [[ -f "${INSTALL_DIR}/claude-sudo" ]]; then
        rm -f "${INSTALL_DIR}/claude-sudo"
        print_info "Removed ${INSTALL_DIR}/claude-sudo"
    fi

    if [[ -f "${INSTALL_DIR}/sudo-logger" ]]; then
        rm -f "${INSTALL_DIR}/sudo-logger"
        print_info "Removed ${INSTALL_DIR}/sudo-logger"
    fi
}

# Remove any leftover sudoers rules
remove_sudoers() {
    if [[ -f "$SUDOERS_FILE" ]]; then
        print_warn "Found leftover sudoers rule: $SUDOERS_FILE"
        print_info "Removing sudoers rule (requires sudo)..."
        sudo rm -f "$SUDOERS_FILE"
        print_info "Sudoers rule removed"
    fi
}

# Handle config directory
handle_config_dir() {
    if [[ -d "$CONFIG_DIR" ]]; then
        # Check if audit log exists and has content
        if [[ -f "${CONFIG_DIR}/audit.log" ]] && [[ -s "${CONFIG_DIR}/audit.log" ]]; then
            echo ""
            print_warn "Audit logs found at: ${CONFIG_DIR}/audit.log"
            read -p "Do you want to remove the config directory and logs? [y/N] " -n 1 -r
            echo ""

            if [[ $REPLY =~ ^[Yy]$ ]]; then
                rm -rf "$CONFIG_DIR"
                print_info "Config directory removed"
            else
                print_info "Config directory preserved at: $CONFIG_DIR"
            fi
        else
            # No important data, just remove it
            rm -rf "$CONFIG_DIR"
            print_info "Config directory removed"
        fi
    fi
}

# Print success message
print_success() {
    echo ""
    print_info "======================================="
    print_info "claude-sudo uninstalled successfully!"
    print_info "======================================="
    echo ""
    echo "Note: The PATH modification in your shell config was not removed."
    echo "You may want to manually remove the following line from your shell config:"
    echo "    export PATH=\"\${HOME}/.local/bin:\${PATH}\""
    echo ""
}

# Main uninstallation
main() {
    echo ""
    print_info "Uninstalling claude-sudo..."
    echo ""

    check_active_sessions
    remove_scripts
    remove_sudoers
    handle_config_dir
    print_success
}

main "$@"
