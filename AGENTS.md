# AGENTS.md - Claude Code Launcher

## Project Overview

PowerShell/Batch launcher for Claude Code supporting multiple API providers (OpenRouter, DeepSeek, Z.ai, Anthropic, etc.)

## Project Structure

```
.
├── cc.ps1              # Main PowerShell launcher script
├── cc.bat              # Windows batch alternative
├── cc-profile.ps1      # PowerShell $PROFILE function
├── cc-config.json      # Provider/model configuration
├── cc-api-keys.json    # API keys (DO NOT COMMIT - gitignored)
├── cc-README.md        # Documentation
└── .gitignore          # Git ignore patterns
```

## Build / Test / Lint Commands

**This project has no formal build system.**

Since this is a PowerShell/Batch project:

```powershell
# Syntax check PowerShell scripts
Get-Command .
cc.ps1
# Or run with strict mode
powershell -File cc.ps1

# Test individual functions (load in PowerShell)
. .\cc-profile.ps1
cc  # Run the launcher

# No linting configured - follow PowerShell best practices
```

## Code Style Guidelines

### PowerShell

- **Encoding**: Always use UTF-8 (`-Encoding UTF8`)
- **Strict Mode**: Prefer strict typing, use `[CmdletBinding()]`
- **Error Handling**: Use `try/catch` with descriptive messages
- **Output**: Use `Write-Host` with color coding for user feedback
- **Colors**: Follow existing pattern:
  - Green: Success/OK
  - Yellow: Warnings
  - Red: Errors
  - Cyan: Headers/Info
  - Gray: Secondary text

### Naming Conventions

- **Functions**: `Verb-Noun` format (PowerShell standard), e.g., `Select-Provider`
- **Variables**: camelCase for local, UPPER_CASE for constants/env vars
- **Parameters**: PascalCase
- **File names**: kebab-case (e.g., `cc-config.json`)

### JSON Configuration

- **Indentation**: 2 spaces
- **Structure**: Providers array with standardized fields
- **Required fields**: `name`, `baseUrl`, `authType`, `authTokenEnv`, `models[]`
- **Model fields**: `name`, `model`, `fastModel`, `description`

### Error Handling Pattern

```powershell
try {
    $config = Get-Content $Path -Raw -Encoding UTF8 | ConvertFrom-Json
} catch {
    Write-Host "[ERROR] Failed to load: $_" -ForegroundColor Red
    return $null
}
```

### Security Requirements

- **NEVER commit `cc-api-keys.json`** - contains API keys
- Read API keys from environment variables or secure config files
- Always check for null/empty values before using API keys
- Use `Read-Host -MaskInput` for password input

### Documentation Standards

- PowerShell files: Include `.SYNOPSIS` and `.DESCRIPTION` help
- Comments: Use `# ` prefix (space after hash)
- Headers: Use box-drawing characters for visual separation
- Messages: Support both Chinese and English where appropriate

### Environment Variables

Standard variables used across the project:
- `ANTHROPIC_BASE_URL` - API endpoint URL
- `ANTHROPIC_MODEL` - Selected model ID
- `ANTHROPIC_SMALL_FAST_MODEL` - Fast model for quick tasks
- `ANTHROPIC_API_KEY` / `ANTHROPIC_AUTH_TOKEN` - Authentication

## Modification Guidelines

- **Adding new provider**: Edit `cc-config.json`, follow existing provider structure
- **Modifying UI**: Update both `cc.ps1` and `cc.bat` for consistency
- **Config changes**: Update all three scripts (ps1, bat, profile) if changing config format
- **Test after changes**: Run `.
cc.ps1` and verify provider selection flow works

## Important Notes

- No package managers (npm/pip/cargo) - pure PowerShell/Batch
- No automated tests - manual testing required
- Cross-platform: PowerShell Core compatible
- Git ignore: `cc-api-keys.json`, `*.log`, local configs
