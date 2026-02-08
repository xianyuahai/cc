# ===========================================
# Claude Code 通用启动器 - PowerShell 函数配置
# ===========================================
#
# 使用方法:
# 1. 将以下内容复制到你的 PowerShell 配置文件 ($PROFILE)
# 2. 修改配置中的 API Keys
# 3. 重启 PowerShell 或运行 . $PROFILE
# 4. 输入 cc 启动
#
# 添加方法:
#   notepad $PROFILE
# 然后粘贴本文件全部内容
# ===========================================

function cc {
    <#
    .SYNOPSIS
        通用 Claude Code 启动器 - 支持多服务商
    .DESCRIPTION
        支持 OpenRouter、DeepSeek、Z.ai、Anthropic 官方等多种 API 服务商
    .PARAMETER ConfigPath
        配置文件路径，默认为脚本所在目录的 cc-config.json
    .EXAMPLE
        cc
    .EXAMPLE
        cc -ConfigPath "C:\custom\config.json"
    #>
    [CmdletBinding()]
    param(
        [string]$ConfigPath = "$PSScriptRoot\cc-config.json"
    )
    
    # 如果没有指定配置文件，尝试默认位置
    if (-not (Test-Path $ConfigPath)) {
        $defaultPath = "$env:USERPROFILE\cc-config.json"
        if (Test-Path $defaultPath) {
            $ConfigPath = $defaultPath
        }
    }
    
    # 颜色定义
    $Colors = @{
        Green = "`e[32m"
        Cyan = "`e[36m"
        Yellow = "`e[33m"
        Red = "`e[31m"
        Gray = "`e[90m"
        Blue = "`e[34m"
        Magenta = "`e[35m"
        Reset = "`e[0m"
        Bold = "`e[1m"
    }
    
    function Show-Header {
        Clear-Host
        Write-Host "`n$($Colors.Green)╔══════════════════════════════════════════════════════════════╗$($Colors.Reset)"
        Write-Host "$($Colors.Green)║$($Colors.Bold)           Claude Code 通用启动器 v2.0                      $($Colors.Reset)$($Colors.Green)║$($Colors.Reset)"
        Write-Host "$($Colors.Green)╚══════════════════════════════════════════════════════════════╝$($Colors.Reset)`n"
    }
    
    function Show-Error { param([string]$Message) Write-Host "$($Colors.Red)❌ $Message$($Colors.Reset)" }
    function Show-Success { param([string]$Message) Write-Host "$($Colors.Green)✓ $Message$($Colors.Reset)" }
    function Show-Info { param([string]$Message) Write-Host "$($Colors.Cyan)ℹ $Message$($Colors.Reset)" }
    
    function Read-Config {
        param([string]$Path)
        
        if (-not (Test-Path $Path)) {
            Show-Error "配置文件不存在: $Path"
            Show-Info "创建默认配置文件..."
            
            # 创建默认配置
            $defaultConfig = @{
                providers = @(
                    @{
                        name = "OpenRouter"
                        description = "多模型聚合服务"
                        baseUrl = "https://openrouter.ai/api"
                        authType = "bearer"
                        authTokenEnv = "OPENROUTER_API_KEY"
                        models = @(
                            @{ name = "DeepSeek V3"; model = "deepseek/deepseek-chat"; fastModel = "deepseek/deepseek-chat"; description = "推荐 - 性价比高" },
                            @{ name = "DeepSeek R1"; model = "deepseek/deepseek-r1"; fastModel = "deepseek/deepseek-r1"; description = "推理能力强" },
                            @{ name = "Gemini 2.5 Pro"; model = "google/gemini-2.5-pro-preview"; fastModel = "google/gemini-2.5-flash-preview"; description = "谷歌最强" },
                            @{ name = "Claude 3.7 Sonnet"; model = "anthropic/claude-3.7-sonnet"; fastModel = "anthropic/claude-3.5-haiku"; description = "Claude最新" }
                        )
                    },
                    @{
                        name = "DeepSeek Official"
                        description = "DeepSeek 官方 API"
                        baseUrl = "https://api.deepseek.com/anthropic"
                        authType = "bearer"
                        authTokenEnv = "DEEPSEEK_API_KEY"
                        models = @(
                            @{ name = "DeepSeek Chat"; model = "deepseek-chat"; fastModel = "deepseek-chat"; description = "通用对话" },
                            @{ name = "DeepSeek Reasoner"; model = "deepseek-reasoner"; fastModel = "deepseek-reasoner"; description = "推理模型" }
                        )
                    },
                    @{
                        name = "Anthropic Official"
                        description = "Anthropic 官方 API"
                        baseUrl = "https://api.anthropic.com"
                        authType = "api_key"
                        authTokenEnv = "ANTHROPIC_API_KEY"
                        models = @(
                            @{ name = "Claude 3.7 Sonnet"; model = "claude-3-7-sonnet-20250219"; fastModel = "claude-3-5-haiku-20241022"; description = "最新模型" },
                            @{ name = "Claude 3.5 Sonnet"; model = "claude-3-5-sonnet-20241022"; fastModel = "claude-3-5-haiku-20241022"; description = "稳定版" }
                        )
                    },
                    @{
                        name = "Local/Custom"
                        description = "本地或自定义端点"
                        baseUrl = "http://localhost:8080/v1"
                        authType = "bearer"
                        authTokenEnv = "LOCAL_API_KEY"
                        models = @(
                            @{ name = "Local Model"; model = "local-model"; fastModel = "local-model"; description = "本地部署" }
                        )
                    }
                )
            }
            
            $defaultConfig | ConvertTo-Json -Depth 10 | Out-File -FilePath $Path -Encoding UTF8
            Show-Success "已创建默认配置文件: $Path"
            Show-Info "请编辑配置文件，添加你的 API Keys 和自定义模型"
            return $defaultConfig
        }
        
        try {
            $config = Get-Content $Path -Raw -Encoding UTF8 | ConvertFrom-Json
            return $config
        }
        catch {
            Show-Error "解析配置文件失败: $_"
            return $null
        }
    }
    
    function Select-Provider {
        param($Providers)
        
        Write-Host "$($Colors.Bold)$($Colors.Cyan)📡 选择 API 服务商:$($Colors.Reset)`n"
        
        for ($i = 0; $i -lt $Providers.Count; $i++) {
            $num = ($i + 1).ToString().PadLeft(2)
            $name = $Providers[$i].name.PadRight(20)
            $desc = $Providers[$i].description
            Write-Host "  $num. $($Colors.Cyan)$name$($Colors.Reset) $desc"
        }
        Write-Host "   0. $($Colors.Red)退出$($Colors.Reset)`n"
        
        do {
            $selection = Read-Host "$($Colors.Gray)请输入服务商编号 (0-$($Providers.Count))$($Colors.Reset)"
            $valid = $selection -match '^\d+$' -and [int]$selection -ge 0 -and [int]$selection -le $Providers.Count
            if (-not $valid) { Show-Error "无效输入，请重新选择" }
        } while (-not $valid)
        
        $choice = [int]$selection
        if ($choice -eq 0) { return $null }
        return $Providers[$choice - 1]
    }
    
    function Select-Model {
        param($Models, $ProviderName)
        
        Write-Host "`n$($Colors.Bold)$($Colors.Cyan)🤖 选择模型 ($ProviderName):$($Colors.Reset)`n"
        
        for ($i = 0; $i -lt $Models.Count; $i++) {
            $num = ($i + 1).ToString().PadLeft(2)
            $name = $Models[$i].name.PadRight(20)
            $desc = $Models[$i].description
            $modelId = $Models[$i].model
            Write-Host "  $num. $($Colors.Cyan)$name$($Colors.Reset) $desc"
            Write-Host "      $($Colors.Gray)$modelId$($Colors.Reset)"
        }
        Write-Host "   0. $($Colors.Red)返回上级$($Colors.Reset)`n"
        
        do {
            $selection = Read-Host "$($Colors.Gray)请输入模型编号 (0-$($Models.Count))$($Colors.Reset)"
            $valid = $selection -match '^\d+$' -and [int]$selection -ge 0 -and [int]$selection -le $Models.Count
            if (-not $valid) { Show-Error "无效输入，请重新选择" }
        } while (-not $valid)
        
        $choice = [int]$selection
        if ($choice -eq 0) { return $null }
        return $Models[$choice - 1]
    }
    
    function Get-ApiKey {
        param($Provider)
        
        $envVarName = $Provider.authTokenEnv
        $apiKey = [Environment]::GetEnvironmentVariable($envVarName, "User")
        if ([string]::IsNullOrWhiteSpace($apiKey)) {
            $apiKey = [Environment]::GetEnvironmentVariable($envVarName, "Process")
        }
        
        if ([string]::IsNullOrWhiteSpace($apiKey)) {
            Write-Host "`n$($Colors.Yellow)⚠ 未找到环境变量: $envVarName$($Colors.Reset)"
            Write-Host "$($Colors.Gray)请设置 API Key，或输入临时的 Key:$($Colors.Reset)"
            $apiKey = Read-Host "API Key" -MaskInput
            
            if ([string]::IsNullOrWhiteSpace($apiKey)) {
                Show-Error "API Key 不能为空"
                return $null
            }
        }
        
        return $apiKey
    }
    
    function Set-ClaudeEnvironment {
        param($Provider, $Model, $ApiKey)
        
        $env:ANTHROPIC_BASE_URL = $Provider.baseUrl
        
        switch ($Provider.authType) {
            "bearer" {
                $env:ANTHROPIC_AUTH_TOKEN = $ApiKey
                $env:ANTHROPIC_API_KEY = ""
            }
            "api_key" {
                $env:ANTHROPIC_API_KEY = $ApiKey
                $env:ANTHROPIC_AUTH_TOKEN = ""
            }
            default {
                $env:ANTHROPIC_AUTH_TOKEN = $ApiKey
                $env:ANTHROPIC_API_KEY = ""
            }
        }
        
        $env:ANTHROPIC_MODEL = $Model.model
        $env:ANTHROPIC_SMALL_FAST_MODEL = $Model.fastModel
        $env:CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1"
        $env:CLAUDE_CODE_SKIP_UPDATE_CHECK = "1"
    }
    
    function Show-Configuration {
        param($Provider, $Model)
        Write-Host "`n$($Colors.Green)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$($Colors.Reset)"
        Write-Host "$($Colors.Bold)配置摘要:$($Colors.Reset)"
        Write-Host "$($Colors.Green)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$($Colors.Reset)"
        Write-Host "  服务商:    $($Colors.Cyan)$($Provider.name)$($Colors.Reset)"
        Write-Host "  API端点:   $($Colors.Gray)$($Provider.baseUrl)$($Colors.Reset)"
        Write-Host "  认证方式:  $($Colors.Gray)$($Provider.authType)$($Colors.Reset)"
        Write-Host "  主模型:    $($Colors.Cyan)$($Model.name)$($Colors.Reset)"
        Write-Host "  模型ID:    $($Colors.Gray)$($Model.model)$($Colors.Reset)"
        Write-Host "  快速模型:  $($Colors.Gray)$($Model.fastModel)$($Colors.Reset)"
        Write-Host "$($Colors.Green)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$($Colors.Reset)`n"
    }
    
    # ========== 主程序 ==========
    Show-Header
    
    $config = Read-Config -Path $ConfigPath
    if ($null -eq $config) { return }
    
    Show-Success "已加载配置文件"
    
    while ($true) {
        $provider = Select-Provider -Providers $config.providers
        if ($null -eq $provider) {
            Show-Info "再见！"
            return
        }
        
        Show-Success "已选择服务商: $($provider.name)"
        
        $model = Select-Model -Models $provider.models -ProviderName $provider.name
        if ($null -eq $model) { continue }
        
        Show-Success "已选择模型: $($model.name)"
        
        $apiKey = Get-ApiKey -Provider $provider
        if ($null -eq $apiKey) { continue }
        
        Set-ClaudeEnvironment -Provider $provider -Model $model -ApiKey $apiKey
        Show-Configuration -Provider $provider -Model $model
        
        $confirm = Read-Host "$($Colors.Yellow)确认启动 Claude Code? (Y/n)$($Colors.Reset)"
        if ($confirm -eq "n" -or $confirm -eq "N") {
            Show-Info "已取消"
            continue
        }
        
        Write-Host "`n$($Colors.Green)🚀 正在启动 Claude Code...$($Colors.Reset)`n"
        
        try {
            claude
        }
        catch {
            Show-Error "启动失败: $_"
            Show-Info "请确保已安装 Claude Code: npm install -g @anthropic-ai/claude-code"
            Read-Host "按 Enter 键继续"
            continue
        }
        
        Write-Host "`n"
        $continue = Read-Host "$($Colors.Cyan)Claude Code 已退出。继续使用? (y/N)$($Colors.Reset)"
        if ($continue -ne "y" -and $continue -ne "Y") {
            Show-Info "再见！"
            return
        }
    }
}

# 别名
Set-Alias -Name ccode -Value cc
Set-Alias -Name claude-launcher -Value cc

# 提示信息
Write-Host "`n$($Colors.Green)✓ Claude Code 通用启动器已加载$($Colors.Reset)"
Write-Host "$($Colors.Gray)  使用方法: 直接输入 cc$($Colors.Reset)"
Write-Host "$($Colors.Gray)  配置文件: $env:USERPROFILE\cc-config.json$($Colors.Reset)`n"
