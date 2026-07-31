<#
=======================================================================
 AQ ERP · Reconocimiento de la base de World Office · SOLO LECTURA
=======================================================================
 Este script SOLO ejecuta consultas de lectura (SELECT / sys.* /
 INFORMATION_SCHEMA.*) que estan escritas aqui dentro. NO genera ni
 ejecuta INSERT / UPDATE / DELETE / DROP / ALTER / CREATE / TRUNCATE.
 Escribe unicamente archivos CSV/TXT en la carpeta local de salida.

 FASE 1 (descubrimiento) — no necesita saber nombres de tablas:
   .\Run-WORecon.ps1
       -> version del motor + lista de bases de datos
   .\Run-WORecon.ps1 -Database <BaseWO>
       -> tablas por filas, tablas clave, columnas de todas las tablas y
          llaves foraneas de esa base.

 FASE 2 (muestras) — despues de revisar la Fase 1 y decidir que tablas
 son las importantes, se llenan en un archivo de config (ver
 config.muestras.ejemplo.txt) y se corre:
   .\Run-WORecon.ps1 -Database <BaseWO> -SampleConfig .\config.muestras.txt

 Autenticacion: por defecto usa Windows (-E). Para SQL:  -User sa -Password ****
=======================================================================
#>
[CmdletBinding()]
param(
    [string] $Server       = 'localhost\WORLDOFFICE',
    [string] $Database      = '',
    [string] $User          = '',
    [string] $Password      = '',
    [string] $OutDir        = 'C:\AQ_WO_Extract',
    [string] $SampleConfig  = '',
    [int]    $SampleRows    = 200,
    [string] $Delimiter     = '|'
)

$ErrorActionPreference = 'Stop'
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$sqlDir    = Join-Path $scriptDir 'sql'

# --- Localizar sqlcmd ---------------------------------------------------
$sqlcmd = (Get-Command sqlcmd -ErrorAction SilentlyContinue)
if (-not $sqlcmd) {
    Write-Host "ERROR: no se encontro 'sqlcmd' en el PATH." -ForegroundColor Red
    Write-Host "Instala las 'SQL Server Command Line Utilities' o usa SSMS," -ForegroundColor Yellow
    Write-Host "o corre los archivos .sql de la carpeta 'sql' manualmente." -ForegroundColor Yellow
    exit 1
}
$SqlcmdExe = $sqlcmd.Source

# --- Carpeta de salida (con timestamp para no pisar corridas previas) ---
$stamp   = Get-Date -Format 'yyyyMMdd_HHmmss'
$runDir  = Join-Path $OutDir $stamp
New-Item -ItemType Directory -Force -Path $runDir | Out-Null

$useWin  = [string]::IsNullOrEmpty($User)
$log     = [System.Collections.Generic.List[string]]::new()
function Log([string]$m) { $line = "[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $m; Write-Host $line; $log.Add($line) }

Log "Servidor  : $Server"
Log ("Auth      : " + ($(if ($useWin) {'Windows (-E)'} else {"SQL (usuario $User)"})))
Log ("Base      : " + ($(if ($Database) {$Database} else {'(nivel servidor)'})))
Log "Salida    : $runDir"
Log "Delimiter : '$Delimiter'  (asi se separan las columnas en los CSV)"

# --- Argumentos base de autenticacion -----------------------------------
function Get-AuthArgs {
    if ($useWin) { return @('-E') }
    else         { return @('-U', $User, '-P', $Password) }
}

# --- Quita la linea-regla (----|----) que sqlcmd pone bajo los encabezados
function Clean-Ruler([string]$file) {
    if (-not (Test-Path $file)) { return }
    $lines = Get-Content -LiteralPath $file
    # la regla es una linea compuesta SOLO por guiones, el delimitador y espacios,
    # y que contiene al menos un guion.
    $clean = $lines | Where-Object { -not ($_ -match '^[\s\-' + [regex]::Escape($Delimiter) + ']*\-[\s\-' + [regex]::Escape($Delimiter) + ']*$') }
    Set-Content -LiteralPath $file -Value $clean -Encoding UTF8
}

# --- Ejecuta una consulta de LECTURA y guarda el resultado --------------
function Invoke-Read {
    param(
        [Parameter(Mandatory)] [string] $OutFile,
        [string] $Query,
        [string] $InputFile,
        [string] $Db
    )
    $a = @('-S', $Server) + (Get-AuthArgs)
    if ($Db) { $a += @('-d', $Db) }
    $a += @('-b', '-s', $Delimiter, '-W', '-o', $OutFile)
    if ($InputFile) { $a += @('-i', $InputFile) } else { $a += @('-Q', $Query) }

    & $SqlcmdExe @a
    if ($LASTEXITCODE -ne 0) {
        Log "  !! sqlcmd devolvio codigo $LASTEXITCODE (revisa $OutFile)"
        return $false
    }
    Clean-Ruler $OutFile
    $rows = 0
    if (Test-Path $OutFile) { $rows = [Math]::Max(0, ((Get-Content -LiteralPath $OutFile).Count - 1)) }
    Log ("  -> {0}  ({1} filas aprox.)" -f (Split-Path -Leaf $OutFile), $rows)
    return $true
}

Log "----------------------------------------------------------------"
Log "FASE 1 · Descubrimiento (SOLO LECTURA)"

# Nivel servidor: version + bases de datos
Invoke-Read -OutFile (Join-Path $runDir '00_version.txt') `
            -Query "SET NOCOUNT ON; SELECT @@VERSION AS version;" | Out-Null
Invoke-Read -OutFile (Join-Path $runDir '01_databases.csv') `
            -InputFile (Join-Path $sqlDir '01_databases.sql') | Out-Null

if ($Database) {
    Invoke-Read -Db $Database -OutFile (Join-Path $runDir '02_tablas_por_filas.csv') `
                -InputFile (Join-Path $sqlDir '02_tablas_por_filas.sql') | Out-Null
    Invoke-Read -Db $Database -OutFile (Join-Path $runDir '03_tablas_clave.csv') `
                -InputFile (Join-Path $sqlDir '03_buscar_tablas_clave.sql') | Out-Null
    Invoke-Read -Db $Database -OutFile (Join-Path $runDir '04_columnas_todas.csv') `
                -InputFile (Join-Path $sqlDir '04_columnas_todas.sql') | Out-Null
    Invoke-Read -Db $Database -OutFile (Join-Path $runDir '05_foreign_keys.csv') `
                -InputFile (Join-Path $sqlDir '05_foreign_keys.sql') | Out-Null
} else {
    Log "Sugerencia: revisa 01_databases.csv, identifica la base de World Office"
    Log "y vuelve a correr con:  -Database <NombreBaseWO>"
}

# --- FASE 2 · Muestras (opcional) ---------------------------------------
if ($SampleConfig) {
    Log "----------------------------------------------------------------"
    Log "FASE 2 · Muestras de datos (TOP $SampleRows por tabla, SOLO LECTURA)"

    if (-not $Database)              { Log "!! Falta -Database para las muestras."; }
    elseif (-not (Test-Path $SampleConfig)) { Log "!! No existe el archivo de config: $SampleConfig" }
    else {
        $sampleDir = Join-Path $runDir 'muestras'
        New-Item -ItemType Directory -Force -Path $sampleDir | Out-Null
        $idRe = '^[A-Za-z0-9_ ]+$'   # identificadores permitidos (sin ; -- '' etc.)

        foreach ($raw in Get-Content -LiteralPath $SampleConfig) {
            $line = $raw.Trim()
            if ($line -eq '' -or $line.StartsWith('#')) { continue }

            # formato:  esquema.tabla | columna_fecha (la columna_fecha es opcional)
            $parts   = $line.Split('|')
            $tabRef  = $parts[0].Trim()
            $dateCol = if ($parts.Count -gt 1) { $parts[1].Trim() } else { '' }

            $sch, $tab = if ($tabRef.Contains('.')) { $tabRef.Split('.',2) } else { @('dbo', $tabRef) }
            $sch = $sch.Trim(); $tab = $tab.Trim()

            if ($sch -notmatch $idRe -or $tab -notmatch $idRe -or ($dateCol -ne '' -and $dateCol -notmatch $idRe)) {
                Log "  !! Se ignora linea con identificador no valido: '$line'"
                continue
            }

            $order = if ($dateCol) { " ORDER BY [$dateCol] DESC" } else { '' }
            $q     = "SET NOCOUNT ON; SELECT TOP ($SampleRows) * FROM [$sch].[$tab]$order;"
            $out   = Join-Path $sampleDir ("{0}.{1}_muestra.csv" -f $sch, $tab)
            Log "  Muestra de [$sch].[$tab]"
            Invoke-Read -Db $Database -OutFile $out -Query $q | Out-Null
        }
    }
}

# --- Manifiesto ---------------------------------------------------------
Log "----------------------------------------------------------------"
$manifest = Join-Path $runDir '_manifest.txt'
@(
    "AQ ERP · Reconocimiento World Office (SOLO LECTURA)"
    "Fecha corrida : $stamp"
    "Servidor      : $Server"
    "Base          : $(if ($Database) {$Database} else {'(nivel servidor)'})"
    "Delimitador   : '$Delimiter'"
    "Filas muestra : $SampleRows"
    ""
    "Archivos generados:"
) + (Get-ChildItem -Recurse -File $runDir | ForEach-Object { "  " + $_.FullName.Substring($runDir.Length+1) }) `
  | Set-Content -LiteralPath $manifest -Encoding UTF8

Set-Content -LiteralPath (Join-Path $runDir '_recon.log') -Value $log -Encoding UTF8

Log "Listo. Resultados en: $runDir"
Log "Siguiente paso: llena la plantilla-entregable.md con lo que veas en los CSV."
