<#
.SYNOPSIS
    Claude Code Launcher with Model Selection
.DESCRIPTION
    Interactive launcher for Claude Code supporting multiple API providers.
    API Keys are read from cc-api-keys.json. If environment variables exist, user will be warned.
#>
param(
    [string]$ConfigPath = "$PSScriptRoot\cc-config.json",
    [string]$ApiKeysPath = "$PSScriptRoot\cc-api-keys.json"
)

# Header
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "    Claude Code Launcher v2.0" -ForegroundColor Green  
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# Load config
$config = $null
if (Test-Path $ConfigPath) {
    try {
        $config = Get-Content $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
        Write-Host "[OK] Configuration loaded with $($config.providers.Count) providers" -ForegroundColor Green
    } catch {
        Write-Host "[WARN] Failed to load config, using default providers: $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

# Default providers
if ($null -eq $config) {
    $providers = @(
        @{ 
            name = "OpenRouter"; url = "https://openrouter.ai/api"; env = "OPENROUTER_API_KEY"; auth = "token"; 
            models = @(
                @{ id = "deepseek/deepseek-chat"; name = "DeepSeek V3"; description = "推荐 - 性价比高"; fastModel = "deepseek/deepseek-chat" },
                @{ id = "deepseek/deepseek-r1"; name = "DeepSeek R1"; description = "推理能力强"; fastModel = "deepseek/deepseek-r1" },
                @{ id = "google/gemini-2.5-pro-preview"; name = "Gemini 2.5 Pro"; description = "谷歌最强"; fastModel = "google/gemini-2.5-flash-preview" },
                @{ id = "anthropic/claude-3.7-sonnet"; name = "Claude 3.7 Sonnet"; description = "Claude最新"; fastModel = "anthropic/claude-3.5-haiku" }
            )
        },
        @{ 
            name = "DeepSeek Official"; url = "https://api.deepseek.com/anthropic"; env = "DEEPSEEK_API_KEY"; auth = "token"; 
            models = @(
                @{ id = "deepseek-chat"; name = "DeepSeek Chat"; description = "通用对话"; fastModel = "deepseek-chat" },
                @{ id = "deepseek-reasoner"; name = "DeepSeek Reasoner"; description = "推理模型"; fastModel = "deepseek-reasoner" }
            )
        },
        @{ 
            name = "Z.ai"; url = "https://api.z.ai/api/anthropic"; env = "ZAI_API_KEY"; auth = "token"; 
            models = @(
                @{ id = "z-ai/glm-4.5"; name = "GLM-4.5"; description = "智谱大模型"; fastModel = "z-ai/glm-4.5-air" },
                @{ id = "z-ai/glm-4.5-air"; name = "GLM-4.5 Air"; description = "轻量快速"; fastModel = "z-ai/glm-4.5-air" }
            )
        },
        @{ 
            name = "Anthropic Official"; url = "https://api.anthropic.com"; env = "ANTHROPIC_API_KEY"; auth = "key"; 
            models = @(
                @{ id = "claude-3-7-sonnet-20250219"; name = "Claude 3.7 Sonnet"; description = "最新模型"; fastModel = "claude-3-5-haiku-20241022" },
                @{ id = "claude-3-5-sonnet-20241022"; name = "Claude 3.5 Sonnet"; description = "稳定版"; fastModel = "claude-3-5-haiku-20241022" }
            )
        }
    )
} else {
    $providers = $config.providers | ForEach-Object { 
        @{ 
            name = $_.name; 
            url = $_.baseUrl; 
            env = $_.authTokenEnv;
            auth = if ($_.authType -eq "api_key") { "key" } else { "token" };
            models = @($_.models | ForEach-Object {
                @{
                    id = $_.model
                    name = $_.name
                    description = $_.description
                    fastModel = $_.fastModel
                }
            })
        } 
    }
}

# Show provider menu
Write-Host ""
Write-Host "Select Provider:" -ForegroundColor Cyan
for ($i = 0; $i -lt $providers.Count; $i++) {
    Write-Host "  $($i + 1). $($providers[$i].name)"
}
Write-Host "  0. Exit"
Write-Host ""

# Get provider selection
$choice = Read-Host "Enter number (0-$($providers.Count))"
if ($choice -eq "0") { 
    Write-Host "Goodbye!" -ForegroundColor Yellow
    exit 0 
}

$providerIndex = [int]$choice - 1
if ($providerIndex -lt 0 -or $providerIndex -ge $providers.Count) {
    Write-Host "[ERROR] Invalid selection" -ForegroundColor Red
    exit 1
}

$selectedProvider = $providers[$providerIndex]
Write-Host ""
Write-Host "[OK] Selected: $($selectedProvider.name)" -ForegroundColor Green

# Load API Keys from config file
$apiKeyConfig = $null
$configApiKey = ""
if (Test-Path $ApiKeysPath) {
    try {
        $apiKeyConfig = Get-Content $ApiKeysPath -Raw -Encoding UTF8 | ConvertFrom-Json
        $configEntry = $apiKeyConfig.providers | Where-Object { $_.name -eq $selectedProvider.name }
        if ($configEntry) {
            $configApiKey = $configEntry.apiKey
        }
    } catch {
        Write-Host "[WARN] Failed to load API keys from $ApiKeysPath" -ForegroundColor Yellow
    }
}

# Check environment variable
$envApiKey = [Environment]::GetEnvironmentVariable($selectedProvider.env, "Process")
if ([string]::IsNullOrWhiteSpace($envApiKey)) {
    $envApiKey = [Environment]::GetEnvironmentVariable($selectedProvider.env, "User")
}
if ([string]::IsNullOrWhiteSpace($envApiKey)) {
    $envApiKey = [Environment]::GetEnvironmentVariable($selectedProvider.env, "Machine")
}

# Determine which API Key to use
$apiKey = ""
$useConfigKey = $false

if (-not [string]::IsNullOrWhiteSpace($envApiKey)) {
    # Environment variable exists - warn user
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Yellow
    Write-Host "  WARNING: Environment Variable Found" -ForegroundColor Yellow
    Write-Host "========================================" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Found API Key in environment variable: $($selectedProvider.env)" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Options:" -ForegroundColor White
    Write-Host "  1. Use environment variable value (keep existing)" -ForegroundColor Green
    Write-Host "  2. Use config file value (override environment)" -ForegroundColor Yellow
    if ([string]::IsNullOrWhiteSpace($configApiKey)) {
        Write-Host "      (Note: Config file has no key for this provider)" -ForegroundColor Red
    }
    Write-Host "  3. Enter a new API Key manually" -ForegroundColor Cyan
    Write-Host ""
    
    $keyChoice = Read-Host "Select option (1-3) [default: 1]"
    
    switch ($keyChoice) {
        "2" { 
            if ([string]::IsNullOrWhiteSpace($configApiKey)) {
                Write-Host "[ERROR] Config file has no API Key for this provider" -ForegroundColor Red
                $apiKey = $envApiKey
                Write-Host "[INFO] Falling back to environment variable" -ForegroundColor Yellow
            } else {
                $apiKey = $configApiKey
                $useConfigKey = $true
                Write-Host "[OK] Using API Key from config file" -ForegroundColor Green
            }
        }
        "3" {
            $apiKey = Read-Host "Please enter your API Key"
            if ([string]::IsNullOrWhiteSpace($apiKey)) {
                Write-Host "[WARN] No key entered, using environment variable" -ForegroundColor Yellow
                $apiKey = $envApiKey
            }
        }
        default {
            $apiKey = $envApiKey
            Write-Host "[OK] Using environment variable API Key" -ForegroundColor Green
        }
    }
} else {
    # No environment variable - use config file
    if ([string]::IsNullOrWhiteSpace($configApiKey)) {
        Write-Host ""
        Write-Host "[WARN] No API Key found in config file for: $($selectedProvider.name)" -ForegroundColor Yellow
        Write-Host "Config file: $ApiKeysPath" -ForegroundColor Gray
        Write-Host ""
        $apiKey = Read-Host "Please enter your API Key"
        
        if ([string]::IsNullOrWhiteSpace($apiKey)) {
            Write-Host "[ERROR] API Key is required" -ForegroundColor Red
            exit 1
        }
    } else {
        $apiKey = $configApiKey
        $useConfigKey = $true
        Write-Host ""
        Write-Host "[OK] Loaded API Key from config file" -ForegroundColor Green
    }
}

if ([string]::IsNullOrWhiteSpace($apiKey)) {
    Write-Host "[ERROR] API Key is required" -ForegroundColor Red
    exit 1
}

# Show model selection
Write-Host ""
Write-Host "Select Model:" -ForegroundColor Cyan
Write-Host ""
for ($i = 0; $i -lt $selectedProvider.models.Count; $i++) {
    $model = $selectedProvider.models[$i]
    $modelNum = $i + 1
    Write-Host "  $modelNum. $($model.name)" -ForegroundColor White -NoNewline
    if ($model.description) {
        Write-Host " - $($model.description)" -ForegroundColor Gray
    } else {
        Write-Host ""
    }
    Write-Host "      ID: $($model.id)" -ForegroundColor DarkGray
}
Write-Host ""

$maxChoice = $selectedProvider.models.Count
$modelChoice = Read-Host "Enter number (1-$maxChoice)"
$modelIndex = [int]$modelChoice - 1
if ($modelIndex -lt 0 -or $modelIndex -ge $selectedProvider.models.Count) {
    Write-Host "[WARN] Invalid selection, using first model" -ForegroundColor Yellow
    $modelIndex = 0
}

$selectedModel = $selectedProvider.models[$modelIndex]
$selectedModelId = $selectedModel.id
$selectedFastModel = if ($selectedModel.fastModel) { $selectedModel.fastModel } else { $selectedModelId }
Write-Host ""
Write-Host "[OK] Selected model: $($selectedModel.name)" -ForegroundColor Green
Write-Host "      ID: $selectedModelId" -ForegroundColor Gray
if ($selectedModel.description) {
    Write-Host "      Description: $($selectedModel.description)" -ForegroundColor Gray
}

# Set environment variables
$env:ANTHROPIC_BASE_URL = $selectedProvider.url
$env:ANTHROPIC_MODEL = $selectedModelId
$env:ANTHROPIC_SMALL_FAST_MODEL = $selectedFastModel
$env:CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1"
$env:CLAUDE_CODE_SKIP_UPDATE_CHECK = "1"

# Set auth
if ($selectedProvider.auth -eq "key") {
    $env:ANTHROPIC_API_KEY = $apiKey
    $env:ANTHROPIC_AUTH_TOKEN = ""
} else {
    $env:ANTHROPIC_AUTH_TOKEN = $apiKey
    $env:ANTHROPIC_API_KEY = ""
}

# Show final config
Write-Host ""
Write-Host "----------------------------------------" -ForegroundColor Green
Write-Host "Configuration:" -ForegroundColor Cyan
Write-Host "  Provider: $($selectedProvider.name)"
Write-Host "  URL: $($selectedProvider.url)"
Write-Host "  Model: $($selectedModel.name)"
Write-Host "  Model ID: $selectedModelId"
Write-Host "  Fast Model: $selectedFastModel"
Write-Host "  Auth: $(if ($selectedProvider.auth -eq "key") { "API Key" } else { "Token" })"
Write-Host "----------------------------------------" -ForegroundColor Green
Write-Host ""

# Check Claude
if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Host "[ERROR] Claude Code not found!" -ForegroundColor Red
    Write-Host "Install: npm install -g @anthropic-ai/claude-code" -ForegroundColor Yellow
    exit 1
}

# Confirm start
$confirm = Read-Host "Start Claude Code? (Y/n)"
if ($confirm -eq "n" -or $confirm -eq "N") {
    Write-Host "Cancelled." -ForegroundColor Yellow
    exit 0
}

Write-Host ""
Write-Host "[OK] Starting Claude Code..." -ForegroundColor Green
Write-Host ""

# Start Claude
& claude
