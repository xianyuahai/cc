#!/bin/bash
#
# Claude Code Launcher Uninstaller for Linux/macOS
# Version 3.0
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo ""
echo "============================================"
echo "       Uninstall Claude Code Launcher"
echo "============================================"
echo ""

# Determine install directory
BIN_DIR="$HOME/.local/bin"
if [[ ! -f "$BIN_DIR/cc" ]] && [[ -f "/usr/local/bin/cc" ]]; then
    BIN_DIR="/usr/local/bin"
fi

CC_SCRIPT="$BIN_DIR/cc"
if [[ -f "$CC_SCRIPT" ]]; then
    echo -e "${GREEN}[+]${NC} Removing cc script..."
    if [[ -w "$BIN_DIR" ]]; then
        rm "$CC_SCRIPT" || {
            echo -e "${RED}[ERROR]${NC} Failed to remove cc"
        }
        echo -e "${GREEN}[OK]${NC} cc removed"
    else
        echo -e "${YELLOW}[WARN]${NC} Need sudo permission to remove cc"
        sudo rm "$CC_SCRIPT" || {
            echo -e "${RED}[ERROR]${NC} Failed to remove cc"
        }
        echo -e "${GREEN}[OK]${NC} cc removed (with sudo)"
    fi
else
    echo -e "${BLUE}[INFO]${NC} cc not found: $CC_SCRIPT"
fi

# Remove config file
CONFIG_DIR="$HOME/.config/cc"
CONFIG_JSON="$CONFIG_DIR/cc-config.json"
if [[ -f "$CONFIG_JSON" ]]; then
    echo ""
    read -p "Delete config file $CONFIG_JSON? (y/N): " DEL_CFG
    if [[ "$DEL_CFG" =~ ^[Yy]$ ]]; then
        echo -e "${GREEN}[+]${NC} Removing cc-config.json..."
        rm "$CONFIG_JSON" || {
            echo -e "${RED}[ERROR]${NC} Failed to remove cc-config.json"
        }
        echo -e "${GREEN}[OK]${NC} cc-config.json removed"
    else
        echo -e "${BLUE}[INFO]${NC} Kept config file: $CONFIG_JSON"
    fi
else
    echo -e "${BLUE}[INFO]${NC} cc-config.json not found: $CONFIG_JSON"
fi

# Remove keys file
KEYS_JSON="$CONFIG_DIR/cc-keys.json"
if [[ -f "$KEYS_JSON" ]]; then
    echo ""
    read -p "Delete keys file $KEYS_JSON? (y/N): " DEL_KEYS
    if [[ "$DEL_KEYS" =~ ^[Yy]$ ]]; then
        echo -e "${GREEN}[+]${NC} Removing cc-keys.json..."
        rm "$KEYS_JSON" || {
            echo -e "${RED}[ERROR]${NC} Failed to remove cc-keys.json"
        }
        echo -e "${GREEN}[OK]${NC} cc-keys.json removed"
    else
        echo -e "${BLUE}[INFO]${NC} Kept keys file: $KEYS_JSON"
    fi
else
    echo -e "${BLUE}[INFO]${NC} cc-keys.json not found: $KEYS_JSON"
fi

# Remove from PATH
echo ""
read -p "Remove $BIN_DIR from PATH in shell config? (y/N): " DEL_PATH
if [[ "$DEL_PATH" =~ ^[Yy]$ ]]; then
    echo -e "${GREEN}[+]${NC} Removing $BIN_DIR from PATH..."

    # Determine shell config file
    SHELL_CONFIG=""
    if [[ -n "$ZSH_VERSION" ]] || [[ "$SHELL" == *"zsh"* ]]; then
        SHELL_CONFIG="$HOME/.zshrc"
    elif [[ -n "$BASH_VERSION" ]] || [[ "$SHELL" == *"bash"* ]]; then
        if [[ "$OSTYPE" == "darwin"* ]]; then
            SHELL_CONFIG="$HOME/.bash_profile"
        else
            SHELL_CONFIG="$HOME/.bashrc"
        fi
    else
        SHELL_CONFIG="$HOME/.profile"
    fi

    if [[ -f "$SHELL_CONFIG" ]]; then
        # Remove the line that adds BIN_DIR to PATH
        if grep -q "$BIN_DIR" "$SHELL_CONFIG" 2>/dev/null; then
            # Create a backup
            cp "$SHELL_CONFIG" "$SHELL_CONFIG.bak"
            # Remove lines containing the BIN_DIR path addition
            sed -i.tmp "/export PATH=\"$BIN_DIR:\\\$PATH\"/d" "$SHELL_CONFIG" 2>/dev/null || \
            sed -i.bak "/export PATH=\"$BIN_DIR:\\\$PATH\"/d" "$SHELL_CONFIG" 2>/dev/null || {
                echo -e "${YELLOW}[WARN]${NC} Failed to update $SHELL_CONFIG automatically"
                echo -e "${BLUE}[INFO]${NC} Please remove the PATH line manually from $SHELL_CONFIG"
            }
            # Clean up backup files
            rm -f "$SHELL_CONFIG.tmp" "$SHELL_CONFIG.bak"
            echo -e "${GREEN}[OK]${NC} Removed $BIN_DIR from PATH in $SHELL_CONFIG"
        else
            echo -e "${BLUE}[INFO]${NC} $BIN_DIR not found in $SHELL_CONFIG"
        fi
    fi

    echo -e "${BLUE}[INFO]${NC} Run 'source $SHELL_CONFIG' or restart your terminal for changes to take effect"
else
    echo -e "${BLUE}[INFO]${NC} Kept PATH unchanged"
fi

echo ""
echo "============================================"
echo "       Uninstallation Complete!"
echo "============================================"
echo ""

exit 0
