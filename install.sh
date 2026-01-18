#!/bin/bash
#
# claude-sudo installer
#
# Usage: curl -sSL https://raw.githubusercontent.com/USER/claude-sudo/main/install.sh | bash

set -e

# Configuration
INSTALL_DIR="${HOME}/.local/bin"
CONFIG_DIR="${HOME}/.claude-sudo"
REPO_URL="https://raw.githubusercontent.com/jordanburke/claude-sudo/main"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_info() {
    echo -e "${GREEN}[installer]${NC} $1"
}

print_warn() {
    echo -e "${YELLOW}[installer]${NC} $1"
}

print_error() {
    echo -e "${RED}[installer]${NC} $1"
}

# Check for required tools
check_requirements() {
    print_info "Checking requirements..."

    # Check for sudo
    if ! command -v sudo &> /dev/null; then
        print_error "sudo is required but not installed"
        exit 1
    fi

    # Check for claude
    if ! command -v claude &> /dev/null; then
        print_warn "Claude Code is not installed"
        print_warn "Install it from: https://docs.anthropic.com/en/docs/claude-code"
        print_warn "Proceeding with installation anyway..."
    fi

    print_info "Requirements check passed"
}

# Create directories
create_directories() {
    print_info "Creating directories..."

    mkdir -p "$INSTALL_DIR"
    mkdir -p "$CONFIG_DIR"
    mkdir -p "${CONFIG_DIR}/bin"

    print_info "Directories created"
}

# Install scripts
install_scripts() {
    print_info "Installing scripts..."

    # Determine source - either local (for development) or remote (for curl install)
    local script_dir
    script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

    if [[ -f "${script_dir}/bin/claude-sudo" ]]; then
        # Local installation (from cloned repo)
        print_info "Installing from local source..."
        cp "${script_dir}/bin/claude-sudo" "${INSTALL_DIR}/claude-sudo"
        cp "${script_dir}/bin/sudo-logger" "${INSTALL_DIR}/sudo-logger"
    else
        # Remote installation (from curl)
        print_info "Downloading from remote..."

        if command -v curl &> /dev/null; then
            curl -sSL "${REPO_URL}/bin/claude-sudo" -o "${INSTALL_DIR}/claude-sudo"
            curl -sSL "${REPO_URL}/bin/sudo-logger" -o "${INSTALL_DIR}/sudo-logger"
        elif command -v wget &> /dev/null; then
            wget -q "${REPO_URL}/bin/claude-sudo" -O "${INSTALL_DIR}/claude-sudo"
            wget -q "${REPO_URL}/bin/sudo-logger" -O "${INSTALL_DIR}/sudo-logger"
        else
            print_error "Neither curl nor wget found. Cannot download scripts."
            exit 1
        fi
    fi

    # Make executable
    chmod +x "${INSTALL_DIR}/claude-sudo"
    chmod +x "${INSTALL_DIR}/sudo-logger"

    print_info "Scripts installed"
}

# Update PATH if needed
update_path() {
    if [[ ":$PATH:" != *":${INSTALL_DIR}:"* ]]; then
        print_warn "${INSTALL_DIR} is not in your PATH"

        # Detect shell and config file
        local shell_config=""
        case "$SHELL" in
            */bash)
                if [[ -f "${HOME}/.bashrc" ]]; then
                    shell_config="${HOME}/.bashrc"
                elif [[ -f "${HOME}/.bash_profile" ]]; then
                    shell_config="${HOME}/.bash_profile"
                fi
                ;;
            */zsh)
                shell_config="${HOME}/.zshrc"
                ;;
            */fish)
                shell_config="${HOME}/.config/fish/config.fish"
                ;;
        esac

        if [[ -n "$shell_config" ]]; then
            echo "" >> "$shell_config"
            echo "# Added by claude-sudo installer" >> "$shell_config"
            echo "export PATH=\"\${HOME}/.local/bin:\${PATH}\"" >> "$shell_config"
            print_info "Added ${INSTALL_DIR} to PATH in ${shell_config}"
            print_warn "Restart your shell or run: source ${shell_config}"
        else
            print_warn "Add the following to your shell config:"
            echo "    export PATH=\"\${HOME}/.local/bin:\${PATH}\""
        fi
    fi
}

# Print success message
print_success() {
    echo ""
    print_info "==================================="
    print_info "claude-sudo installed successfully!"
    print_info "==================================="
    echo ""
    echo "Usage:"
    echo "    claude-sudo                     # Start interactive session"
    echo "    claude-sudo -p \"your prompt\"    # Run with prompt"
    echo "    claude-sudo --help              # Show help"
    echo ""
    echo "Audit logs: ${CONFIG_DIR}/audit.log"
    echo ""
    echo "To uninstall: ~/.local/bin/claude-sudo --help (see uninstall instructions)"
    echo "Or download and run uninstall.sh from the repository"
    echo ""
}

# Main installation
main() {
    echo ""
    print_info "Installing claude-sudo..."
    echo ""

    check_requirements
    create_directories
    install_scripts
    update_path
    print_success
}

main "$@"
