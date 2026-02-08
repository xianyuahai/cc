@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

title Claude Code Launcher

echo.
echo ============================================
echo      Claude Code Universal Launcher v3.0
echo ============================================
echo.

:: Find config file (current directory first, then global)
set "CC_CONFIG_FILE="
set "CC_CONFIG_DIR=%USERPROFILE%\.claude"
if exist "cc-config.json" (
    set "CC_CONFIG_FILE=%CD%\cc-config.json"
    echo [INFO] Using local config: !CC_CONFIG_FILE!
) else if exist "%CC_CONFIG_DIR%\cc-config.json" (
    set "CC_CONFIG_FILE=%CC_CONFIG_DIR%\cc-config.json"
    echo [INFO] Using global config: !CC_CONFIG_FILE!
)

if not defined CC_CONFIG_FILE (
    echo [ERROR] Configuration file not found.
    echo Please create cc-config.json in current directory or %USERPROFILE%\.claude\
    pause
    exit /b 1
)

:: Load configuration from JSON
call :LoadConfig
if errorlevel 1 (
    echo [ERROR] Failed to load configuration
    pause
    exit /b 1
)

:: Show provider selection menu
call :ShowProviderMenu
if errorlevel 1 (
    exit /b 0
)

:: Load selected provider data
call :SelectProvider %PROVIDER_CHOICE%
if errorlevel 1 (
    echo [ERROR] Failed to select provider
    pause
    exit /b 1
)

:: Check API key
call :CheckApiKey
if "!API_KEY!"=="" (
    echo [ERROR] API Key is required
    pause
    exit /b 1
)

:: Show model selection menu
call :ShowModelMenu
if errorlevel 1 (
    exit /b 0
)

:: Launch
call :LaunchSetup

endlocal
exit /b 0

:: ============================================
:: Load configuration from cc-config.json
:: ============================================
:LoadConfig
set "TEMP_CONFIG=%TEMP%\cc_config_%RANDOM%.bat"

:: Use PowerShell inline to parse JSON and generate batch variables
:: The script writes SET commands to a temp file which is then called
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop';$p='%CC_CONFIG_FILE%';$j=Get-Content $p -Raw -Encoding UTF8|ConvertFrom-Json;$o=@();$o+='SET PROVIDER_COUNT='+$j.providers.Count;for($i=0;$i -lt $j.providers.Count;$i++){$pr=$j.providers[$i];$x=$i+1;$o+='SET PROVIDER_NAME_'+$x+'='+$pr.name;$o+='SET PROVIDER_DESC_'+$x+'='+$pr.description;$o+='SET PROVIDER_BASEURL_'+$x+'='+$pr.baseUrl;$o+='SET PROVIDER_AUTHTYPE_'+$x+'='+$pr.authType;$o+='SET PROVIDER_ENVVAR_'+$x+'='+$pr.authTokenEnv;$apiKey=$pr.apiKey;if($apiKey){$apiKey=$apiKey -replace '\^','^^' -replace '&','^&' -replace '<','^<' -replace '>','^>' -replace '\|','^|' -replace '"','\"'};$o+='SET PROVIDER_APIKEY_'+$x+'='+$apiKey;$o+='SET PROVIDER_MODELCOUNT_'+$x+'='+$pr.models.Count;for($m=0;$m -lt $pr.models.Count;$m++){$md=$pr.models[$m];$y=$m+1;$o+='SET MODEL_NAME_'+$x+'_'+$y+'='+$md.name;$o+='SET MODEL_ID_'+$x+'_'+$y+'='+$md.model;$o+='SET MODEL_FAST_'+$x+'_'+$y+'='+$md.fastModel;$o+='SET MODEL_DESC_'+$x+'_'+$y+'='+$md.description}}$o|Out-File '%TEMP_CONFIG%' -Encoding UTF8" >nul 2>&1

if errorlevel 1 (
    echo [ERROR] Failed to parse cc-config.json
    if exist "%TEMP_CONFIG%" del "%TEMP_CONFIG%"
    exit /b 1
)

:: Check if temp config was created
if not exist "%TEMP_CONFIG%" (
    echo [ERROR] Configuration file was not generated
    exit /b 1
)

:: Load the generated variables
call "%TEMP_CONFIG%"
del "%TEMP_CONFIG%"

if not defined PROVIDER_COUNT (
    echo [ERROR] No providers found in configuration
    exit /b 1
)

echo [OK] Configuration loaded: !PROVIDER_COUNT! providers found
exit /b 0

:: ============================================
:: Show provider selection menu
:: ============================================
:ShowProviderMenu
:ShowProviderMenu_Loop
echo.
echo [1/3] Select API Provider:
echo.

:: Display provider menu dynamically
set /a max_provider=!PROVIDER_COUNT!
for /L %%i in (1,1,!max_provider!) do (
    echo   %%i. !PROVIDER_NAME_%%i! - !PROVIDER_DESC_%%i!
)

echo   0. Exit
echo.

set /p PROVIDER_CHOICE="Enter provider number: "

:: Validate input
if "!PROVIDER_CHOICE!"=="0" exit /b 1
if "!PROVIDER_CHOICE!"=="" (
    echo [ERROR] Invalid selection
    goto :ShowProviderMenu_Loop
)

:: Check if input is a number within range
set "VALID_CHOICE="
for /L %%i in (1,1,!max_provider!) do (
    if "!PROVIDER_CHOICE!"=="%%i" set "VALID_CHOICE=1"
)

if not defined VALID_CHOICE (
    echo [ERROR] Invalid selection. Please enter a number between 1 and !max_provider!
    goto :ShowProviderMenu_Loop
)

exit /b 0

:: ============================================
:: Select provider and load its data
:: ============================================
:SelectProvider
set "SELECTED_IDX=%~1"

if not defined SELECTED_IDX (
    echo [ERROR] No provider selected
    exit /b 1
)

if "!SELECTED_IDX!"=="" (
    echo [ERROR] No provider selected
    exit /b 1
)

:: Load provider data into current context variables
set "PROVIDER_NAME=!PROVIDER_NAME_%SELECTED_IDX%!"
set "PROVIDER_DESC=!PROVIDER_DESC_%SELECTED_IDX%!"
set "BASE_URL=!PROVIDER_BASEURL_%SELECTED_IDX%!"
set "AUTH_TYPE=!PROVIDER_AUTHTYPE_%SELECTED_IDX%!"
set "ENV_VAR=!PROVIDER_ENVVAR_%SELECTED_IDX%!"
set "MODEL_COUNT=!PROVIDER_MODELCOUNT_%SELECTED_IDX%!"
set "PROVIDER_APIKEY=!PROVIDER_APIKEY_%SELECTED_IDX%!"

if not defined PROVIDER_NAME (
    echo [ERROR] Provider data not found for index !SELECTED_IDX!
    exit /b 1
)

if "!PROVIDER_NAME!"=="" (
    echo [ERROR] Provider name is empty for index !SELECTED_IDX!
    exit /b 1
)

echo [OK] Selected provider: !PROVIDER_NAME!
exit /b 0

:: ============================================
:: Show model selection menu for current provider
:: ============================================
:ShowModelMenu
:ShowModelMenu_Loop
echo.
echo [2/3] Select Model for !PROVIDER_NAME!:
echo.

:: Display model menu dynamically
set /a max_model=!MODEL_COUNT!
for /L %%j in (1,1,!max_model!) do (
    set "MNAME=!MODEL_NAME_%PROVIDER_CHOICE%_%%j!"
    set "MDESC=!MODEL_DESC_%PROVIDER_CHOICE%_%%j!"
    if defined MNAME (
        echo   %%j. !MNAME! - !MDESC!
    ) else (
        echo   %%j. [Model data missing]
    )
)

echo   0. Go back
echo.

set /p MODEL_CHOICE="Enter model number: "

:: Handle go back
if "!MODEL_CHOICE!"=="0" (
    call :ShowProviderMenu
    if errorlevel 1 exit /b 1
    call :SelectProvider !PROVIDER_CHOICE!
    goto :ShowModelMenu_Loop
)

:: Validate input
if "!MODEL_CHOICE!"=="" (
    echo [ERROR] Invalid selection
    goto :ShowModelMenu_Loop
)

set "VALID_MODEL="
for /L %%j in (1,1,!max_model!) do (
    if "!MODEL_CHOICE!"=="%%j" set "VALID_MODEL=1"
)

if not defined VALID_MODEL (
    echo [ERROR] Invalid selection. Please enter a number between 1 and !max_model!
    goto :ShowModelMenu_Loop
)

:: Load selected model data
set "MODEL=!MODEL_ID_%PROVIDER_CHOICE%_%MODEL_CHOICE%!"
set "FAST_MODEL=!MODEL_FAST_%PROVIDER_CHOICE%_%MODEL_CHOICE%!"
set "MODEL_NAME=!MODEL_NAME_%PROVIDER_CHOICE%_%MODEL_CHOICE%!"

if not defined MODEL (
    echo [ERROR] Model data not found
    exit /b 1
)

echo [OK] Selected model: !MODEL_NAME!
exit /b 0

:: ============================================
:: Check API Key
:: ============================================
:CheckApiKey
echo.
echo [INFO] Checking API Key for !PROVIDER_NAME!...

:: Initialize API_KEY
set "API_KEY="

:: Step 1: Use API key from cc-config.json (PROVIDER_APIKEY_!SELECTED_IDX!)
if not "!PROVIDER_APIKEY!"=="" (
    set "API_KEY=!PROVIDER_APIKEY!"
    echo [OK] API Key loaded from cc-config.json
    goto :CheckApiKey_End
)

:: Step 2: Check environment variable
:: Use CALL to dynamically expand the environment variable name
:: First call expands %ENV_VAR% to the variable name, second call expands the actual variable
call set "API_KEY_TEMP=%%%ENV_VAR%%%"
if defined API_KEY_TEMP (
    if not "!API_KEY_TEMP!"=="" (
        echo [OK] Found environment variable: !ENV_VAR!
        set "API_KEY=!API_KEY_TEMP!"
        set "API_KEY_TEMP="
        goto :CheckApiKey_End
    )
)
set "API_KEY_TEMP="

:: Step 3: Prompt user
echo [WARN] API Key not found in cc-config.json or environment variable
echo.
echo Please enter your API Key for !PROVIDER_NAME!:
set /p "API_KEY=> "

if "!API_KEY!"=="" (
    echo [ERROR] API Key cannot be empty
    set "API_KEY="
    goto :CheckApiKey_End
)

echo [OK] API Key entered manually

:CheckApiKey_End
goto :eof

:: ============================================
:: Launch Claude Code
:: ============================================
:LaunchSetup
echo.
echo [3/3] Configuration Summary:
echo.
echo ============================================
echo              Configuration Summary
echo ============================================
echo  Provider:  !PROVIDER_NAME!
echo  API URL:   !BASE_URL!
echo  Model:     !MODEL_NAME!
echo  Model ID:  !MODEL!
echo ============================================
echo.

:: Set environment variables
set ANTHROPIC_BASE_URL=!BASE_URL!
set ANTHROPIC_MODEL=!MODEL!
set ANTHROPIC_SMALL_FAST_MODEL=!FAST_MODEL!
set CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1
set CLAUDE_CODE_SKIP_UPDATE_CHECK=1

if "!AUTH_TYPE!"=="bearer" (
    set ANTHROPIC_AUTH_TOKEN=!API_KEY!
    set ANTHROPIC_API_KEY=
) else (
    set ANTHROPIC_API_KEY=!API_KEY!
    set ANTHROPIC_AUTH_TOKEN=
)

echo.
echo [+] Starting Claude Code...
echo.

claude

goto :eof
