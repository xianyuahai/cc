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

set "CLAUDE_DIR=%USERPROFILE%\.claude"
if not exist "!CLAUDE_DIR!" (
    echo [+] Creating .claude directory: !CLAUDE_DIR!
    mkdir "!CLAUDE_DIR!" >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] Failed to create .claude directory
        pause
        exit /b 1
    )
) else (
    echo [OK] .claude directory exists: !CLAUDE_DIR!
)

echo [+] Copying cc.bat to !BIN_DIR!...
copy "%~dp0cc.bat" "!BIN_DIR!\cc.bat" >nul
if errorlevel 1 (
    echo [ERROR] Failed to copy cc.bat
    pause
    exit /b 1
)
echo [OK] cc.bat copied successfully

set "SRC_CONFIG=%~dp0cc-config.json"
set "SRC_DEMO=%~dp0demo-cc-config.json"
if exist "!SRC_CONFIG!" (
    echo [+] Copying cc-config.json to !CLAUDE_DIR!...
    copy "!SRC_CONFIG!" "!CLAUDE_DIR!\cc-config.json" >nul
    if errorlevel 1 (
        echo [ERROR] Failed to copy cc-config.json
        pause
        exit /b 1
    )
    echo [OK] cc-config.json copied successfully
) else if exist "!SRC_DEMO!" (
    echo [INFO] cc-config.json not found, using demo-cc-config.json
    copy "!SRC_DEMO!" "!CLAUDE_DIR!\cc-config.json" >nul
    if errorlevel 1 (
        echo [ERROR] Failed to copy demo-cc-config.json
        pause
        exit /b 1
    )
    echo [OK] demo-cc-config.json copied as cc-config.json
) else (
    echo [WARN] No cc-config.json or demo-cc-config.json found
    echo [INFO] You can create %USERPROFILE%\.claude\cc-config.json manually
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
echo ============================================
echo          Installation Complete!
echo ============================================
echo.
echo Config location: !CLAUDE_DIR!\cc-config.json
echo Run 'cc' from any terminal after restart.
echo.
pause

endlocal
exit /b 0
