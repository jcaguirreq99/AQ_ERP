@echo off
REM =====================================================================
REM  AQ ERP · Reconocimiento World Office · LANZADOR
REM  Ejecuta el orquestador de PowerShell saltando la ExecutionPolicy
REM  (solo para este proceso; no cambia la configuracion del equipo).
REM
REM  Ejemplos:
REM    ejecutar-recon.bat
REM        -> descubrimiento a nivel de servidor (version + lista de BDs)
REM
REM    ejecutar-recon.bat -Database NombreBaseWO
REM        -> descubrimiento completo de esa base (tablas, columnas, FKs)
REM
REM    ejecutar-recon.bat -Database NombreBaseWO -User sa -Password ****
REM        -> igual, con autenticacion SQL
REM
REM  Todo es SOLO LECTURA. Los resultados quedan en C:\AQ_WO_Extract
REM =====================================================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Run-WORecon.ps1" %*
pause
