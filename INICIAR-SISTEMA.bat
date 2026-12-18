@echo off
title Asados al Carbon - Software de Menu y Pedidos
cd /d "%~dp0"

set "MODO_SILENCIOSO=0"
if /i "%~1"=="--silencioso" set "MODO_SILENCIOSO=1"

if "%MODO_SILENCIOSO%"=="0" (
    echo ====================================================
    echo   ASADOS AL CARBON - SISTEMA DE MENU Y PEDIDOS
    echo   Iniciando software en segundo plano...
    echo ====================================================
    echo.
)

if not exist "logs" mkdir "logs"

:: 1. Verificar e iniciar MariaDB (puerto 3306)
if "%MODO_SILENCIOSO%"=="0" echo [1/4] Verificando base de datos ^(puerto 3306^)...
powershell -NoProfile -Command "try { $c = New-Object Net.Sockets.TcpClient('127.0.0.1', 3306); $c.Close(); exit 0 } catch { exit 1 }" >nul 2>&1
if errorlevel 1 (
    if exist "C:\xampp\mysql\bin\mysqld.exe" (
        if "%MODO_SILENCIOSO%"=="0" echo    Iniciando MariaDB de XAMPP en segundo plano...
        powershell -NoProfile -Command "Start-Process -FilePath 'C:\xampp\mysql\bin\mysqld.exe' -ArgumentList '--defaults-file=C:\xampp\mysql\bin\my.ini' -WindowStyle Hidden"
        powershell -NoProfile -Command "Start-Sleep -Seconds 6" >nul 2>&1
    )
    powershell -NoProfile -Command "try { $c = New-Object Net.Sockets.TcpClient('127.0.0.1', 3306); $c.Close(); exit 0 } catch { exit 1 }" >nul 2>&1
    if errorlevel 1 (
        if "%MODO_SILENCIOSO%"=="0" (
            echo    ERROR: No se pudo conectar a MariaDB/MySQL en el puerto 3306.
            echo    Abre XAMPP y activa MySQL, o inicia tu servicio de MySQL.
            pause
        )
        exit /b 1
    )
)
if "%MODO_SILENCIOSO%"=="0" echo    Base de datos activa.

:: 2. Verificar/crear base de datos y tablas si mysql.exe existe
if exist "C:\xampp\mysql\bin\mysql.exe" (
    if "%MODO_SILENCIOSO%"=="0" echo [2/4] Verificando base de datos menu_digital...
    "C:\xampp\mysql\bin\mysql.exe" -u root -e "CREATE DATABASE IF NOT EXISTS menu_digital CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" >nul 2>&1
    set "TABLAS_EXISTENTES="
    for /f "tokens=*" %%a in ('"C:\xampp\mysql\bin\mysql.exe" -u root -N -B menu_digital -e "SHOW TABLES;" 2^>nul') do set "TABLAS_EXISTENTES=%%a"
    if not defined TABLAS_EXISTENTES (
        if "%MODO_SILENCIOSO%"=="0" echo    Creando tablas y datos iniciales...
        "C:\xampp\mysql\bin\mysql.exe" -u root menu_digital < src\main\resources\schema.sql >nul 2>&1
    )
) else (
    if "%MODO_SILENCIOSO%"=="0" echo [2/4] Usando servidor MySQL/MariaDB activo en puerto 3306.
)

:: 3. Verificar ejecutable compilado (asados-al-carbon.jar)
set "APP_DIR=%cd%"
set "JAR_PATH=%cd%\build\libs\asados-al-carbon.jar"
if not exist "%JAR_PATH%" (
    if "%MODO_SILENCIOSO%"=="0" echo [3/4] Empaquetando software por primera vez...
    call .\gradlew.bat bootJar
    if errorlevel 1 (
        if "%MODO_SILENCIOSO%"=="0" (
            echo    ERROR: No se pudo compilar el ejecutable.
            pause
        )
        exit /b 1
    )
) else (
    if "%MODO_SILENCIOSO%"=="0" echo [3/4] Ejecutable listo: build\libs\asados-al-carbon.jar
)

:: 4. Iniciar servidor Java en segundo plano (sin dejar ventana abierta)
powershell -NoProfile -Command "try { $c = New-Object Net.Sockets.TcpClient('127.0.0.1', 8085); $c.Close(); exit 0 } catch { exit 1 }" >nul 2>&1
if not errorlevel 1 (
    if "%MODO_SILENCIOSO%"=="0" echo [4/4] El software ya estaba corriendo en el puerto 8085.
    goto :MOSTRAR_URLS
)

if "%MODO_SILENCIOSO%"=="0" echo [4/4] Arrancando software en segundo plano...
powershell -NoProfile -Command "Start-Process -FilePath 'java' -ArgumentList @('-jar', ([char]34 + $env:JAR_PATH + [char]34)) -WorkingDirectory $env:APP_DIR -WindowStyle Hidden -RedirectStandardOutput (Join-Path $env:APP_DIR 'logs\sistema.log') -RedirectStandardError (Join-Path $env:APP_DIR 'logs\sistema-error.log')"

:: Esperar hasta 25 segundos a que responda http://127.0.0.1:8085/login
set /a INTENTOS=0
:ESPERAR_PUERTO
powershell -NoProfile -Command "try { $r = Invoke-WebRequest -Uri 'http://127.0.0.1:8085/login' -UseBasicParsing -TimeoutSec 2; if ($r.StatusCode -eq 200) { exit 0 } } catch {}; exit 1" >nul 2>&1
if not errorlevel 1 goto :MOSTRAR_URLS
set /a INTENTOS+=1
if %INTENTOS% GEQ 25 (
    if "%MODO_SILENCIOSO%"=="0" (
        echo    El servidor esta tardando en iniciar. Revisa logs\sistema.log
        pause
    )
    exit /b 1
)
powershell -NoProfile -Command "Start-Sleep -Seconds 1" >nul 2>&1
goto :ESPERAR_PUERTO

:MOSTRAR_URLS
if "%MODO_SILENCIOSO%"=="1" exit /b 0

for /f "usebackq delims=" %%i in (`powershell -NoProfile -Command "(Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.InterfaceAlias -notmatch 'Loopback|vEthernet' -and $_.IPAddress -notmatch '^169\.254\.' -and $_.IPAddress -ne '127.0.0.1' } | Select-Object -First 1 -ExpandProperty IPAddress)"`) do set "IP_LOCAL=%%i"
if not defined IP_LOCAL set "IP_LOCAL=TU_IP_LOCAL"

echo.
echo ====================================================
echo   SOFTWARE INICIADO CORRECTAMENTE EN SEGUNDO PLANO
echo   Ya puedes cerrar esta ventana; el sistema sigue activo.
echo ====================================================
echo.
echo   En esta PC (Admin):     http://localhost:8085/login
echo   App movil Admin (WiFi): http://%IP_LOCAL%:8085/login
echo   Carta QR Clientes:      http://%IP_LOCAL%:8085/menu
echo.
echo   Para detenerlo usa:     DETENER-SISTEMA.bat
echo   Logs del sistema:       logs\sistema.log
echo ====================================================
echo.
start "" "http://localhost:8085/login"
exit /b 0