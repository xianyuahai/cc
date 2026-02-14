#!/bin/bash
#
# Claude Code Universal Launcher for Linux/macOS
# Version 3.0
#

set -e

echo ""
echo "============================================"
echo "      Claude Code Universal Launcher v3.0"
echo "============================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Config and keys directory
CONFIG_DIR="$HOME/.config/cc"

# Keys file location
KEYS_FILE="$CONFIG_DIR/cc-keys.json"

# ============================================
# Find configuration file
# ============================================
find_config() {
    local config_file="$CONFIG_DIR/cc-config.json"

    if [[ ! -f "$config_file" ]]; then
        echo -e "${RED}[ERROR]${NC} Configuration file not found: $config_file" >&2
        echo "Please run ./install.sh to install the configuration" >&2
        exit 1
    fi

    echo "$config_file"
}

# ============================================
# Parse JSON configuration using Python or jq
# ============================================
parse_config() {
    local config_file="$1"
    
    # Check if python3 is available
    if command -v python3 &> /dev/null; then
        PYTHON_CMD="python3"
    elif command -v python &> /dev/null; then
        PYTHON_CMD="python"
    else
        echo -e "${RED}[ERROR]${NC} Python is required to parse JSON configuration"
        exit 1
    fi
    
    # Parse providers count
    PROVIDER_COUNT=$($PYTHON_CMD -c "
import json
import sys
with open('$config_file', 'r', encoding='utf-8') as f:
    data = json.load(f)
print(len(data.get('providers', [])))
")
    
    if [[ "$PROVIDER_COUNT" -eq 0 ]]; then
        echo -e "${RED}[ERROR]${NC} No providers found in configuration"
        exit 1
    fi
    
    echo -e "${GREEN}[OK]${NC} Configuration loaded: $PROVIDER_COUNT providers found"
}

# ============================================
# Get API key from keys file
# ============================================
get_key_from_file() {
    local env_var="$1"

    if [[ ! -f "$KEYS_FILE" ]]; then
        return 1
    fi

    $PYTHON_CMD -c "
import json
import sys
try:
    with open('$KEYS_FILE', 'r', encoding='utf-8') as f:
        keys = json.load(f)
    key = keys.get('$env_var', '')
    if key:
        print(key)
except:
    pass
" 2>/dev/null
}

# ============================================
# Save API key to keys file
# ============================================
save_key_to_file() {
    local env_var="$1"
    local api_key="$2"

    # Create keys file if not exists
    if [[ ! -f "$KEYS_FILE" ]]; then
        mkdir -p "$(dirname "$KEYS_FILE")"
        echo "{}" > "$KEYS_FILE"
        chmod 600 "$KEYS_FILE"
    fi

    # Update keys file using Python
    $PYTHON_CMD -c "
import json
with open('$KEYS_FILE', 'r', encoding='utf-8') as f:
    keys = json.load(f)
keys['$env_var'] = '$api_key'
with open('$KEYS_FILE', 'w', encoding='utf-8') as f:
    json.dump(keys, f, indent=2, ensure_ascii=False)
" 2>/dev/null

    chmod 600 "$KEYS_FILE"
}

# ============================================
# Get provider field value
# ============================================
get_provider_field() {
    local config_file="$1"
    local index="$2"
    local field="$3"
    
    $PYTHON_CMD -c "
import json
with open('$config_file', 'r', encoding='utf-8') as f:
    data = json.load(f)
providers = data.get('providers', [])
if $index < len(providers):
    value = providers[$index].get('$field', '')
    print(value if value is not None else '')
"
}

# ============================================
# Get model field value
# ============================================
get_model_field() {
    local config_file="$1"
    local provider_idx="$2"
    local model_idx="$3"
    local field="$4"
    
    $PYTHON_CMD -c "
import json
with open('$config_file', 'r', encoding='utf-8') as f:
    data = json.load(f)
providers = data.get('providers', [])
if $provider_idx < len(providers):
    models = providers[$provider_idx].get('models', [])
    if $model_idx < len(models):
        value = models[$model_idx].get('$field', '')
        print(value if value is not None else '')
"
}

# ============================================
# Get models count for a provider
# ============================================
get_models_count() {
    local config_file="$1"
    local index="$2"
    
    $PYTHON_CMD -c "
import json
with open('$config_file', 'r', encoding='utf-8') as f:
    data = json.load(f)
providers = data.get('providers', [])
if $index < len(providers):
    print(len(providers[$index].get('models', [])))
else:
    print(0)
"
}

# ============================================
# Show provider selection menu
# ============================================
show_provider_menu() {
    while true; do
        echo ""
        echo -e "${BLUE}[1/3]${NC} Select API Provider:"
        echo ""
        
        for ((i=1; i<=PROVIDER_COUNT; i++)); do
            local idx=$((i-1))
            local name=$(get_provider_field "$CONFIG_FILE" "$idx" "name")
            local desc=$(get_provider_field "$CONFIG_FILE" "$idx" "description")
            echo "  $i. $name - $desc"
        done
        
        echo "  0. Exit"
        echo ""
        
        read -p "Enter provider number: " choice
        
        if [[ "$choice" == "0" ]]; then
            exit 0
        fi
        
        if [[ "$choice" =~ ^[0-9]+$ ]] && [[ "$choice" -ge 1 ]] && [[ "$choice" -le "$PROVIDER_COUNT" ]]; then
            PROVIDER_CHOICE="$choice"
            break
        else
            echo -e "${RED}[ERROR]${NC} Invalid selection. Please enter a number between 1 and $PROVIDER_COUNT"
        fi
    done
}

# ============================================
# Select provider and load its data
# ============================================
select_provider() {
    local idx=$((PROVIDER_CHOICE-1))
    
    PROVIDER_NAME=$(get_provider_field "$CONFIG_FILE" "$idx" "name")
    PROVIDER_DESC=$(get_provider_field "$CONFIG_FILE" "$idx" "description")
    BASE_URL=$(get_provider_field "$CONFIG_FILE" "$idx" "baseUrl")
    AUTH_TYPE=$(get_provider_field "$CONFIG_FILE" "$idx" "authType")
    ENV_VAR=$(get_provider_field "$CONFIG_FILE" "$idx" "authTokenEnv")
    PROVIDER_APIKEY=$(get_provider_field "$CONFIG_FILE" "$idx" "apiKey")
    
    if [[ -z "$PROVIDER_NAME" ]]; then
        echo -e "${RED}[ERROR]${NC} Provider data not found for index $PROVIDER_CHOICE"
        exit 1
    fi
    
    # Normalize BASE_URL (remove trailing "/" and "/v1")
    BASE_URL=$(echo "$BASE_URL" | sed 's|/*$||' | sed 's|/v1$||' | sed 's|/*$||')
    
    # Normalize AUTH_TYPE
    if [[ "${AUTH_TYPE,,}" == "bearer" ]]; then
        AUTH_TYPE="bearer"
    elif [[ "${AUTH_TYPE,,}" == "api_key" ]]; then
        AUTH_TYPE="api_key"
    else
        echo -e "${RED}[ERROR]${NC} Invalid authType for $PROVIDER_NAME: '$AUTH_TYPE' (expected 'bearer' or 'api_key')"
        exit 1
    fi
    
    MODEL_COUNT=$(get_models_count "$CONFIG_FILE" "$idx")

    # Reset API_KEY when switching providers
    API_KEY=""

    echo -e "${GREEN}[OK]${NC} Selected provider: $PROVIDER_NAME"
}

# ============================================
# Show model selection menu
# ============================================
show_model_menu() {
    while true; do
        echo ""
        echo -e "${BLUE}[2/3]${NC} Select Model for $PROVIDER_NAME:"
        echo ""
        
        for ((j=1; j<=MODEL_COUNT; j++)); do
            local pidx=$((PROVIDER_CHOICE-1))
            local midx=$((j-1))
            local name=$(get_model_field "$CONFIG_FILE" "$pidx" "$midx" "name")
            local desc=$(get_model_field "$CONFIG_FILE" "$pidx" "$midx" "description")
            if [[ -n "$name" ]]; then
                echo "  $j. $name - $desc"
            else
                echo "  $j. [Model data missing]"
            fi
        done
        
        echo "  0. Go back"
        echo ""
        
        read -p "Enter model number: " choice
        
        if [[ "$choice" == "0" ]]; then
            show_provider_menu
            select_provider
            # Check API key, if failed, loop will continue and show provider menu again
            while ! check_api_key; do
                show_provider_menu
                select_provider
            done
            continue
        fi
        
        if [[ "$choice" =~ ^[0-9]+$ ]] && [[ "$choice" -ge 1 ]] && [[ "$choice" -le "$MODEL_COUNT" ]]; then
            MODEL_CHOICE="$choice"
            break
        else
            echo -e "${RED}[ERROR]${NC} Invalid selection. Please enter a number between 1 and $MODEL_COUNT"
        fi
    done
}

# ============================================
# Select model (load data)
# ============================================
select_model() {
    local pidx=$((PROVIDER_CHOICE-1))
    local midx=$((MODEL_CHOICE-1))
    
    MODEL=$(get_model_field "$CONFIG_FILE" "$pidx" "$midx" "model")
    FAST_MODEL=$(get_model_field "$CONFIG_FILE" "$pidx" "$midx" "fastModel")
    MODEL_NAME=$(get_model_field "$CONFIG_FILE" "$pidx" "$midx" "name")
    
    if [[ -z "$MODEL" ]]; then
        echo -e "${RED}[ERROR]${NC} Model data not found"
        exit 1
    fi
    
    echo -e "${GREEN}[OK]${NC} Selected model: $MODEL_NAME"
}

# ============================================
# Check API Key
# ============================================
check_api_key() {
    echo ""
    echo -e "${BLUE}[INFO]${NC} Checking API Key for $PROVIDER_NAME..."

    API_KEY=""

    # Step 1: Read from keys file
    local file_key
    file_key=$(get_key_from_file "$ENV_VAR")
    if [[ -n "$file_key" ]]; then
        API_KEY="$file_key"
        echo -e "${GREEN}[OK]${NC} API Key loaded from keys file"
        return
    fi

    # Step 2: Check environment variable
    if [[ -n "$ENV_VAR" ]]; then
        local env_value="${!ENV_VAR}"
        if [[ -n "$env_value" ]]; then
            echo -e "${GREEN}[OK]${NC} Found environment variable: $ENV_VAR"
            API_KEY="$env_value"
            return
        fi
    fi

    # Step 3: Prompt user and save to keys file
    echo -e "${YELLOW}[WARN]${NC} API Key not found in keys file or environment variable"
    echo ""
    echo "Please enter your API Key for $PROVIDER_NAME ($ENV_VAR):"

    # Save current terminal settings
    OLD_STTY=$(stty -g 2>/dev/null || echo "")

    # Disable terminal echo
    stty -echo 2>/dev/null || true

    API_KEY=""
    echo -n "> "

    # Read character by character
    while IFS= read -r -n1 c 2>/dev/null; do
        # Check for Enter key (empty string from read -n1 means Enter was pressed)
        if [[ -z "$c" ]]; then
            break
        fi

        # Handle backspace/delete
        if [[ "$c" == $'\177' ]] || [[ "$c" == $'\b' ]]; then
            if [[ -n "$API_KEY" ]]; then
                API_KEY="${API_KEY%?}"
                echo -ne "\b \b"
            fi
        else
            API_KEY+="$c"
            echo -n "*"
        fi
    done

    # Restore terminal settings
    if [[ -n "$OLD_STTY" ]]; then
        stty "$OLD_STTY" 2>/dev/null || true
    else
        stty echo 2>/dev/null || true
    fi

    echo ""

    if [[ -z "$API_KEY" ]]; then
        echo -e "${RED}[WARN]${NC} API Key was empty"
        return 1
    fi

    # Strip surrounding quotes if user pasted them
    API_KEY=$(echo "$API_KEY" | sed 's/^"//;s/"$//')

    # Save to keys file
    save_key_to_file "$ENV_VAR" "$API_KEY"
    echo -e "${GREEN}[OK]${NC} API Key saved to keys file"
}

# ============================================
# Calculate masked API key for diagnostics
# ============================================
calc_api_key_diag() {
    API_KEY_LEN=${#API_KEY}
    if [[ $API_KEY_LEN -ge 8 ]]; then
        API_KEY_MASKED="${API_KEY:0:4}****${API_KEY: -4}"
    else
        API_KEY_MASKED="****"
    fi
}

# ============================================
# Launch Claude Code
# ============================================
launch_setup() {
    echo ""
    echo -e "${BLUE}[3/3]${NC} Configuration Summary:"
    echo ""
    echo "============================================"
    echo "              Configuration Summary"
    echo "============================================"
    echo "  Provider:  $PROVIDER_NAME"
    echo "  API URL:   $BASE_URL"
    echo "  Model:     $MODEL_NAME"
    echo "  Model ID:  $MODEL"
    echo "============================================"
    echo ""
    
    # Export environment variables
    export ANTHROPIC_BASE_URL="$BASE_URL"
    export ANTHROPIC_MODEL="$MODEL"
    export ANTHROPIC_SMALL_FAST_MODEL="$FAST_MODEL"
    export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC="1"
    export CLAUDE_CODE_SKIP_UPDATE_CHECK="1"
    
    if [[ "$AUTH_TYPE" == "bearer" ]]; then
        export ANTHROPIC_AUTH_TOKEN="$API_KEY"
        unset ANTHROPIC_API_KEY 2>/dev/null || true
    else
        export ANTHROPIC_API_KEY="$API_KEY"
        unset ANTHROPIC_AUTH_TOKEN 2>/dev/null || true
    fi
    
    # Diagnostics output
    if [[ "${CC_DIAG:-0}" == "1" ]]; then
        calc_api_key_diag
        echo ""
        echo -e "${BLUE}[DIAG]${NC} AUTH_TYPE: $AUTH_TYPE"
        echo -e "${BLUE}[DIAG]${NC} ANTHROPIC_BASE_URL: $ANTHROPIC_BASE_URL"
        echo -e "${BLUE}[DIAG]${NC} ANTHROPIC_MODEL: $ANTHROPIC_MODEL"
        echo -e "${BLUE}[DIAG]${NC} ANTHROPIC_SMALL_FAST_MODEL: $ANTHROPIC_SMALL_FAST_MODEL"
        if [[ "$AUTH_TYPE" == "bearer" ]]; then
            echo -e "${BLUE}[DIAG]${NC} ANTHROPIC_AUTH_TOKEN: $API_KEY_MASKED (len=$API_KEY_LEN)"
            echo -e "${BLUE}[DIAG]${NC} ANTHROPIC_API_KEY: (empty)"
        else
            echo -e "${BLUE}[DIAG]${NC} ANTHROPIC_API_KEY: $API_KEY_MASKED (len=$API_KEY_LEN)"
            echo -e "${BLUE}[DIAG]${NC} ANTHROPIC_AUTH_TOKEN: (empty)"
        fi
        echo -e "${BLUE}[DIAG]${NC} Set CC_DIAG=0 to skip this output."
    fi
    
    echo ""
    echo -e "${GREEN}[+]${NC} Starting Claude Code..."
    echo ""
    
    # Check if claude command exists
    if ! command -v claude &> /dev/null; then
        echo -e "${RED}[ERROR]${NC} 'claude' command not found."
        echo "Please install Claude Code CLI first:"
        echo "  npm install -g @anthropic-ai/claude-code"
        exit 1
    fi
    
    claude
}

# ============================================
# Main
# ============================================
main() {
    # Find configuration file
    CONFIG_FILE=$(find_config)

    # Parse configuration
    parse_config "$CONFIG_FILE"

    # Show provider selection menu (or use CC_PROVIDER for non-interactive)
    if [[ -n "${CC_PROVIDER:-}" ]]; then
        PROVIDER_CHOICE="$CC_PROVIDER"
    else
        show_provider_menu
    fi

    # Load selected provider data
    select_provider

    # Check API key
    while ! check_api_key; do
        # User cancelled or entered empty key, go back to provider selection
        if [[ -n "${CC_PROVIDER:-}" ]]; then
            # Non-interactive mode, exit
            echo -e "${RED}[ERROR]${NC} API Key is required"
            exit 1
        fi
        show_provider_menu
        select_provider
    done

    # Show model selection menu (or use CC_MODEL for non-interactive)
    if [[ -n "${CC_MODEL:-}" ]]; then
        MODEL_CHOICE="$CC_MODEL"
        select_model
    else
        show_model_menu
        select_model
    fi

    # Launch
    launch_setup
}

# Run main function
main "$@"
