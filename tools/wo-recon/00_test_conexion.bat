@echo off
REM =====================================================================
REM  AQ ERP · Reconocimiento World Office · PASO 1 · PRUEBA DE CONEXION
REM  SOLO LECTURA. Este script unicamente hace SELECT @@VERSION.
REM
REM  Corre esto PRIMERO en el PC del servidor y pasale el resultado a JC.
REM
REM  1) Doble clic (usa autenticacion de Windows), o
REM  2) desde CMD:  00_test_conexion.bat
REM     con credenciales SQL: 00_test_conexion.bat <usuario> <clave>
REM =====================================================================
setlocal
set SERVER=localhost\WORLDOFFICE

echo.
echo === Probando conexion a %SERVER% ===
echo.

if "%~1"=="" (
    echo [Modo] Autenticacion de Windows -E
    sqlcmd -S %SERVER% -E -b -Q "SELECT @@VERSION;"
) else (
    echo [Modo] Autenticacion SQL, usuario: %~1
    sqlcmd -S %SERVER% -U "%~1" -P "%~2" -b -Q "SELECT @@VERSION;"
)

echo.
if errorlevel 1 (
    echo *** FALLO la conexion. Copia el error de arriba y pasaselo a JC. ***
    echo     Si dice "sqlcmd no se reconoce", falta instalar las
    echo     "SQL Server Command Line Utilities" o usar SSMS.
) else (
    echo *** OK: conexion exitosa. Copia la version de arriba y pasasela a JC. ***
)
echo.
pause
endlocal
