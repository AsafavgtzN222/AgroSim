@echo off
title AgroSim - Iniciar con Docker
echo ========================================================
echo            INICIANDO AGROSIM EN DOCKER
echo ========================================================
echo.

cd /d "%~dp0"

echo Verificando si Docker esta corriendo...
docker info >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Docker no esta en ejecucion o aun se esta iniciando.
    echo Asegurate de abrir Docker Desktop y que el motor este activo.
    echo.
    pause
    exit /b %ERRORLEVEL%
)

echo Construyendo e iniciando el contenedor AgroSim...
docker compose up -d --build

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================================
    echo  AgroSim se esta ejecutando exitosamente en Docker!
    echo  Accede desde tu navegador en: http://localhost:5000
    echo ========================================================
    start http://localhost:5000
) else (
    echo.
    echo [ERROR] Ocurrio un problema al levantar el contenedor.
)

echo.
pause
