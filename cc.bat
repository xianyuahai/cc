@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

title Claude Code Launcher

echo.
echo ============================================
echo      Claude Code Universal Launcher v3.0
echo ============================================
echo.

:: Config and keys directory
set "CONFIG_DIR=%USERPROFILE%\.config\cc"

:: Find config file
set "CC_CONFIG_FILE=%CONFIG_DIR%\cc-config.json"
if not exist "%CC_CONFIG_FILE%" (
    echo [ERROR] Configuration file not found: %CC_CONFIG_FILE%
    echo Please run install.bat to install the configuration
    pause
    exit /b 1
)

:: Keys file location
set "KEYS_FILE=%CONFIG_DIR%\cc-keys.json"

:: Load configuration from JSON
call :LoadConfig
if errorlevel 1 (
    echo [ERROR] Failed to load configuration
    pause
    exit /b 1
)

:: Show provider selection menu (or use CC_PROVIDER for non-interactive)
if defined CC_PROVIDER (
    set "PROVIDER_CHOICE=%CC_PROVIDER%"
) else (
    call :ShowProviderMenu
    if errorlevel 1 (
        exit /b 0
    )
)

:: Load selected provider data
call :SelectProvider %PROVIDER_CHOICE%
if errorlevel 1 (
    echo [ERROR] Failed to select provider
    pause
    exit /b 1
)

:: Check API key (loop until valid in interactive mode)
:Main_CheckKeyLoop
call :CheckApiKey
if "!API_KEY!"=="" (
    if defined CC_PROVIDER (
        echo [ERROR] API Key is required
        pause
        exit /b 1
    )
    :: Interactive mode: return to provider selection
    call :ShowProviderMenu
    if errorlevel 1 exit /b 0
    call :SelectProvider !PROVIDER_CHOICE!
    goto :Main_CheckKeyLoop
)

:: Show model selection menu (or use CC_MODEL for non-interactive)
if defined CC_MODEL (
    set "MODEL_CHOICE=%CC_MODEL%"
    call :SelectModel
    if errorlevel 1 (
        echo [ERROR] Failed to select model
        pause
        exit /b 1
    )
) else (
    call :ShowModelMenu
    if errorlevel 1 (
        exit /b 0
    )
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
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop';$p='%CC_CONFIG_FILE%';$j=Get-Content -LiteralPath $p -Raw -Encoding UTF8|ConvertFrom-Json;$o=@();$dqS=[string][char]34;function esc($v){if($null -eq $v){''}else{([string]$v).Replace($dqS,$dqS+$dqS)}};$o+=('SET '+$dqS+'PROVIDER_COUNT='+$j.providers.Count+$dqS);for($i=0;$i -lt $j.providers.Count;$i++){$pr=$j.providers[$i];$x=$i+1;$o+=('SET '+$dqS+'PROVIDER_NAME_'+$x+'='+(esc $pr.name)+$dqS);$o+=('SET '+$dqS+'PROVIDER_DESC_'+$x+'='+(esc $pr.description)+$dqS);$o+=('SET '+$dqS+'PROVIDER_BASEURL_'+$x+'='+(esc $pr.baseUrl)+$dqS);$o+=('SET '+$dqS+'PROVIDER_AUTHTYPE_'+$x+'='+(esc $pr.authType)+$dqS);$o+=('SET '+$dqS+'PROVIDER_ENVVAR_'+$x+'='+(esc $pr.authTokenEnv)+$dqS);$o+=('SET '+$dqS+'PROVIDER_MODELCOUNT_'+$x+'='+$pr.models.Count+$dqS);for($m=0;$m -lt $pr.models.Count;$m++){$md=$pr.models[$m];$y=$m+1;$o+=('SET '+$dqS+'MODEL_NAME_'+$x+'_'+$y+'='+(esc $md.name)+$dqS);$o+=('SET '+$dqS+'MODEL_ID_'+$x+'_'+$y+'='+(esc $md.model)+$dqS);$o+=('SET '+$dqS+'MODEL_FAST_'+$x+'_'+$y+'='+(esc $md.fastModel)+$dqS);$o+=('SET '+$dqS+'MODEL_DESC_'+$x+'_'+$y+'='+(esc $md.description)+$dqS)}}$o|Out-File -LiteralPath '%TEMP_CONFIG%' -Encoding UTF8" >nul 2>&1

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
if /i "!CC_KEEP_TEMP!"=="1" (
    echo [DIAG] Temp config kept: !TEMP_CONFIG!
) else (
    del "%TEMP_CONFIG%"
)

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

if not defined PROVIDER_NAME (
    echo [ERROR] Provider data not found for index !SELECTED_IDX!
    exit /b 1
)

if "!PROVIDER_NAME!"=="" (
    echo [ERROR] Provider name is empty for index !SELECTED_IDX!
    exit /b 1
)

:: Normalize BASE_URL (trim trailing "/" and optional trailing "/v1")
if "!BASE_URL:~-1!"=="/" set "BASE_URL=!BASE_URL:~0,-1!"
if /i "!BASE_URL:~-3!"=="/v1" set "BASE_URL=!BASE_URL:~0,-3!"
if "!BASE_URL:~-1!"=="/" set "BASE_URL=!BASE_URL:~0,-1!"

:: Normalize AUTH_TYPE and validate
if /i "!AUTH_TYPE!"=="bearer" (
    set "AUTH_TYPE=bearer"
) else if /i "!AUTH_TYPE!"=="api_key" (
    set "AUTH_TYPE=api_key"
) else (
    echo [ERROR] Invalid authType for !PROVIDER_NAME!: "!AUTH_TYPE!" ^(expected "bearer" or "api_key"^)
    exit /b 1
)

:: Reset API_KEY when switching providers
set "API_KEY="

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
    :: Check API key, loop until valid
    :ShowModelMenu_CheckKeyLoop
    call :CheckApiKey
    if "!API_KEY!"=="" (
        echo [WARN] Returning to provider selection...
        call :ShowProviderMenu
        if errorlevel 1 exit /b 1
        call :SelectProvider !PROVIDER_CHOICE!
        goto :ShowModelMenu_CheckKeyLoop
    )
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
:: Select model non-interactively (CC_MODEL)
:: ============================================
:SelectModel
set /a max_model=!MODEL_COUNT!
if not defined MODEL_CHOICE exit /b 1
if "!MODEL_CHOICE!"=="" exit /b 1
if "!MODEL_CHOICE!"=="0" exit /b 1

set "VALID_MODEL="
for /L %%j in (1,1,!max_model!) do (
    if "!MODEL_CHOICE!"=="%%j" set "VALID_MODEL=1"
)
if not defined VALID_MODEL exit /b 1

set "MODEL=!MODEL_ID_%PROVIDER_CHOICE%_%MODEL_CHOICE%!"
set "FAST_MODEL=!MODEL_FAST_%PROVIDER_CHOICE%_%MODEL_CHOICE%!"
set "MODEL_NAME=!MODEL_NAME_%PROVIDER_CHOICE%_%MODEL_CHOICE%!"
if not defined MODEL exit /b 1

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

:: Step 1: Read from keys file
if exist "%KEYS_FILE%" (
    for /f "delims=" %%k in ('powershell -NoProfile -Command "$j=Get-Content -LiteralPath '%KEYS_FILE%' -Raw -Encoding UTF8|ConvertFrom-Json; $v=$j.'%ENV_VAR%'; if($v) { Write-Output $v }" 2^>nul') do (
        set "API_KEY=%%k"
    )
    if defined API_KEY (
        if not "!API_KEY!"=="" (
            echo [OK] API Key loaded from keys file
            goto :CheckApiKey_End
        )
    )
)

:: Step 2: Check environment variable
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

:: Step 3: Prompt user and save to keys file
echo [WARN] API Key not found in keys file or environment variable
echo.
echo Please enter your API Key for !PROVIDER_NAME! (!ENV_VAR!):

:: Use PowerShell to read input with asterisk masking (like Linux stty -echo)
set "API_KEY="
set "TEMP_INPUT_FILE=%TEMP%\cc_input_%RANDOM%.txt"
powershell -NoProfile -Command "$p = Read-Host -AsSecureString; $b = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($p); $v = [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($b); [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b); Out-File -LiteralPath '%TEMP_INPUT_FILE%' -Encoding UTF8 -InputObject $v" 2>nul
if exist "%TEMP_INPUT_FILE%" (
    set /p API_KEY=<"%TEMP_INPUT_FILE%"
    del "%TEMP_INPUT_FILE%" 2>nul
)

if "!API_KEY!"=="" (
    echo.
    echo [WARN] API Key was empty
    set "API_KEY="
    goto :CheckApiKey_End
)

:: Strip surrounding quotes if user pasted them
:: Use PowerShell to handle this safely
set "TEMP_STRIP_FILE=%TEMP%\cc_strip_%RANDOM%.txt"
powershell -NoProfile -Command "$k='!API_KEY!'; if($k.Length -ge 2 -and $k[0] -eq '\"' -and $k[-1] -eq '\"') { $k = $k.Substring(1, $k.Length - 2) }; [System.IO.File]::WriteAllText('%TEMP_STRIP_FILE%', $k)" 2>nul
if exist "%TEMP_STRIP_FILE%" (
    set /p API_KEY=<"%TEMP_STRIP_FILE%"
    del "%TEMP_STRIP_FILE%" 2>nul
)

:: Save to keys file
call :SaveKeyToFile
echo [OK] API Key saved to keys file

:CheckApiKey_End
goto :eof

:: ============================================
:: Save API key to keys file
:: ============================================
:SaveKeyToFile
:: Create keys file if not exists
if not exist "%KEYS_FILE%" (
    mkdir "%CONFIG_DIR%" 2>nul
    echo {} > "%KEYS_FILE%"
    attrib +H "%KEYS_FILE%" 2>nul
)

:: Update keys file using PowerShell
powershell -NoProfile -Command "$f='%KEYS_FILE%'; $j=Get-Content -LiteralPath $f -Raw -Encoding UTF8|ConvertFrom-Json; $j.'%ENV_VAR%'='!API_KEY!'; ConvertTo-Json $j -Depth 10 | Set-Content -LiteralPath $f -Encoding UTF8" >nul 2>&1
attrib +H "%KEYS_FILE%" 2>nul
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
set "ANTHROPIC_BASE_URL=!BASE_URL!"
set "ANTHROPIC_MODEL=!MODEL!"
set "ANTHROPIC_SMALL_FAST_MODEL=!FAST_MODEL!"
set "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1"
set "CLAUDE_CODE_SKIP_UPDATE_CHECK=1"

if "!AUTH_TYPE!"=="bearer" (
    set "ANTHROPIC_AUTH_TOKEN=!API_KEY!"
    set "ANTHROPIC_API_KEY="
) else (
    set "ANTHROPIC_API_KEY=!API_KEY!"
    set "ANTHROPIC_AUTH_TOKEN="
)

if /i "!CC_DIAG!"=="1" (
    call :CalcApiKeyDiag
    echo.
    echo [DIAG] AUTH_TYPE: !AUTH_TYPE!
    echo [DIAG] ANTHROPIC_BASE_URL: !ANTHROPIC_BASE_URL!
    echo [DIAG] ANTHROPIC_MODEL: !ANTHROPIC_MODEL!
    echo [DIAG] ANTHROPIC_SMALL_FAST_MODEL: !ANTHROPIC_SMALL_FAST_MODEL!
    if "!AUTH_TYPE!"=="bearer" (
        echo [DIAG] ANTHROPIC_AUTH_TOKEN: !API_KEY_MASKED! ^(len=!API_KEY_LEN!^)
        echo [DIAG] ANTHROPIC_API_KEY: ^(empty^)
    ) else (
        echo [DIAG] ANTHROPIC_API_KEY: !API_KEY_MASKED! ^(len=!API_KEY_LEN!^)
        echo [DIAG] ANTHROPIC_AUTH_TOKEN: ^(empty^)
    )
    echo [DIAG] Set CC_DIAG=0 to skip this output.
)

echo.
echo [+] Starting Claude Code...
echo.

:: Check if claude command exists
where claude >nul 2>&1
if errorlevel 1 (
    echo [ERROR] 'claude' command not found.
    echo Please install Claude Code CLI first:
    echo   npm install -g @anthropic-ai/claude-code
    pause
    exit /b 1
)

claude

goto :eof

:CalcApiKeyDiag
set "API_KEY_LEN=0"
set "API_KEY_MASKED="
if not defined API_KEY goto :eof
set "API_KEY_LEN_TMP=!API_KEY!"
:CalcApiKeyDiag_Loop
if defined API_KEY_LEN_TMP (
    set "API_KEY_LEN_TMP=!API_KEY_LEN_TMP:~1!"
    set /a API_KEY_LEN+=1
    goto :CalcApiKeyDiag_Loop
)
if !API_KEY_LEN! GEQ 8 (
    set "API_KEY_MASKED=!API_KEY:~0,4!****!API_KEY:~-4!"
) else (
    set "API_KEY_MASKED=****"
)
goto :eof

:: ============================================
:: Get string length
:: Usage: call :GetStrLen "string" RESULT_VAR
:: ============================================
:GetStrLen
setlocal
set "STR=%~1"
set "LEN=0"
set "TMP=%STR%"
:GetStrLen_Loop
if defined TMP (
    set "TMP=%TMP:~1%"
    set /a LEN+=1
    goto :GetStrLen_Loop
)
endlocal & set "%~2=%LEN%"
goto :eof
