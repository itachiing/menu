@echo off
title Configurar Inicio Automatico - Asados al Carbon
cd /d "%~dp0"

echo ====================================================
echo   CONFIGURAR SOFTWARE EN INICIO AUTOMATICO DE WINDOWS
echo ====================================================
echo.
echo Esto configurara el sistema para que:
echo  1. Arranque automaticamente y en segundo plano al encender Windows
echo     (sin necesidad de abrir el codigo ni ejecutar comandos).
echo  2. Cree un acceso directo "Asados al Carbon" en tu Escritorio.
echo  3. Habilite el puerto 8085 en el Firewall de Windows para que
echo     los celulares puedan entrar por WiFi al QR y al panel admin.
echo.

set "CARPETA_INICIO=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup"
set "LANZADOR_VBS=%CARPETA_INICIO%\Iniciar Asados al Carbon.vbs"
set "BAT_ANTIGUO=%CARPETA_INICIO%\INICIAR-SISTEMA.bat"

if not exist "%CARPETA_INICIO%" (
    echo No se encontro la carpeta de inicio de Windows.
    pause
    exit /b 1
)

if exist "%BAT_ANTIGUO%" del /f /q "%BAT_ANTIGUO%" >nul 2>&1

(
    echo Set fso = CreateObject^("Scripting.FileSystemObject"^)
    echo Set shell = CreateObject^("WScript.Shell"^)
    echo shell.CurrentDirectory = "%cd%"
    echo shell.Run """%cd%\INICIAR-SISTEMA.bat"" --silencioso", 0, False
) > "%LANZADOR_VBS%"

echo [OK] Arranque automatico instalado en:
echo      %LANZADOR_VBS%

set "APP_DIR=%cd%"
powershell -NoProfile -Command "$desk = [Environment]::GetFolderPath('Desktop'); if (Test-Path $desk) { $ws = New-Object -ComObject WScript.Shell; $sc = $ws.CreateShortcut((Join-Path $desk 'Asados al Carbon.lnk')); $sc.TargetPath = (Join-Path $env:APP_DIR 'INICIAR-SISTEMA.bat'); $sc.WorkingDirectory = $env:APP_DIR; $sc.Description = 'Iniciar y abrir Asados al Carbon'; $sc.Save(); Write-Host '[OK] Acceso directo creado en el Escritorio.' }"

powershell -NoProfile -Command "$rule = Get-NetFirewallRule -DisplayName 'Asados al Carbon (Puerto 8085)' -ErrorAction SilentlyContinue; if (-not $rule) { try { New-NetFirewallRule -DisplayName 'Asados al Carbon (Puerto 8085)' -Direction Inbound -Protocol TCP -LocalPort 8085 -Action Allow -ErrorAction Stop | Out-Null; Write-Host '[OK] Regla de Firewall creada para puerto 8085.' } catch { Write-Host '[AVISO] Para abrir el puerto 8085 en la red WiFi, ejecuta este archivo como Administrador.' } } else { Write-Host '[OK] Regla de Firewall para puerto 8085 ya existe.' }"

echo.
echo Listo. Para iniciarlo ahora mismo haz doble clic en INICIAR-SISTEMA.bat.
pause