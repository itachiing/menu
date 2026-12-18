@echo off
title Actualizar Ejecutable - Asados al Carbon
cd /d "%~dp0"

echo ====================================================
echo   ACTUALIZANDO SOFTWARE ASADOS AL CARBON
echo ====================================================
echo.

echo [1/3] Deteniendo servidor actual si esta activo...
powershell -NoProfile -Command "$conns = Get-NetTCPConnection -LocalPort 8085 -State Listen -ErrorAction SilentlyContinue; if ($conns) { $conns | Select-Object -ExpandProperty OwningProcess -Unique | ForEach-Object { Stop-Process -Id $_ -Force -ErrorAction SilentlyContinue } }"
powershell -NoProfile -Command "Start-Sleep -Seconds 2" >nul 2>&1

echo [2/3] Compilando nuevo ejecutable (asados-al-carbon.jar)...
call .\gradlew.bat bootJar
if errorlevel 1 (
    echo ERROR al compilar el ejecutable.
    pause
    exit /b 1
)

echo [3/3] Reiniciando software en segundo plano...
call "%~dp0INICIAR-SISTEMA.bat"