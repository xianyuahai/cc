@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

title Claude Code Launcher

echo.
echo ============================================
echo      Claude Code Universal Launcher v2.0
echo ============================================
echo.

:: Check config file
if not exist "%~dp0cc-config.json" (
    echo [ERROR] Configuration file not found: %~dp0cc-config.json
    echo Please make sure cc-config.json is in the same directory
    pause
    exit /b 1
)

echo [1/3] Select API Provider:
echo.
echo   1. OpenRouter - Multi-model aggregator
echo   2. DeepSeek Official - DeepSeek API
echo   3. Z.ai - Zhipu AI
echo   4. Anthropic Official - Claude API
echo   5. Google Vertex AI - Enterprise
echo   6. Local/Custom - Local deployment
echo   0. Exit
echo.

set /p provider="Enter provider number: "

if "%provider%"=="0" exit /b 0
if "%provider%"=="1" goto :OpenRouter
if "%provider%"=="2" goto :DeepSeek
if "%provider%"=="3" goto :Zai
if "%provider%"=="4" goto :Anthropic
if "%provider%"=="5" goto :Vertex
if "%provider%"=="6" goto :Local

echo [ERROR] Invalid selection
pause
exit /b 1

:OpenRouter
set PROVIDER_NAME=OpenRouter
set BASE_URL=https://openrouter.ai/api
set AUTH_TYPE=bearer
set ENV_VAR=OPENROUTER_API_KEY
call :CheckApiKey
if "!API_KEY!"=="" goto :OpenRouter
goto :SelectModel_OpenRouter

:SelectModel_OpenRouter
echo.
echo [2/3] Select Model:
echo.
echo   1. DeepSeek V3 (Recommended - Best value)
echo   2. DeepSeek R1 (Strong reasoning)
echo   3. Gemini 2.5 Pro (Google's best)
echo   4. Gemini 2.5 Flash (Fast)
echo   5. Qwen 2.5 Coder 32B (Code specialized)
echo   6. Claude 3.7 Sonnet
echo   7. Claude 3.5 Sonnet
echo   8. GPT-4o
echo.
set /p model="Enter model number: "
if "%model%"=="1" (set MODEL=deepseek/deepseek-chat&set FAST_MODEL=deepseek/deepseek-chat&set MODEL_NAME=DeepSeek V3&goto :LaunchSetup)
if "%model%"=="2" (set MODEL=deepseek/deepseek-r1&set FAST_MODEL=deepseek/deepseek-r1&set MODEL_NAME=DeepSeek R1&goto :LaunchSetup)
if "%model%"=="3" (set MODEL=google/gemini-2.5-pro-preview&set FAST_MODEL=google/gemini-2.5-flash-preview&set MODEL_NAME=Gemini 2.5 Pro&goto :LaunchSetup)
if "%model%"=="4" (set MODEL=google/gemini-2.5-flash-preview&set FAST_MODEL=google/gemini-2.5-flash-preview&set MODEL_NAME=Gemini 2.5 Flash&goto :LaunchSetup)
if "%model%"=="5" (set MODEL=qwen/qwen-2.5-coder-32b-instruct&set FAST_MODEL=qwen/qwen-2.5-coder-32b-instruct&set MODEL_NAME=Qwen 2.5 Coder 32B&goto :LaunchSetup)
if "%model%"=="6" (set MODEL=anthropic/claude-3.7-sonnet&set FAST_MODEL=anthropic/claude-3.5-haiku&set MODEL_NAME=Claude 3.7 Sonnet&goto :LaunchSetup)
if "%model%"=="7" (set MODEL=anthropic/claude-3.5-sonnet&set FAST_MODEL=anthropic/claude-3.5-haiku&set MODEL_NAME=Claude 3.5 Sonnet&goto :LaunchSetup)
if "%model%"=="8" (set MODEL=openai/gpt-4o&set FAST_MODEL=openai/gpt-4o-mini&set MODEL_NAME=GPT-4o&goto :LaunchSetup)
echo [ERROR] Invalid selection
goto :SelectModel_OpenRouter

:DeepSeek
set PROVIDER_NAME=DeepSeek Official
set BASE_URL=https://api.deepseek.com/anthropic
set AUTH_TYPE=bearer
set ENV_VAR=DEEPSEEK_API_KEY
call :CheckApiKey
if "!API_KEY!"=="" goto :DeepSeek
goto :SelectModel_DeepSeek

:SelectModel_DeepSeek
echo.
echo [2/3] Select Model:
echo.
echo   1. DeepSeek Chat (General conversation)
echo   2. DeepSeek Reasoner (Reasoning model)
echo.
set /p model="Enter model number: "
if "%model%"=="1" (set MODEL=deepseek-chat&set FAST_MODEL=deepseek-chat&set MODEL_NAME=DeepSeek Chat&goto :LaunchSetup)
if "%model%"=="2" (set MODEL=deepseek-reasoner&set FAST_MODEL=deepseek-reasoner&set MODEL_NAME=DeepSeek Reasoner&goto :LaunchSetup)
echo [ERROR] Invalid selection
goto :SelectModel_DeepSeek

:Zai
set PROVIDER_NAME=Z.ai
set BASE_URL=https://api.z.ai/api/anthropic
set AUTH_TYPE=bearer
set ENV_VAR=ZAI_API_KEY
call :CheckApiKey
if "!API_KEY!"=="" goto :Zai
goto :SelectModel_Zai

:SelectModel_Zai
echo.
echo [2/3] Select Model:
echo.
echo   1. GLM-4.5 (Zhipu large model)
echo   2. GLM-4.5 Air (Fast)
echo.
set /p model="Enter model number: "
if "%model%"=="1" (set MODEL=z-ai/glm-4.5&set FAST_MODEL=z-ai/glm-4.5-air&set MODEL_NAME=GLM-4.5&goto :LaunchSetup)
if "%model%"=="2" (set MODEL=z-ai/glm-4.5-air&set FAST_MODEL=z-ai/glm-4.5-air&set MODEL_NAME=GLM-4.5 Air&goto :LaunchSetup)
echo [ERROR] Invalid selection
goto :SelectModel_Zai

:Anthropic
set PROVIDER_NAME=Anthropic Official
set BASE_URL=https://api.anthropic.com
set AUTH_TYPE=api_key
set ENV_VAR=ANTHROPIC_API_KEY
call :CheckApiKey
if "!API_KEY!"=="" goto :Anthropic
goto :SelectModel_Anthropic

:SelectModel_Anthropic
echo.
echo [2/3] Select Model:
echo.
echo   1. Claude 3.7 Sonnet (Latest)
echo   2. Claude 3.5 Sonnet (Stable)
echo   3. Claude 3.5 Haiku (Fast)
echo.
set /p model="Enter model number: "
if "%model%"=="1" (set MODEL=claude-3-7-sonnet-20250219&set FAST_MODEL=claude-3-5-haiku-20241022&set MODEL_NAME=Claude 3.7 Sonnet&goto :LaunchSetup)
if "%model%"=="2" (set MODEL=claude-3-5-sonnet-20241022&set FAST_MODEL=claude-3-5-haiku-20241022&set MODEL_NAME=Claude 3.5 Sonnet&goto :LaunchSetup)
if "%model%"=="3" (set MODEL=claude-3-5-haiku-20241022&set FAST_MODEL=claude-3-5-haiku-20241022&set MODEL_NAME=Claude 3.5 Haiku&goto :LaunchSetup)
echo [ERROR] Invalid selection
goto :SelectModel_Anthropic

:Vertex
set PROVIDER_NAME=Google Vertex AI
set BASE_URL=https://us-central1-aiplatform.googleapis.com/v1/projects/PROJECT_ID/locations/us-central1/publishers/anthropic/models
set AUTH_TYPE=bearer
set ENV_VAR=GOOGLE_API_KEY
call :CheckApiKey
if "!API_KEY!"=="" goto :Vertex
goto :SelectModel_Vertex

:SelectModel_Vertex
echo.
echo [2/3] Select Model:
echo.
echo   1. Claude 3.5 Sonnet (Vertex)
echo.
set /p model="Enter model number: "
if "%model%"=="1" (set MODEL=claude-3-5-sonnet-v2@20241022&set FAST_MODEL=claude-3-haiku@20240307&set MODEL_NAME=Claude 3.5 Sonnet&goto :LaunchSetup)
echo [ERROR] Invalid selection
goto :SelectModel_Vertex

:Local
set PROVIDER_NAME=Local/Custom
set BASE_URL=http://localhost:8080/v1
set AUTH_TYPE=bearer
set ENV_VAR=LOCAL_API_KEY
call :CheckApiKey
if "!API_KEY!"=="" goto :Local
goto :SelectModel_Local

:SelectModel_Local
echo.
echo [2/3] Select Model:
echo.
echo   1. Local Model (Local deployment)
echo.
set /p model="Enter model number: "
if "%model%"=="1" (set MODEL=local-model&set FAST_MODEL=local-model&set MODEL_NAME=Local Model&goto :LaunchSetup)
echo [ERROR] Invalid selection
goto :SelectModel_Local

:CheckApiKey
echo.
echo [INFO] Checking API Key for %PROVIDER_NAME%...

:: Initialize API_KEY
set "API_KEY="

:: Step 1: Try to read from cc-api-keys.json
set "JSON_FILE=%~dp0cc-api-keys.json"
if exist "!JSON_FILE!" (
    :: Use PowerShell to extract API key from JSON
    for /f "delims=" %%a in ('powershell -NoProfile -Command "try { $json = Get-Content '!JSON_FILE!' -Raw -Encoding UTF8 | ConvertFrom-Json; $provider = $json.providers | Where-Object { $_.name -eq '%PROVIDER_NAME%' }; if ($provider -and $provider.apiKey) { Write-Output $provider.apiKey } } catch { }"') do (
        set "API_KEY=%%a"
    )
    
    if not "!API_KEY!"=="" (
        echo [OK] API Key loaded from cc-api-keys.json
        goto :CheckApiKey_End
    )
)

:: Step 2: Check environment variable
if not "!%ENV_VAR%!"=="" (
    echo [OK] Found environment variable: %ENV_VAR%
    set "API_KEY=!%ENV_VAR%!"
    goto :CheckApiKey_End
)

:: Step 3: Prompt user
echo [WARN] API Key not found in cc-api-keys.json or environment variable
echo.
echo Please enter your API Key for %PROVIDER_NAME%:
set /p "API_KEY=> "

if "!API_KEY!"=="" (
    echo [ERROR] API Key cannot be empty
    pause
    set "API_KEY="
    goto :CheckApiKey_End
)

echo [OK] API Key entered manually

:CheckApiKey_End
goto :eof

:LaunchSetup
echo.
echo [3/3] Configuration Summary:
echo.
echo ============================================
echo              Configuration Summary
echo ============================================
echo  Provider:  %PROVIDER_NAME%
echo  API URL:   %BASE_URL%
echo  Model:     %MODEL_NAME%
echo  Model ID:  %MODEL%
echo ============================================
echo.

:: Set environment variables
set ANTHROPIC_BASE_URL=%BASE_URL%
set ANTHROPIC_MODEL=%MODEL%
set ANTHROPIC_SMALL_FAST_MODEL=%FAST_MODEL%
set CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1
set CLAUDE_CODE_SKIP_UPDATE_CHECK=1

if "%AUTH_TYPE%"=="bearer" (
    set ANTHROPIC_AUTH_TOKEN=!API_KEY!
    set ANTHROPIC_API_KEY=
) else (
    set ANTHROPIC_API_KEY=!API_KEY!
    set ANTHROPIC_AUTH_TOKEN=
)

:: Confirm start
set /p confirm="Start Claude Code? (Y/n): "
if /i "!confirm!"=="n" exit /b 0

echo.
echo [+] Starting Claude Code...
echo.

claude

:: Ask to continue
echo.
set /p again="Claude Code exited. Continue? (y/N): "
if /i "!again!"=="y" (
    %~f0
)

endlocal
