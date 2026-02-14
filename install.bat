@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

echo.
echo ============================================
echo              Install Claude Code Launcher
echo ============================================
echo.

set "BIN_DIR=%USERPROFILE%\.local\bin"
if not exist "!BIN_DIR!" (
    echo [+] Creating bin directory: !BIN_DIR!
    mkdir "!BIN_DIR!" >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] Failed to create bin directory
        pause
        exit /b 1
    )
) else (
    echo [OK] bin directory exists: !BIN_DIR!
)

set "CONFIG_DIR=%USERPROFILE%\.config\cc"
if not exist "!CONFIG_DIR!" (
    echo [+] Creating config directory: !CONFIG_DIR!
    mkdir "!CONFIG_DIR!" >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] Failed to create config directory
        pause
        exit /b 1
    )
) else (
    echo [OK] Config directory exists: !CONFIG_DIR!
)

echo [+] Copying cc.bat to !BIN_DIR!...
copy "%~dp0cc.bat" "!BIN_DIR!\cc.bat" >nul
if errorlevel 1 (
    echo [ERROR] Failed to copy cc.bat
    pause
    exit /b 1
)
echo [OK] cc.bat copied successfully

set "SRC_DEMO=%~dp0demo-cc-config.json"
set "DEST_CONFIG=!CONFIG_DIR!\cc-config.json"

if not exist "!SRC_DEMO!" (
    echo [ERROR] demo-cc-config.json not found in %~dp0
    pause
    exit /b 1
)

set "OVERWRITE_CONFIG=1"
if exist "!DEST_CONFIG!" (
    echo.
    set "REPLACE_CFG="
    set /p REPLACE_CFG="Config already exists at !DEST_CONFIG!. Replace it? (y/N): "
    if /i not "!REPLACE_CFG!"=="y" set "OVERWRITE_CONFIG="
)

if defined OVERWRITE_CONFIG (
    echo [+] Copying config to !DEST_CONFIG!...
    copy "!SRC_DEMO!" "!DEST_CONFIG!" >nul
    if errorlevel 1 (
        echo [ERROR] Failed to copy config
        pause
        exit /b 1
    )
    echo [OK] Config installed: !DEST_CONFIG!
) else (
    echo [INFO] Kept existing config: !DEST_CONFIG!
)

set "SRC_KEYS_DEMO=%~dp0demo-cc-keys.json"
set "DEST_KEYS=!CONFIG_DIR!\cc-keys.json"
if exist "!SRC_KEYS_DEMO!" (
    if not exist "!DEST_KEYS!" (
        echo.
        echo [+] Creating keys file from template...
        copy "!SRC_KEYS_DEMO!" "!DEST_KEYS!" >nul
        if errorlevel 1 (
            echo [WARN] Failed to create keys file
        ) else (
            echo [OK] Keys file created: !DEST_KEYS!
            echo [INFO] Edit this file to add your API keys
        )
    ) else (
        echo [OK] Keys file already exists: !DEST_KEYS!
    )
)

echo.
echo [+] Checking PATH...

set "IN_PATH="
for /f "delims=" %%a in ('powershell -NoProfile -Command "[Environment]::GetEnvironmentVariable('Path','User') -split ';' | Where-Object { $_ -eq '%USERPROFILE%\.local\bin' }"') do set "IN_PATH=1"
if not defined IN_PATH (
    echo [INFO] Adding !BIN_DIR! to PATH...
    powershell -NoProfile -Command "[Environment]::SetEnvironmentVariable('Path',[Environment]::GetEnvironmentVariable('Path','User') + ';%USERPROFILE%\.local\bin','User')" >nul
    if errorlevel 1 (
        echo [WARN] Failed to add to PATH automatically
        echo [INFO] Please add !BIN_DIR! to PATH manually
    ) else (
        echo [OK] Added to PATH
        echo [INFO] Restart your terminal for PATH changes to take effect
    )
) else (
    echo [OK] !BIN_DIR! already in PATH
)

echo.
echo [+] Checking dependencies...

:: Check if Python is installed
where python >nul 2>&1
if errorlevel 1 (
    where python3 >nul 2>&1
    if errorlevel 1 (
        echo [WARN] Python is not installed
        echo [INFO] PowerShell requires Python for JSON parsing in cc.bat
    ) else (
        echo [OK] Python3 is installed
    )
) else (
    echo [OK] Python is installed
)

:: Check if claude is installed
where claude >nul 2>&1
if errorlevel 1 (
    echo [WARN] Claude Code CLI is not installed
    echo [INFO] Please install it with: npm install -g @anthropic-ai/claude-code
) else (
    echo [OK] Claude Code CLI is installed
)

echo.
echo ============================================
echo          Installation Complete!
echo ============================================
echo.
echo Config location: !CONFIG_DIR!\cc-config.json
echo Keys location: !CONFIG_DIR!\cc-keys.json
echo Run 'cc' from any terminal after restart.
echo.

:: Offer to edit keys file
if exist "!DEST_KEYS!" (
    set "EDIT_NOW="
    set /p EDIT_NOW="Would you like to edit the keys file now? (y/N): "
    if /i "!EDIT_NOW!"=="y" (
        notepad "!DEST_KEYS!" 2>nul || (
            echo [WARN] Failed to open editor. Please edit !DEST_KEYS! manually
        )
    )
)

echo.
pause

endlocal
exit /b 0
