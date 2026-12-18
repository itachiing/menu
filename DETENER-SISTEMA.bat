@echo off
title Detener - Asados al Carbon
cd /d "%~dp0"

echo ====================================================
echo   DETENIENDO SOFTWARE ASADOS AL CARBON (puerto 8085)
echo ====================================================
echo.

powershell -NoProfile -Command "$conns = Get-NetTCPConnection -LocalPort 8085 -State Listen -ErrorAction SilentlyContinue; if (-not $conns) { Write-Host '   El servidor no estaba ejecutandose.'; exit 0 }; $pids = $conns | Select-Object -ExpandProperty OwningProcess -Unique; foreach ($p in $pids) { Stop-Process -Id $p -Force -ErrorAction SilentlyContinue; Write-Host \"   Servidor detenido (PID $p).\" }"

echo.
exit /b 0