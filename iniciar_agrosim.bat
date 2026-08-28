@echo off
title AgroSim - Simulador Agricola
echo ========================================================
echo                 INICIANDO AGROSIM
echo ========================================================
echo.

cd /d "%~dp0"

:: Asegurar que Python y Flutter esten en el PATH de la sesion
set "PATH=C:\Users\asafa\flutter\bin;%LOCALAPPDATA%\Programs\Python\Python312;%PATH%"

echo Verificando dependencias de Python...
python -c "import flask, flask_cors, numpy, scipy" >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo Instalando librerias faltantes...
    pip install -r backend\requirements.txt
)

echo.
echo Iniciando servidor Flask y abriendo la interfaz en el navegador...
echo Presiona Ctrl+C en esta ventana para detener el servidor.
echo.

python backend\motor.py

pause
