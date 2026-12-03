# Agente de Bareos en los Windows (FS01 y DC01)

**Version:** 1.0 · 02/12/2026 · Max

Configuración del agente de Bareos (File Daemon) en los servidores Windows. La parte del Director está en `configs/linux/bareos/bareos-dir.d/` (FileSet `CiberNovaFS01` y `CiberNovaDC01`, trabajos `backup-fs01`, `backup-dc01` y `copia-a-bkp02-inc`). Las contraseñas no se escriben en ningún documento.

## 1. Alta del cliente en el Director (BKP01)

```bash
sudo bconsole <<< "configure add client name=fs01-fd address=192.168.202.25 password=$(openssl rand -base64 33)"
sudo bconsole <<< "configure add client name=dc01-fd address=192.168.202.23 password=$(openssl rand -base64 33)"
sudo grep Password /etc/bareos/bareos-dir.d/client/fs01-fd.conf     # solo para el instalador: no se guarda ni se captura
```

## 2. Firewall

| Dónde | Regla | Por qué |
|---|---|---|
| FS01 y DC01 (Firewall de Windows) | 9102/tcp entrante solo desde 192.168.202.30 y .31 | El Director activo (BKP01) y el de reserva (BKP02) conectan al agente |
| BKP01 y BKP02 (`ufw`) | 9103/tcp desde 192.168.202.25 y .23 | El agente conecta él mismo al almacenamiento para enviar o recibir los datos |

```powershell
New-NetFirewallRule -DisplayName "Bareos FD 9102" -Direction Inbound -Protocol TCP -LocalPort 9102 -RemoteAddress 192.168.202.30,192.168.202.31 -Action Allow
```

No se marca la casilla de firewall del instalador: abre el 9102 a cualquier equipo.

## 3. Instalador

- `Bareos-25.1.3~pre49.f7794d633-x64-Release.exe` de `https://download.bareos.org/current/windows/` (la misma versión que el Director).
- Componentes: solo **File Daemon / Client**.
- Client Name `fs01-fd` / `dc01-fd`; Director Name `bareos-dir`; Client Password: la del paso 1.
- **Client Monitor Password: no dejarla vacía.** Vacía, el agente no arranca (`Empty Password not allowed in Resource "<cliente>-mon"`). Si ya está vacía, se arregla sin mostrar la contraseña:

```powershell
$f="C:\ProgramData\Bareos\bareos-fd.d\director\bareos-mon.conf"; $p=[Convert]::ToBase64String((1..33|ForEach-Object{[byte](Get-Random -Maximum 256)})); (Get-Content $f) -replace 'Password = ""',"Password = `"$p`"" | Set-Content $f; Remove-Variable p; & "C:\Program Files\Bareos\bareos-fd.exe" -t; Set-Service Bareos-fd -StartupType Automatic; Start-Service Bareos-fd
```

## 4. Cuenta del servicio

| Servidor | Cuenta | Motivo |
|---|---|---|
| FS01 | `CIBERNOVA\svc_backup` (copias) | Anexo I, apartado 5: la cuenta del sistema de copias lee toda la estructura y no puede iniciar sesión de forma interactiva (`GPO_Dominio_CuentasServicio`) |
| FS01, durante una restauración | LocalSystem | Con `svc_backup` las restauraciones fallan con «Acceso denegado» (1/12) |
| DC01 | LocalSystem | No tiene contraseña que robar; en un DC, `svc_backup` en Operadores de copia del dominio podría copiar la base de datos de AD (decisión del 2/12) |
| FS02 | Sin agente | Réplica de FS01 por DFS-R |

`svc_backup` en FS01:

```powershell
Add-LocalGroupMember -SID S-1-5-32-551 -Member "CIBERNOVA\svc_backup"
icacls "C:\ProgramData\Bareos" /grant "CIBERNOVA\svc_backup:(OI)(CI)M"
icacls "C:\ProgramData\Bareos\bareos-fd.d" /grant "CIBERNOVA\svc_backup:(OI)(CI)RX" /T
# services.msc → Bareos File Backup Service → Iniciar sesión → Esta cuenta: CIBERNOVA\svc_backup → Reiniciar
Get-CimInstance Win32_Service -Filter "Name='Bareos-fd'" | Select-Object StartName, State
```

Restauración en FS01 (procedimiento):

```powershell
sc.exe config Bareos-fd obj= LocalSystem; Restart-Service Bareos-fd
# BKP01: sudo bconsole <<< $'restore client=fs01-fd fileset=CiberNovaFS01 where= file=D:/datos/<ruta exacta> yes\nwait'
#        (la ruta exacta, con «datos» en minúscula: sudo bconsole <<< "list files jobid=N" | grep <nombre>)
# Comprobar el fichero (Test-Path, icacls, Get-FileHash) y volver a svc_backup en services.msc + Reiniciar
```

## 5. DC01: estado del sistema

- Disco D: de 30 GB (`CopiasDC`) solo para `wbadmin`.
- Copia manual (antes de intervenciones importantes o del pentest):

```powershell
wbadmin start systemstatebackup -backupTarget:D: -quiet
wbadmin get versions -backupTarget:D:
```

```bash
sudo bconsole <<< $'run job=backup-dc01 level=Full yes\nwait'
sudo bconsole <<< $'run job=copia-a-bkp02 yes\nwait'
```

- Antes de apagar DC01: `wbadmin get status` (no cortar una copia en curso).

## 6. Hallazgos

- El instalador corta la herencia de `C:\ProgramData\Bareos\bareos-fd.d` (protege la contraseña del Director).
- El instalador deja `C:\ProgramData\Bareos\tray-monitor.d` con Control total para todos los usuarios (Fase 3).
