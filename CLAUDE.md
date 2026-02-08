# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Windows Batch-only launcher for Claude Code CLI supporting multiple API providers (OpenRouter, DeepSeek, Z.ai, Anthropic, Google Vertex AI, local/custom endpoints). Version 3.0.

## Commands

```cmd
# Run the launcher
cc.bat

# No build system - pure Batch/PowerShell
# No automated tests - manual testing required
```

## Architecture

### Core Components

**`cc.bat`** - Main Windows Batch launcher script:
- Entry point with UTF-8 code page support (`chcp 65001`)
- Uses PowerShell for JSON parsing (generates temp Batch file with SET commands)
- Flow: LoadConfig → ShowProviderMenu → SelectProvider → CheckApiKey → ShowModelMenu → LaunchSetup
- Exits immediately after Claude Code exits (no restart prompt)

**`cc-config.json`** - Provider/model configuration (optionally includes API keys):
- `providers[]` array with standardized fields: `name`, `description`, `baseUrl`, `authType`, `authTokenEnv`, `models[]`
- Optional provider field: `apiKey` (recommended to keep only in user-level config)
- Model fields: `name`, `model` (ID), `fastModel`, `description`
- Auth types: `"bearer"` (sets `ANTHROPIC_AUTH_TOKEN`) or `"api_key"` (sets `ANTHROPIC_API_KEY`)

### Execution Flow

1. **Find config**: prefer project `cc-config.json`, fallback to `%USERPROFILE%\.claude\cc-config.json`
2. **LoadConfig**: PowerShell parses `cc-config.json`, generates temp Batch file with `SET PROVIDER_NAME_N`, `SET MODEL_ID_N_M`, etc.
2. **Provider Selection**: User picks provider via numbered menu; loads corresponding variables
3. **API Key Resolution** (priority order):
   - Read from `cc-config.json` provider `apiKey`
   - Read from environment variable (dynamic expansion: `call set "API_KEY_TEMP=%%%ENV_VAR%%%"`)
   - Prompt user for manual input
4. **Model Selection**: User picks model from selected provider's models
5. **Launch**: Sets environment variables and runs `claude` command

### Environment Variables Set Before Launch

- `ANTHROPIC_BASE_URL` - From provider's `baseUrl`
- `ANTHROPIC_MODEL` - Selected model ID
- `ANTHROPIC_SMALL_FAST_MODEL` - Selected fast model ID
- `ANTHROPIC_AUTH_TOKEN` - API key (if `authType=bearer`)
- `ANTHROPIC_API_KEY` - API key (if `authType=api_key`)
- `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`
- `CLAUDE_CODE_SKIP_UPDATE_CHECK=1`

## Key Implementation Details

- **Delayed Expansion**: Uses `setlocal EnableDelayedExpansion` with `!variable!` syntax for runtime variable expansion
- **PowerShell JSON Parsing**: Inline PowerShell generates Batch SET commands to temp file, which is then `call`ed
- **Dynamic Variable Access**: `call set "VAR=%%%NAME%%%"` pattern to read environment variables by name stored in another variable
- **Menu Loops**: Labels like `:ShowProviderMenu_Loop` for retry on invalid input
- **Temp File Cleanup**: Generated temp config is deleted immediately after loading

## Adding New Providers

Edit `cc-config.json` - add object to `providers` array following existing structure. No changes needed to `cc.bat`.

## Security Notes

- Avoid committing API keys into repository. Prefer storing keys in `%USERPROFILE%\.claude\cc-config.json` or using environment variables.
- Script validates API key presence before launching
- Manual key entry is temporary (not persisted)
