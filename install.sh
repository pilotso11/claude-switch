#!/usr/bin/env bash

set -euo pipefail

# Configuration
REPO="pilotso11/claude-switch"
INSTALL_DIR="$HOME/.local/bin"
VERSION="${1:-latest}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}claude-switch Installer${NC}"
echo "=============================="
echo

# Detect OS and architecture
OS="$(uname -s)"
ARCH="$(uname -m)"

case "$OS" in
    Linux*)     OS_TYPE="linux";;
    Darwin*)    OS_TYPE="macos";;
    *)          echo -e "${RED}Unsupported OS: $OS${NC}" && exit 1;;
esac

# Create install directory if it doesn't exist
if [ ! -d "$INSTALL_DIR" ]; then
    echo -e "${YELLOW}Creating installation directory: $INSTALL_DIR${NC}"
    mkdir -p "$INSTALL_DIR"
fi

# Determine download URL
if [ "$VERSION" = "latest" ]; then
    DOWNLOAD_URL="https://raw.githubusercontent.com/$REPO/main/claude-switch"
    echo "Downloading latest version..."
else
    # Support both '1.0.0' and 'v1.0.0' format
    VERSION_TAG="${VERSION#v}"
    DOWNLOAD_URL="https://raw.githubusercontent.com/$REPO/v$VERSION_TAG/claude-switch"
    echo "Downloading version $VERSION_TAG..."
fi

# Download the script
if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$DOWNLOAD_URL" -o "$INSTALL_DIR/claude-switch" || {
        echo -e "${RED}Failed to download claude-switch${NC}"
        echo "URL: $DOWNLOAD_URL"
        exit 1
    }
elif command -v wget >/dev/null 2>&1; then
    wget -q "$DOWNLOAD_URL" -O "$INSTALL_DIR/claude-switch" || {
        echo -e "${RED}Failed to download claude-switch${NC}"
        echo "URL: $DOWNLOAD_URL"
        exit 1
    }
else
    echo -e "${RED}Error: Neither curl nor wget is installed${NC}"
    exit 1
fi

# Make executable
chmod +x "$INSTALL_DIR/claude-switch"
echo -e "${GREEN}✓ Installed to: $INSTALL_DIR/claude-switch${NC}"

# Detect shell and config file
SHELL_CONFIG=""
if [ -n "${ZSH_VERSION:-}" ] || [ -n "${BASH_VERSION:-}" ]; then
    # Check for existing config files
    if [ -f "$HOME/.zshrc" ]; then
        SHELL_CONFIG="$HOME/.zshrc"
    elif [ -f "$HOME/.bashrc" ]; then
        SHELL_CONFIG="$HOME/.bashrc"
    elif [ -f "$HOME/.profile" ]; then
        SHELL_CONFIG="$HOME/.profile"
    elif [ -f "$HOME/.cshrc" ]; then
        SHELL_CONFIG="$HOME/.cshrc"
    fi
fi

# Check for Z_API_TOKEN and prompt if not set
if [ -z "${Z_API_TOKEN:-}" ]; then
    echo
    echo -e "${YELLOW}Z_API_TOKEN environment variable is not set.${NC}"
    echo "This is required for claude-switch to work with z.ai."
    echo
    read -p "Enter your z.ai API token (or press Enter to skip): " -r USER_TOKEN

    if [ -n "$USER_TOKEN" ]; then
        if [ -n "$SHELL_CONFIG" ]; then
            # Check if Z_API_TOKEN is already in config
            if ! grep -q "Z_API_TOKEN" "$SHELL_CONFIG" 2>/dev/null; then
                echo "" >> "$SHELL_CONFIG"
                echo "# Added by claude-switch installer - z.ai API token" >> "$SHELL_CONFIG"

                case "$SHELL_CONFIG" in
                    *.cshrc)
                        echo "setenv Z_API_TOKEN '$USER_TOKEN'" >> "$SHELL_CONFIG"
                        ;;
                    *)
                        echo "export Z_API_TOKEN='$USER_TOKEN'" >> "$SHELL_CONFIG"
                        ;;
                esac

                echo -e "${GREEN}✓ Z_API_TOKEN added to $SHELL_CONFIG${NC}"
                echo
                echo -e "${YELLOW}Please run the following command or restart your shell:${NC}"
                echo "  source $SHELL_CONFIG"
            else
                echo -e "${YELLOW}  Z_API_TOKEN already present in $SHELL_CONFIG${NC}"
            fi
        else
            echo
            echo -e "${YELLOW}No shell config file found. Please add the following to your shell profile:${NC}"
            echo "  export Z_API_TOKEN='$USER_TOKEN'"
        fi
    else
        echo
        echo -e "${YELLOW}Skipped. You can set Z_API_TOKEN later by adding to your shell profile:${NC}"
        echo "  export Z_API_TOKEN='your_token_here'"
    fi
else
    echo
    echo -e "${GREEN}✓ Z_API_TOKEN is already set${NC}"
fi

# Add to PATH if not already there
if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
    echo
    echo -e "${YELLOW}Adding $INSTALL_DIR to PATH...${NC}"

    if [ -n "$SHELL_CONFIG" ]; then
        # Check if already in config
        if ! grep -q "$INSTALL_DIR" "$SHELL_CONFIG" 2>/dev/null; then
            echo "" >> "$SHELL_CONFIG"
            echo "# Added by claude-switch installer" >> "$SHELL_CONFIG"

            case "$SHELL_CONFIG" in
                *.cshrc)
                    echo "set path = (\$path $INSTALL_DIR)" >> "$SHELL_CONFIG"
                    ;;
                *)
                    echo "export PATH=\"\$PATH:$INSTALL_DIR\"" >> "$SHELL_CONFIG"
                    ;;
            esac

            echo -e "${GREEN}✓ Added to $SHELL_CONFIG${NC}"
        else
            echo -e "${YELLOW}  Already present in $SHELL_CONFIG${NC}"
        fi

        echo
        echo -e "${YELLOW}Please run the following command or restart your shell:${NC}"
        echo "  source $SHELL_CONFIG"
    else
        echo
        echo -e "${YELLOW}No shell config file found. Please add the following to your shell profile:${NC}"
        echo "  export PATH=\"\$PATH:$INSTALL_DIR\""
    fi
fi

echo
echo -e "${GREEN}Installation complete!${NC}"
echo
echo "Run 'claude-switch' to get started."
