# AGENTS.md - Claude Code Launcher

## Project Overview

Windows Batch launcher for Claude Code supporting multiple API providers (OpenRouter, DeepSeek, Z.ai, Anthropic, etc.)

## Project Structure

```
.
├── cc.bat              # Main Windows batch launcher script
├── cc-config.json      # Provider/model configuration
├── cc-api-keys.json    # API keys (DO NOT COMMIT - gitignored)
├── cc-README.md        # Documentation
└── .gitignore          # Git ignore patterns
```

## Build / Test / Lint Commands

**This project has no formal build system.**

Since this is a Windows Batch project:

```cmd
# Test the batch script (syntax check)
cc.bat /?

# Run the launcher
cc.bat

# No linting configured - follow Batch best practices
```

## Code Style Guidelines

### Batch Script

- **Encoding**: Use UTF-8 with BOM or ensure `chcp 65001` for UTF-8 support
- **Strict Mode**: Use `setlocal EnableDelayedExpansion` for variable handling
- **Error Handling**: Check exit codes with `if errorlevel 1` and use descriptive error messages
- **Output**: Use `echo` with labels like `[OK]`, `[ERROR]`, `[INFO]`, `[WARN]`
- **Labels**: Use `:LabelName` format with descriptive names (e.g., `:OpenRouter`, `:GetKey`)

### Naming Conventions

- **Variables**: UPPER_CASE for constants and environment-related, camelCase for local
- **Labels**: PascalCase with descriptive names (e.g., `:GetKey`, `:ShowConfig`)
- **File names**: kebab-case (e.g., `cc-config.json`)
- **Environment variables**: UPPER_CASE (e.g., `ANTHROPIC_BASE_URL`)

### JSON Configuration

- **Indentation**: 2 spaces
- **Structure**: Providers array with standardized fields
- **Required fields**: `name`, `baseUrl`, `authType`, `authTokenEnv`, `models[]`
- **Model fields**: `name`, `model`, `fastModel`, `description`

### Error Handling Pattern

```batch
if not exist "%~dp0cc-config.json" (
    echo [ERROR] Configuration file not found
    pause
    exit /b 1
)
```

### Security Requirements

- **NEVER commit `cc-api-keys.json`** - contains API keys
- Read API keys from environment variables or secure config files
- Always check for empty values before using API keys
- Use `set /p` for user input, consider masking for sensitive data

### Documentation Standards

- Batch files: Include header comments with `::` or `REM`
- Comments: Use `:: ` prefix for block comments, `REM ` for inline
- Headers: Use ASCII box drawing for visual separation
- Messages: Support both Chinese and English where appropriate

### Environment Variables

Standard variables used across the project:
- `ANTHROPIC_BASE_URL` - API endpoint URL
- `ANTHROPIC_MODEL` - Selected model ID
- `ANTHROPIC_SMALL_FAST_MODEL` - Fast model for quick tasks
- `ANTHROPIC_API_KEY` / `ANTHROPIC_AUTH_TOKEN` - Authentication

## Modification Guidelines

- **Adding new provider**: Edit `cc-config.json`, follow existing provider structure
- **Modifying UI**: Update `cc.bat` menu options and labels
- **Config changes**: Update both `cc.bat` and `cc-config.json` if changing config format
- **Test after changes**: Run `cc.bat` and verify provider selection flow works

## Important Notes

- No package managers (npm/pip/cargo) - pure Windows Batch
- No automated tests - manual testing required
- Windows-only: Designed for CMD.exe and Windows Terminal
- Git ignore: `cc-api-keys.json`, `*.log`, local configs
- UTF-8 support: Script sets `chcp 65001` for Unicode compatibility
