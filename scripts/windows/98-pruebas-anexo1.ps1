# ==========================================================
# CIBERNOVA - 98. PRUEBAS DE VERIFICACION DEL ANEXO I (apartado 10)
# Version: 1.1 (03/12/2026)
# Cambios 1.1 (primera ejecucion real, 03/12, sesion 6):
#  - "Acceso denegado" al borrar llega como IOException y no como
#    UnauthorizedAccessException: ahora tambien se reconoce por el mensaje
#    (pruebas 1 y 8 salian ERROR estando bien denegadas).
#  - Pruebas 3, 5 y 14 (ruta directa): Test-Path devuelve True aunque el
#    usuario no pueda abrir la carpeta (Windows deja leer los atributos desde
#    la carpeta de arriba). Ahora se intenta ABRIR la carpeta (listar su
#    contenido) y se espera Denegado.
#  - En Windows 11, Start-Process -Credential desde una sesion sin
#    administrador da "Acceso denegado": el modo Pruebas se ejecuta en una
#    PowerShell abierta como administrador.
# ----------------------------------------------------------
# Automatiza las pruebas 1-8, 11-15 del Anexo I (y GPO-06 si se pide).
# Cada prueba se hace con un proceso que inicia sesion de verdad como el
# usuario indicado (Start-Process -Credential: inicio de sesion interactivo
# en el cliente, con el token de ese usuario) y accede a
# \\cibernova.local\empresa por SMB. Asi se prueban de verdad los permisos
# NTFS, la enumeracion basada en acceso (ABE), las cuotas FSRM y el horario
# de los becarios, no solo las ACL.
# Las pruebas 9 (perfil movil) y 10 (perfil obligatorio) necesitan un
# inicio de sesion grafico: se hacen a mano.
#
# Modos (uno por ejecucion, PowerShell):
#   1) En DC01, como administrador del dominio:
#        powershell -ExecutionPolicy Bypass -File .\98-pruebas-anexo1.ps1 -Modo Preparar
#      Pone una contrasena temporal (se pide, no se guarda) a los usuarios de
#      prueba sin "cambiar en el siguiente inicio", abre el horario de
#      nerea.ruiz mientras dura la prueba (guarda el original) y crea los
#      ficheros de partida (pruebaanexo-fixture.txt).
#   2) En CLI01, en una PowerShell abierta COMO ADMINISTRADOR:
#        powershell -ExecutionPolicy Bypass -File .\98-pruebas-anexo1.ps1 -Modo Pruebas
#      (anadir -IncluirGPO06 para probar tambien que una cuenta adm. no
#      puede iniciar sesion en el cliente). Pide la contrasena temporal.
#      Resultado en pantalla y en C:\Users\Public\cibernova-pruebas\.
#   3) En FS01, como administrador:
#        powershell -ExecutionPolicy Bypass -File .\98-pruebas-anexo1.ps1 -Modo Auditoria
#      Prueba 15 (eventos 4663 de Proyectos\Sanitario) y avisos de cuota.
#   4) En DC01, al terminar:
#        powershell -ExecutionPolicy Bypass -File .\98-pruebas-anexo1.ps1 -Modo Restaurar
#      Devuelve el horario de nerea.ruiz, vuelve a marcar "cambiar la
#      contrasena en el siguiente inicio" (salvo -SinCambioContrasena) y
#      borra los ficheros pruebaanexo-*.
#
# Nunca guarda contrasenas: se piden con Read-Host -AsSecureString.
# Todos los ficheros que crea se llaman pruebaanexo-* (faciles de borrar).
# ==========================================================

param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('Preparar', 'Pruebas', 'Auditoria', 'Restaurar')]
    [string]$Modo,
    [switch]$IncluirGPO06,
    [string]$CuentaAdm = 'adm.miguel.torres',
    [switch]$SinCambioContrasena
)

# --- Rutas (espacio de nombres DFS) ---
$Raiz      = '\\cibernova.local\empresa'
$Dep       = "$Raiz\Departamentos"
$Codigo    = "$Dep\Desarrollo\Codigo"
$Becarios  = "$Dep\Desarrollo\Becarios"
$Admin     = "$Dep\Administracion"
$Presup    = "$Dep\Administracion\Presupuestos"
$RRHH      = "$Dep\RRHH"
$Nominas   = "$Dep\RRHH\Nominas"
$Buzon     = "$Dep\RRHH\Buzon_Documentacion"
$Comercial = "$Dep\Comercial"
$Proy      = "$Raiz\Proyectos"
$Sanitario = "$Proy\Sanitario"
$Financ    = "$Proy\Financiero"
$Interc    = "$Raiz\Comun\Intercambio"
$Pers      = "$Raiz\Personales"

$Fixture   = 'pruebaanexo-fixture.txt'
$Usuarios  = @('nerea.ruiz', 'adrian.campos', 'eva.marquez', 'daniel.carrasco',
               'irene.moreno', 'rosa.martinez', 'luis.alvarez', 'ester.guillen',
               'hugo.pascual', 'marta.vidalr', 'izan.moreno', 'javier.lozano')
$FicheroHoras = 'C:\CiberNova-Privado\pruebas-nerea-logonhours.xml'
$CarpetasLimpieza = @($Codigo, $Becarios, $Presup, $Nominas, $Buzon, $Comercial,
                      $Sanitario, $Financ, $Interc, "$Pers\nerea.ruiz")

function Ok([string]$t)    { Write-Host "[OK]    $t" -ForegroundColor Green }
function Mal([string]$t)   { Write-Host "[ERROR] $t" -ForegroundColor Red }
function Aviso([string]$t) { Write-Host "[AVISO] $t" -ForegroundColor Yellow }

function Leer-Contrasena([string]$Texto, [switch]$Confirmar) {
    $p1 = Read-Host $Texto -AsSecureString
    if ($Confirmar) {
        $p2 = Read-Host 'Repite la contrasena' -AsSecureString
        $a = (New-Object System.Net.NetworkCredential('', $p1)).Password
        $b = (New-Object System.Net.NetworkCredential('', $p2)).Password
        if ($a -ne $b) { throw 'Las contrasenas no coinciden.' }
    }
    return $p1
}

# ==========================================================
# PREPARAR (DC01)
# ==========================================================
if ($Modo -eq 'Preparar') {
    Import-Module ActiveDirectory
    Write-Host 'Contrasena temporal para los usuarios de prueba (minimo 12 caracteres, con complejidad).'
    $Pass = Leer-Contrasena 'Contrasena temporal' -Confirmar

    foreach ($u in $Usuarios) {
        try {
            Set-ADAccountPassword -Identity $u -Reset -NewPassword $Pass -ErrorAction Stop
            Set-ADUser -Identity $u -ChangePasswordAtLogon $false -ErrorAction Stop
            Unlock-ADAccount -Identity $u -ErrorAction Stop
            Ok "$u preparado"
        } catch { Mal "$u : $($_.Exception.Message)" }
    }

    # Horario de nerea.ruiz (becaria L-V 8-15): la sesion es de 17 a 19.
    $Nerea = Get-ADUser 'nerea.ruiz' -Properties logonHours
    if (-not (Test-Path $FicheroHoras)) {
        New-Item -ItemType Directory -Path (Split-Path $FicheroHoras) -Force | Out-Null
        Export-Clixml -InputObject $Nerea.logonHours -Path $FicheroHoras
        Ok "Horario original de nerea.ruiz guardado en $FicheroHoras"
    } else {
        Aviso "Ya existia $FicheroHoras (no se sobrescribe: es el horario original)."
    }
    Set-ADUser 'nerea.ruiz' -Replace @{ logonHours = [byte[]](@(255) * 21) }
    Ok 'nerea.ruiz: horario abierto temporalmente (izan.moreno conserva el suyo: prueba 11)'

    foreach ($c in @($Codigo, $Nominas, $Comercial)) {
        try {
            Set-Content -LiteralPath "$c\$Fixture" -Value 'Fichero de partida de las pruebas del Anexo I' -ErrorAction Stop
            Ok "Creado $c\$Fixture"
        } catch { Mal "$c\$Fixture : $($_.Exception.Message)" }
    }
    Write-Host ''
    Write-Host 'Siguiente: en CLI01, -Modo Pruebas. Al terminar, aqui: -Modo Restaurar.'
    return
}

# ==========================================================
# RESTAURAR (DC01)
# ==========================================================
if ($Modo -eq 'Restaurar') {
    Import-Module ActiveDirectory
    if (Test-Path $FicheroHoras) {
        $h = [byte[]](Import-Clixml $FicheroHoras)
        Set-ADUser 'nerea.ruiz' -Replace @{ logonHours = $h }
        Remove-Item $FicheroHoras -Force
        Ok 'Horario original de nerea.ruiz restaurado'
    } else {
        Aviso "No existe ${FicheroHoras}: revisa el horario de nerea.ruiz a mano (L-V 8-15)."
    }
    if (-not $SinCambioContrasena) {
        foreach ($u in $Usuarios) {
            Set-ADUser -Identity $u -ChangePasswordAtLogon $true
        }
        Ok 'Usuarios de prueba marcados con "cambiar la contrasena en el siguiente inicio"'
    }
    foreach ($c in $CarpetasLimpieza) {
        Get-ChildItem -LiteralPath $c -Filter 'pruebaanexo-*' -Force -ErrorAction SilentlyContinue |
            ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force; Ok "Borrado $($_.FullName)" }
    }
    return
}

# ==========================================================
# AUDITORIA (FS01): prueba 15 y avisos de cuota
# ==========================================================
if ($Modo -eq 'Auditoria') {
    $Desde = (Get-Date).AddHours(-3)
    Write-Host "Prueba 15: accesos a Proyectos\Sanitario desde $Desde (evento 4663)" -ForegroundColor Cyan
    $Ev = Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = 4663; StartTime = $Desde } -ErrorAction SilentlyContinue |
        Where-Object { $_.Properties[6].Value -like '*\Proyectos\Sanitario*' }
    if ($Ev) {
        $Ev | Select-Object TimeCreated,
            @{ n = 'Usuario'; e = { "$($_.Properties[2].Value)\$($_.Properties[1].Value)" } },
            @{ n = 'Objeto';  e = { $_.Properties[6].Value } },
            @{ n = 'Mascara'; e = { $_.Properties[9].Value } } |
            Sort-Object TimeCreated | Format-Table -AutoSize -Wrap
        Ok "Prueba 15: $(@($Ev).Count) accesos registrados"
    } else {
        Mal 'Prueba 15: no hay eventos 4663 de Proyectos\Sanitario (revisar SACL y auditpol)'
    }
    Write-Host ''
    Write-Host 'Prueba 12: avisos de cuota de FSRM (registro de Aplicacion, origen SRMSVC)' -ForegroundColor Cyan
    $Q = Get-WinEvent -FilterHashtable @{ LogName = 'Application'; ProviderName = 'SRMSVC'; StartTime = $Desde } -ErrorAction SilentlyContinue
    if ($Q) {
        $Q | Select-Object TimeCreated, Id, LevelDisplayName, Message | Format-List
    } else {
        Aviso 'No hay eventos de SRMSVC en las ultimas 3 horas.'
    }
    return
}

# ==========================================================
# PRUEBAS (CLI01)
# ==========================================================
$Dir  = 'C:\Users\Public\cibernova-pruebas'
New-Item -ItemType Directory -Path $Dir -Force | Out-Null
$Hijo = "$Dir\hijo.ps1"

# Script que se ejecuta como cada usuario. Devuelve una linea RESULT:<estado>:<detalle>
@'
param([string]$Accion, [string]$Ruta, [long]$Tam = 0)
$ErrorActionPreference = 'Stop'
function Clasificar($Err) {
    $e = $Err.Exception
    while ($e.InnerException) { $e = $e.InnerException }
    if ($e -is [UnauthorizedAccessException] -or $e.HResult -eq -2147024891 -or
        $Err.CategoryInfo.Category -eq 'PermissionDenied') { return "RESULT:DENEGADO:$($e.Message)" }
    if ($e.HResult -eq -2147024784 -or $e.HResult -eq -2147024857) { return "RESULT:CUOTA:$($e.Message)" }
    if ($e.Message -match 'denegad|denied') { return "RESULT:DENEGADO:$($e.Message)" }
    return "RESULT:ERROR:$($e.Message)"
}
try {
    switch ($Accion) {
        'Listar'   { $n = @(Get-ChildItem -LiteralPath $Ruta -Force | ForEach-Object { $_.Name }) -join ','; "RESULT:OK:$n" }
        'Existe'   { if (Test-Path -LiteralPath $Ruta) { 'RESULT:OK:visible' } else { 'RESULT:NOVISIBLE:no se ve' } }
        'Crear'    { Set-Content -LiteralPath $Ruta -Value "Prueba Anexo I - $env:USERNAME - $(Get-Date -Format s)"; 'RESULT:OK:creado' }
        'Leer'     { $null = Get-Content -LiteralPath $Ruta; 'RESULT:OK:leido' }
        'Escribir' { Add-Content -LiteralPath $Ruta -Value 'cambio'; 'RESULT:OK:modificado' }
        'Borrar'   { Remove-Item -LiteralPath $Ruta -Force; 'RESULT:OK:borrado' }
        'CrearTam' { $f = [IO.File]::Create($Ruta); try { $f.SetLength($Tam) } finally { $f.Close() }; "RESULT:OK:creado de $Tam bytes" }
    }
} catch { Clasificar $_ }
'@ | Set-Content -Path $Hijo -Encoding ASCII

$Pass = Leer-Contrasena 'Contrasena temporal de los usuarios de prueba'
$CredAdm = $null
if ($IncluirGPO06) { $CredAdm = New-Object PSCredential("CIBERNOVA\$CuentaAdm", (Leer-Contrasena "Contrasena de $CuentaAdm")) }

$script:N = 0
$Resultados = New-Object System.Collections.Generic.List[object]

function Ejecutar([string]$Usuario, [string]$Accion, [string]$Ruta, [long]$Tam = 0, $Cred = $null) {
    $script:N++
    if (-not $Cred) { $Cred = New-Object PSCredential("CIBERNOVA\$Usuario", $Pass) }
    $Out = "$Dir\salida-$($script:N).txt"
    $Err = "$Dir\error-$($script:N).txt"
    $Argumentos = "-NoProfile -ExecutionPolicy Bypass -File `"$Hijo`" -Accion $Accion -Ruta `"$Ruta`" -Tam $Tam"
    try {
        Start-Process -FilePath powershell.exe -Credential $Cred -ArgumentList $Argumentos -WorkingDirectory $Dir `
            -RedirectStandardOutput $Out -RedirectStandardError $Err -Wait -ErrorAction Stop | Out-Null
    } catch {
        return [pscustomobject]@{ Estado = 'NOLOGON'; Detalle = $_.Exception.Message }
    }
    $Linea = Get-Content $Out -ErrorAction SilentlyContinue | Where-Object { $_ -like 'RESULT:*' } | Select-Object -Last 1
    if (-not $Linea) { return [pscustomobject]@{ Estado = 'ERROR'; Detalle = (Get-Content $Err -Raw -ErrorAction SilentlyContinue) } }
    $p = $Linea.Split(':', 3)
    return [pscustomobject]@{ Estado = $p[1]; Detalle = $p[2] }
}

function Anotar($Prueba, $Usuario, $Accion, $Esperado, $R, [bool]$Correcto) {
    $Resultados.Add([pscustomobject]@{
        Prueba = $Prueba; Usuario = $Usuario; Accion = $Accion; Esperado = $Esperado
        Obtenido = "$($R.Estado): $($R.Detalle)"; Resultado = $(if ($Correcto) { 'OK' } else { 'ERROR' })
    })
    if ($Correcto) { Ok "Prueba $Prueba - $Usuario - $Accion -> $($R.Estado)" }
    else { Mal "Prueba $Prueba - $Usuario - $Accion -> $($R.Estado) $($R.Detalle)" }
}

function Nombres($R) { if ($R.Estado -eq 'OK') { @($R.Detalle -split ',' | Where-Object { $_ }) } else { @() } }

Write-Host "Inicio: $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss') en $env:COMPUTERNAME" -ForegroundColor Cyan

# --- Prueba 1: nerea.ruiz (becaria de Desarrollo) ---
$r = Ejecutar 'nerea.ruiz' 'Borrar' "$Codigo\$Fixture"
Anotar 1 'nerea.ruiz' 'Borrar un archivo de Desarrollo\Codigo' 'Denegado' $r ($r.Estado -eq 'DENEGADO')
$r = Ejecutar 'nerea.ruiz' 'Crear' "$Becarios\pruebaanexo-01.txt"
Anotar 1 'nerea.ruiz' 'Crear un archivo en Desarrollo\Becarios' 'Permitido' $r ($r.Estado -eq 'OK')
$null = Ejecutar 'nerea.ruiz' 'Borrar' "$Becarios\pruebaanexo-01.txt"

# --- Prueba 2: adrian.campos (Comercial) ---
$r = Ejecutar 'adrian.campos' 'Listar' $Admin
Anotar 2 'adrian.campos' 'Abrir Departamentos\Administracion' 'Solo ve Presupuestos' $r (((Nombres $r) -join ',') -eq 'Presupuestos')
$r = Ejecutar 'adrian.campos' 'Crear' "$Presup\pruebaanexo-02.txt"
Anotar 2 'adrian.campos' 'Crear un presupuesto' 'Permitido' $r ($r.Estado -eq 'OK')
$null = Ejecutar 'adrian.campos' 'Borrar' "$Presup\pruebaanexo-02.txt"

# --- Prueba 3: eva.marquez (Consultoria, sin proyectos) ---
$r = Ejecutar 'eva.marquez' 'Listar' $Proy
Anotar 3 'eva.marquez' 'Buscar Proyectos\Sanitario (listar Proyectos)' 'No la ve' $r (($r.Estado -eq 'DENEGADO') -or (($r.Estado -eq 'OK') -and ((Nombres $r) -notcontains 'Sanitario')))
$r = Ejecutar 'eva.marquez' 'Listar' $Sanitario
Anotar 3 'eva.marquez' 'Abrir Proyectos\Sanitario (ruta directa)' 'Denegado' $r ($r.Estado -in @('NOVISIBLE', 'DENEGADO'))

# --- Prueba 4: daniel.carrasco (en los dos proyectos) ---
$r = Ejecutar 'daniel.carrasco' 'Crear' "$Sanitario\pruebaanexo-04.txt"
Anotar 4 'daniel.carrasco' 'Crear un archivo en Proyectos\Sanitario' 'Permitido' $r ($r.Estado -eq 'OK')
$r = Ejecutar 'daniel.carrasco' 'Crear' "$Financ\pruebaanexo-04.txt"
Anotar 4 'daniel.carrasco' 'Crear un archivo en Proyectos\Financiero' 'Permitido' $r ($r.Estado -eq 'OK')
$null = Ejecutar 'daniel.carrasco' 'Leer' "$Sanitario\pruebaanexo-04.txt"
$null = Ejecutar 'daniel.carrasco' 'Borrar' "$Sanitario\pruebaanexo-04.txt"
$null = Ejecutar 'daniel.carrasco' 'Borrar' "$Financ\pruebaanexo-04.txt"

# --- Prueba 5: irene.moreno (RRHH sin nominas) ---
$r = Ejecutar 'irene.moreno' 'Listar' $RRHH
Anotar 5 'irene.moreno' 'Abrir RRHH\Nominas (listar RRHH)' 'No la ve' $r (($r.Estado -eq 'OK') -and ((Nombres $r) -notcontains 'Nominas'))
$r = Ejecutar 'irene.moreno' 'Listar' $Nominas
Anotar 5 'irene.moreno' 'Abrir RRHH\Nominas (ruta directa)' 'Denegado' $r ($r.Estado -in @('NOVISIBLE', 'DENEGADO'))

# --- Prueba 6: rosa.martinez (consulta de nominas) ---
$r = Ejecutar 'rosa.martinez' 'Leer' "$Nominas\$Fixture"
Anotar 6 'rosa.martinez' 'Abrir un archivo de RRHH\Nominas' 'Lo abre' $r ($r.Estado -eq 'OK')
$r = Ejecutar 'rosa.martinez' 'Escribir' "$Nominas\$Fixture"
Anotar 6 'rosa.martinez' 'Guardar cambios en el archivo' 'No puede guardar' $r ($r.Estado -eq 'DENEGADO')

# --- Prueba 7: luis.alvarez y ester.guillen (buzon de RRHH) ---
$null = Ejecutar 'luis.alvarez'  'Crear' "$Buzon\pruebaanexo-07-luis.txt"
$null = Ejecutar 'ester.guillen' 'Crear' "$Buzon\pruebaanexo-07-ester.txt"
$r = Ejecutar 'luis.alvarez' 'Listar' $Buzon
Anotar 7 'luis.alvarez' 'Dejar un documento y ver el buzon' 'Solo ve el suyo' $r (((Nombres $r) -contains 'pruebaanexo-07-luis.txt') -and ((Nombres $r) -notcontains 'pruebaanexo-07-ester.txt'))
$r = Ejecutar 'ester.guillen' 'Listar' $Buzon
Anotar 7 'ester.guillen' 'Dejar un documento y ver el buzon' 'Solo ve el suyo' $r (((Nombres $r) -contains 'pruebaanexo-07-ester.txt') -and ((Nombres $r) -notcontains 'pruebaanexo-07-luis.txt'))
$null = Ejecutar 'luis.alvarez'  'Borrar' "$Buzon\pruebaanexo-07-luis.txt"
$null = Ejecutar 'ester.guillen' 'Borrar' "$Buzon\pruebaanexo-07-ester.txt"

# --- Prueba 8: Intercambio (luis crea, ester intenta borrar) ---
$null = Ejecutar 'luis.alvarez' 'Crear' "$Interc\pruebaanexo-08-luis.txt"
$r = Ejecutar 'ester.guillen' 'Leer' "$Interc\pruebaanexo-08-luis.txt"
Anotar 8 'ester.guillen' 'Leer el archivo de luis.alvarez en Intercambio' 'Permitido (consulta)' $r ($r.Estado -eq 'OK')
$r = Ejecutar 'ester.guillen' 'Borrar' "$Interc\pruebaanexo-08-luis.txt"
Anotar 8 'ester.guillen' 'Borrar el archivo de luis.alvarez en Intercambio' 'Denegado' $r ($r.Estado -eq 'DENEGADO')
$null = Ejecutar 'luis.alvarez' 'Borrar' "$Interc\pruebaanexo-08-luis.txt"

# --- Prueba 11: izan.moreno (becario, horario L-V 8-15) ---
$r = Ejecutar 'izan.moreno' 'Listar' $Raiz
Anotar 11 'izan.moreno' "Iniciar sesion a las $(Get-Date -Format HH:mm)" 'Denegado' $r ($r.Estado -eq 'NOLOGON')

# --- Prueba 12: cuota personal (nerea.ruiz, 500 MB) ---
$r = Ejecutar 'nerea.ruiz' 'CrearTam' "$Pers\nerea.ruiz\pruebaanexo-12a.bin" 503316480
Anotar 12 'nerea.ruiz' 'Llenar la carpeta personal hasta 480 MB (96 %)' 'Permitido (aviso al 90 %)' $r ($r.Estado -eq 'OK')
$r = Ejecutar 'nerea.ruiz' 'CrearTam' "$Pers\nerea.ruiz\pruebaanexo-12b.bin" 104857600
Anotar 12 'nerea.ruiz' 'Anadir 100 MB mas (superar 500 MB)' 'Bloqueo' $r ($r.Estado -eq 'CUOTA')
$null = Ejecutar 'nerea.ruiz' 'Borrar' "$Pers\nerea.ruiz\pruebaanexo-12b.bin"
$null = Ejecutar 'nerea.ruiz' 'Borrar' "$Pers\nerea.ruiz\pruebaanexo-12a.bin"

# --- Prueba 13: hugo.pascual (Marketing, consulta en Comercial) ---
$r = Ejecutar 'hugo.pascual' 'Leer' "$Comercial\$Fixture"
Anotar 13 'hugo.pascual' 'Abrir un archivo de Comercial' 'Permitido (consulta)' $r ($r.Estado -eq 'OK')
$r = Ejecutar 'hugo.pascual' 'Escribir' "$Comercial\$Fixture"
Anotar 13 'hugo.pascual' 'Modificar un archivo de Comercial' 'Denegado' $r ($r.Estado -eq 'DENEGADO')

# --- Prueba 14: marta.vidalr (homonima de marta.vidal) ---
$r = Ejecutar 'marta.vidalr' 'Listar' $Pers
Anotar 14 'marta.vidalr' 'Buscar la carpeta personal de marta.vidal (listar Personales)' 'No la ve' $r (($r.Estado -eq 'DENEGADO') -or (($r.Estado -eq 'OK') -and ((Nombres $r) -notcontains 'marta.vidal')))
$r = Ejecutar 'marta.vidalr' 'Listar' "$Pers\marta.vidal"
Anotar 14 'marta.vidalr' 'Abrir la carpeta personal de marta.vidal (ruta directa)' 'Denegado' $r ($r.Estado -in @('NOVISIBLE', 'DENEGADO'))

# --- GPO-06 (opcional): cuenta adm. en un equipo de usuario ---
if ($IncluirGPO06) {
    $r = Ejecutar $CuentaAdm 'Listar' $Raiz 0 $CredAdm
    Anotar 'GPO-06' $CuentaAdm "Iniciar sesion en $env:COMPUTERNAME" 'Denegado' $r ($r.Estado -eq 'NOLOGON')
}

# --- Resumen ---
Remove-Item "$Dir\salida-*.txt", "$Dir\error-*.txt", $Hijo -Force -ErrorAction SilentlyContinue
$Csv = "$Dir\resultado-$(Get-Date -Format yyyyMMdd-HHmm).csv"
$Resultados | Export-Csv -Path $Csv -NoTypeInformation -Encoding UTF8 -Delimiter ';'
Write-Host ''
$Resultados | Format-Table Prueba, Usuario, Accion, Esperado, Resultado -AutoSize -Wrap
$Fallos = @($Resultados | Where-Object { $_.Resultado -eq 'ERROR' }).Count
if ($Fallos -eq 0) { Ok "Todas las comprobaciones correctas ($($Resultados.Count)). Resultado en $Csv" }
else { Mal "$Fallos de $($Resultados.Count) comprobaciones no salen como se esperaba. Detalle en $Csv" }
Write-Host 'Pruebas 9 y 10: a mano (perfil movil y obligatorio). Prueba 15: -Modo Auditoria en FS01.'
