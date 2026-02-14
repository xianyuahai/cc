@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

echo.
echo ============================================
echo             Uninstall Claude Code Launcher
echo ============================================
echo.

set "BIN_DIR=%USERPROFILE%\.local\bin"
set "CC_BAT=!BIN_DIR!\cc.bat"
if exist "!CC_BAT!" (
    echo [+] Removing cc.bat...
    del "!CC_BAT!" >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] Failed to remove cc.bat
    ) else (
        echo [OK] cc.bat removed
    )
) else (
    echo [INFO] cc.bat not found: !CC_BAT!
)

set "CONFIG_DIR=%USERPROFILE%\.config\cc"
set "CONFIG_JSON=!CONFIG_DIR!\cc-config.json"
if exist "!CONFIG_JSON!" (
    echo.
    set "DEL_CFG="
    set /p DEL_CFG="Delete config file !CONFIG_JSON!? (y/N): "
    if /i "!DEL_CFG!"=="y" (
        echo [+] Removing cc-config.json...
        del "!CONFIG_JSON!" >nul 2>&1
        if errorlevel 1 (
            echo [ERROR] Failed to remove cc-config.json
        ) else (
            echo [OK] cc-config.json removed
        )
    ) else (
        echo [INFO] Kept config file: !CONFIG_JSON!
    )
) else (
    echo [INFO] cc-config.json not found: !CONFIG_JSON!
)

set "KEYS_JSON=!CONFIG_DIR!\cc-keys.json"
if exist "!KEYS_JSON!" (
    echo.
    set "DEL_KEYS="
    set /p DEL_KEYS="Delete keys file !KEYS_JSON!? (y/N): "
    if /i "!DEL_KEYS!"=="y" (
        echo [+] Removing cc-keys.json...
        del "!KEYS_JSON!" >nul 2>&1
        if errorlevel 1 (
            echo [ERROR] Failed to remove cc-keys.json
        ) else (
            echo [OK] cc-keys.json removed
        )
    ) else (
        echo [INFO] Kept keys file: !KEYS_JSON!
    )
) else (
    echo [INFO] cc-keys.json not found: !KEYS_JSON!
)

echo.
set "DEL_PATH="
set /p DEL_PATH="Remove !BIN_DIR! from user PATH? (y/N): "
if /i "!DEL_PATH!"=="y" (
    echo [+] Removing !BIN_DIR! from PATH...
    powershell -NoProfile -Command "$path=[Environment]::GetEnvironmentVariable('Path','User');$new=($path -split ';' | Where-Object { $_ -ne '%USERPROFILE%\.local\bin' }) -join ';';[Environment]::SetEnvironmentVariable('Path',$new,'User')" >nul
    if errorlevel 1 (
        echo [WARN] Failed to update PATH automatically
        echo [INFO] Remove !BIN_DIR! from PATH manually if needed
    ) else (
        echo [OK] PATH updated
        echo [INFO] Restart your terminal for PATH changes to take effect
    )
) else (
    echo [INFO] Kept PATH unchanged
)

echo.
echo ============================================
echo         Uninstallation Complete!
echo ============================================
echo.
pause
endlocal
exit /b 0
