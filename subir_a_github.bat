@echo off
title Subir AgroSim a GitHub
echo ========================================================
echo             SUBIENDO CAMBIOS A GITHUB
echo ========================================================
echo.

cd /d "%~dp0"

echo Verificando estado de Git...
git status

echo.
echo Enviando cambios a https://github.com/AsafavgtzN222/AgroSim.git ...
git push origin main

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================================
    echo  Subida completada con exito a GitHub!
    echo ========================================================
) else (
    echo.
    echo [ERROR] No se pudo subir. Si te pide credenciales, ingresa tu cuenta de GitHub o un Token de Acceso Personal (PAT).
)

echo.
pause
