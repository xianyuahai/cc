# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Universal launcher for Claude Code CLI supporting Windows, Linux, and macOS with multiple API providers (OpenRouter, DeepSeek, Z.ai, Anthropic, Google Vertex AI, local/custom endpoints). Version 3.0.

## Commands

### Windows
```cmd
# Run the launcher
cc.bat

# Or after installation
cc
```

### Linux/macOS
```bash
# Run the launcher
./cc.sh

# Or after installation
cc
```

**No build system** - pure Batch/PowerShell (Windows) or Bash/Python (Linux/macOS)
**No automated tests** - manual testing required

## Architecture

### Core Components

**`cc.bat`** - Main Windows Batch launcher script:
- Entry point with UTF-8 code page support (`chcp 65001`)
- Uses PowerShell for JSON parsing (generates temp Batch file with SET commands)
- Flow: LoadConfig → ShowProviderMenu → SelectProvider → CheckApiKey → ShowModelMenu → LaunchSetup
- Exits immediately after Claude Code exits (no restart prompt)

**`cc.sh`** - Main Linux/macOS Bash launcher script:
- Entry point with color support for terminal output
- Uses Python3 for JSON parsing
- Same flow as Windows version: find_config → parse_config → show_provider_menu → select_provider → check_api_key → show_model_menu → launch_setup
- Supports both interactive and non-interactive modes (via CC_PROVIDER and CC_MODEL env vars)

**`cc-config.json`** - Provider/model configuration (optionally includes API keys):
- `providers[]` array with standardized fields: `name`, `description`, `baseUrl`, `authType`, `authTokenEnv`, `models[]`
- Optional provider field: `apiKey` (recommended to keep only in user-level config)
- Model fields: `name`, `model` (ID), `fastModel`, `description`
- Auth types: `"bearer"` (sets `ANTHROPIC_AUTH_TOKEN`) or `"api_key"` (sets `ANTHROPIC_API_KEY`)

### Execution Flow

1. **Find config**: 
   - Windows: prefer project `cc-config.json`, fallback to `%USERPROFILE%\.claude\cc-config.json`
   - Linux/macOS: prefer project `cc-config.json`, fallback to `$HOME/.claude/cc-config.json`
2. **LoadConfig**: 
   - Windows: PowerShell parses `cc-config.json`, generates temp Batch file with `SET PROVIDER_NAME_N`, `SET MODEL_ID_N_M`, etc.
   - Linux/macOS: Python3 parses `cc-config.json` on-demand using helper functions
3. **Provider Selection**: User picks provider via numbered menu; loads corresponding variables
4. **API Key Resolution** (priority order):
   - Read from `cc-config.json` provider `apiKey`
   - Read from environment variable (Windows: dynamic expansion `call set "API_KEY_TEMP=%%%ENV_VAR%%%"`, Linux/macOS: indirect expansion `${!ENV_VAR}`)
   - Prompt user for manual input
5. **Model Selection**: User picks model from selected provider's models
6. **Launch**: Sets environment variables and runs `claude` command

### Environment Variables Set Before Launch

- `ANTHROPIC_BASE_URL` - From provider's `baseUrl`
- `ANTHROPIC_MODEL` - Selected model ID
- `ANTHROPIC_SMALL_FAST_MODEL` - Selected fast model ID
- `ANTHROPIC_AUTH_TOKEN` - API key (if `authType=bearer`)
- `ANTHROPIC_API_KEY` - API key (if `authType=api_key`)
- `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`
- `CLAUDE_CODE_SKIP_UPDATE_CHECK=1`

## Key Implementation Details

### Windows
- **Delayed Expansion**: Uses `setlocal EnableDelayedExpansion` with `!variable!` syntax for runtime variable expansion
- **PowerShell JSON Parsing**: Inline PowerShell generates Batch SET commands to temp file, which is then `call`ed
- **Dynamic Variable Access**: `call set "VAR=%%%NAME%%%"` pattern to read environment variables by name stored in another variable
- **Menu Loops**: Labels like `:ShowProviderMenu_Loop` for retry on invalid input
- **Temp File Cleanup**: Generated temp config is deleted immediately after loading

### Linux/macOS
- **Python3 JSON Parsing**: Uses Python3 to parse config and extract provider/model data on-demand
- **Indirect Variable Access**: Uses `${!VARNAME}` syntax for dynamic environment variable expansion
- **Color Output**: ANSI color codes for terminal output
- **Menu Loops**: Bash while loops for retry on invalid input
- **Environment Variable Export**: Uses `export` to set variables for child process (claude)

## Adding New Providers

Edit `cc-config.json` - add object to `providers` array following existing structure. No changes needed to `cc.bat`.

## Security Notes

- Avoid committing API keys into repository. Prefer storing keys in:
  - Windows: `%USERPROFILE%\.claude\cc-config.json`
  - Linux/macOS: `$HOME/.claude/cc-config.json`
  - Or using environment variables
- Script validates API key presence before launching
- Manual key entry is temporary (not persisted)
