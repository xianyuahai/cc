#!/bin/bash
#
# Claude Code Launcher Installer for Linux/macOS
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
echo "         Install Claude Code Launcher"
echo "============================================"
echo ""

# Determine install directory
# Try ~/.local/bin first, fallback to /usr/local/bin if no permission
BIN_DIR="$HOME/.local/bin"
if [[ ! -d "$BIN_DIR" ]] && [[ ! -w "$HOME/.local" ]] && [[ -w "/usr/local/bin" ]]; then
    BIN_DIR="/usr/local/bin"
fi

# Create bin directory if needed
if [[ ! -d "$BIN_DIR" ]]; then
    echo -e "${GREEN}[+]${NC} Creating bin directory: $BIN_DIR"
    mkdir -p "$BIN_DIR" 2>/dev/null || {
        echo -e "${YELLOW}[WARN]${NC} Cannot create $BIN_DIR"
        BIN_DIR="/usr/local/bin"
        echo -e "${GREEN}[+]${NC} Trying $BIN_DIR instead"
        mkdir -p "$BIN_DIR" 2>/dev/null || {
            echo -e "${RED}[ERROR]${NC} Failed to create bin directory"
            echo "Please run with sudo or create the directory manually"
            exit 1
        }
    }
else
    echo -e "${GREEN}[OK]${NC} bin directory exists: $BIN_DIR"
fi

# Create .claude directory
CLAUDE_DIR="$HOME/.claude"
if [[ ! -d "$CLAUDE_DIR" ]]; then
    echo -e "${GREEN}[+]${NC} Creating .claude directory: $CLAUDE_DIR"
    mkdir -p "$CLAUDE_DIR" || {
        echo -e "${RED}[ERROR]${NC} Failed to create .claude directory"
        exit 1
    }
else
    echo -e "${GREEN}[OK]${NC} .claude directory exists: $CLAUDE_DIR"
fi

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Copy cc.sh to bin directory
echo -e "${GREEN}[+]${NC} Copying cc.sh to $BIN_DIR..."
if [[ -f "$SCRIPT_DIR/cc.sh" ]]; then
    if [[ -w "$BIN_DIR" ]]; then
        cp "$SCRIPT_DIR/cc.sh" "$BIN_DIR/cc" || {
            echo -e "${RED}[ERROR]${NC} Failed to copy cc.sh"
            exit 1
        }
        chmod +x "$BIN_DIR/cc"
        echo -e "${GREEN}[OK]${NC} cc.sh copied as 'cc' successfully"
    else
        echo -e "${YELLOW}[WARN]${NC} Need sudo permission to write to $BIN_DIR"
        sudo cp "$SCRIPT_DIR/cc.sh" "$BIN_DIR/cc" || {
            echo -e "${RED}[ERROR]${NC} Failed to copy cc.sh"
            exit 1
        }
        sudo chmod +x "$BIN_DIR/cc"
        echo -e "${GREEN}[OK]${NC} cc.sh copied as 'cc' successfully (with sudo)"
    fi
else
    echo -e "${RED}[ERROR]${NC} cc.sh not found in $SCRIPT_DIR"
    exit 1
fi

# Copy config file
SRC_CONFIG="$SCRIPT_DIR/cc-config.json"
SRC_DEMO="$SCRIPT_DIR/demo-cc-config.json"
DEST_CONFIG="$CLAUDE_DIR/cc-config.json"
CONFIG_SOURCE=""

if [[ -f "$SRC_CONFIG" ]]; then
    CONFIG_SOURCE="$SRC_CONFIG"
elif [[ -f "$SRC_DEMO" ]]; then
    CONFIG_SOURCE="$SRC_DEMO"
fi

if [[ -z "$CONFIG_SOURCE" ]]; then
    echo -e "${YELLOW}[WARN]${NC} No cc-config.json or demo-cc-config.json found"
    echo -e "${BLUE}[INFO]${NC} You can create $DEST_CONFIG manually"
else
    OVERWRITE_CONFIG=true
    if [[ -f "$DEST_CONFIG" ]]; then
        echo ""
        read -p "Config already exists at $DEST_CONFIG. Replace it? (y/N): " REPLACE_CFG
        if [[ ! "$REPLACE_CFG" =~ ^[Yy]$ ]]; then
            OVERWRITE_CONFIG=false
        fi
    fi

    if $OVERWRITE_CONFIG; then
        if [[ "$CONFIG_SOURCE" == "$SRC_DEMO" ]]; then
            echo -e "${BLUE}[INFO]${NC} cc-config.json not found, using demo-cc-config.json"
        fi
        echo -e "${GREEN}[+]${NC} Copying config to $DEST_CONFIG..."
        cp "$CONFIG_SOURCE" "$DEST_CONFIG" || {
            echo -e "${RED}[ERROR]${NC} Failed to copy config"
            exit 1
        }
        echo -e "${GREEN}[OK]${NC} Config installed: $DEST_CONFIG"
    else
        echo -e "${BLUE}[INFO]${NC} Kept existing config: $DEST_CONFIG"
    fi
fi

# Copy keys file template (only if not exists)
SRC_KEYS_DEMO="$SCRIPT_DIR/demo-cc-keys.json"
DEST_KEYS="$CLAUDE_DIR/cc-keys.json"

if [[ -f "$SRC_KEYS_DEMO" ]]; then
    if [[ ! -f "$DEST_KEYS" ]]; then
        echo ""
        echo -e "${GREEN}[+]${NC} Creating keys file from template..."
        cp "$SRC_KEYS_DEMO" "$DEST_KEYS" || {
            echo -e "${YELLOW}[WARN]${NC} Failed to create keys file"
        }
        chmod 600 "$DEST_KEYS" 2>/dev/null || true
        echo -e "${GREEN}[OK]${NC} Keys file created: $DEST_KEYS"
        echo -e "${BLUE}[INFO]${NC} Edit this file to add your API keys"
    else
        echo -e "${GREEN}[OK]${NC} Keys file already exists: $DEST_KEYS"
    fi
fi

# Check if bin directory is in PATH
echo ""
echo -e "${GREEN}[+]${NC} Checking PATH..."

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

# Check if BIN_DIR is in PATH
if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
    echo -e "${BLUE}[INFO]${NC} Adding $BIN_DIR to PATH..."
    
    # Add to shell config
    if [[ -f "$SHELL_CONFIG" ]]; then
        if ! grep -q "$BIN_DIR" "$SHELL_CONFIG" 2>/dev/null; then
            echo "" >> "$SHELL_CONFIG"
            echo "# Added by Claude Code Launcher installer" >> "$SHELL_CONFIG"
            echo "export PATH=\"$BIN_DIR:\$PATH\"" >> "$SHELL_CONFIG"
            echo -e "${GREEN}[OK]${NC} Added $BIN_DIR to PATH in $SHELL_CONFIG"
        else
            echo -e "${GREEN}[OK]${NC} $BIN_DIR already in $SHELL_CONFIG"
        fi
    fi
    
    # For system-wide install, also add to /etc/paths on macOS
    if [[ "$BIN_DIR" == "/usr/local/bin" ]] && [[ "$OSTYPE" == "darwin"* ]]; then
        if [[ -f "/etc/paths" ]]; then
            if ! grep -q "^/usr/local/bin$" "/etc/paths"; then
                echo -e "${BLUE}[INFO]${NC} /usr/local/bin is a standard path on macOS"
            fi
        fi
    fi
    
    echo -e "${YELLOW}[INFO]${NC} Please run 'source $SHELL_CONFIG' or restart your terminal for PATH changes to take effect"
else
    echo -e "${GREEN}[OK]${NC} $BIN_DIR already in PATH"
fi

# Check if Python is installed
echo ""
echo -e "${GREEN}[+]${NC} Checking dependencies..."
if command -v python3 &> /dev/null; then
    echo -e "${GREEN}[OK]${NC} Python3 is installed"
elif command -v python &> /dev/null; then
    echo -e "${GREEN}[OK]${NC} Python is installed"
else
    echo -e "${YELLOW}[WARN]${NC} Python3 is not installed"
    echo "Please install Python3 for JSON parsing:"
    echo "  Ubuntu/Debian: sudo apt-get install python3"
    echo "  macOS: brew install python3"
    echo "  CentOS/RHEL: sudo dnf install python3"
fi

# Check if claude is installed
if command -v claude &> /dev/null; then
    echo -e "${GREEN}[OK]${NC} Claude Code CLI is installed"
else
    echo -e "${YELLOW}[WARN]${NC} Claude Code CLI is not installed"
    echo "Please install it with: npm install -g @anthropic-ai/claude-code"
fi

echo ""
echo "============================================"
echo "         Installation Complete!"
echo "============================================"
echo ""
echo "Binary location: $BIN_DIR/cc"
echo "Config location: $CLAUDE_DIR/cc-config.json"
echo "Keys location: $CLAUDE_DIR/cc-keys.json"
echo ""
echo "To use the launcher:"
echo "  1. Run: source $SHELL_CONFIG (or restart terminal)"
echo "  2. Run: cc"
echo ""
echo "Edit $CLAUDE_DIR/cc-keys.json to add your API keys"
echo ""

# Offer to edit keys file
if [[ -f "$DEST_KEYS" ]]; then
    read -p "Would you like to edit the keys file now? (y/N): " EDIT_NOW
    if [[ "$EDIT_NOW" =~ ^[Yy]$ ]]; then
        # Try to find an editor
        if [[ -n "$EDITOR" ]]; then
            "$EDITOR" "$DEST_KEYS"
        elif command -v nano &> /dev/null; then
            nano "$DEST_KEYS"
        elif command -v vim &> /dev/null; then
            vim "$DEST_KEYS"
        elif command -v vi &> /dev/null; then
            vi "$DEST_KEYS"
        else
            echo -e "${YELLOW}[WARN]${NC} No text editor found. Please edit $DEST_KEYS manually"
        fi
    fi
fi

exit 0
