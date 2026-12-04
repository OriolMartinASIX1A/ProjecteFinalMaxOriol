# Manual de operación y plan de recuperación – Fase 1

**Grupo 3:** Max (Linux) · Oriol (Windows)
**Versión:** 1.1 · 04/12/2026 (apagado ordenado de los Windows desde dentro antes de `stopall`; un solo trabajo de copia a BKP02; resultados de PR-02 y PR-03; escritorio remoto en los Windows Server) · v1.0 · 03/12/2026 (primera versión: reúne los procedimientos probados del 17/11 al 2/12 que estaban repartidos por la memoria técnica, el diseño y `configs/`). Procedimientos de apagado y copias confirmados por Max el 3–4/12

> **Para quién es:** el equipo de Sistemas de CiberNova (o cualquier técnico que herede la infraestructura). Cada procedimiento dice qué hacer, con qué comando y cómo comprobar que ha funcionado.
> **Convenciones:** todos los comandos van en una sola línea (al pegar, la barra `\` de continuación da errores). Las contraseñas no aparecen en ningún documento: se escriben a mano cuando el comando las pide. Lo que no se ha probado en el laboratorio va marcado como **[NO PROBADO]**.

## Índice

1. [Referencia rápida](#1-referencia-rápida)
2. [Operación diaria](#2-operación-diaria)
3. [Procedimientos de mantenimiento](#3-procedimientos-de-mantenimiento)
4. [Copias de seguridad](#4-copias-de-seguridad)
5. [Plan de recuperación](#5-plan-de-recuperación)
6. [Pruebas de recuperación realizadas](#6-pruebas-de-recuperación-realizadas)
7. [Limitaciones conocidas](#7-limitaciones-conocidas)

---

## 1. Referencia rápida

### 1.1 Máquinas

| VM | VMID | IP | Responsable | Servicios | Cómo se entra |
|---|---|---|---|---|---|
| Host Proxmox `PROC` | — | 192.168.202.3 | Max | Virtualización | `https://192.168.202.3:8006` y shell web |
| DC01 | 123 | .23 | Oriol | AD DS, DNS, 5 roles FSMO, hora del dominio (`hora.roa.es`) | Consola de Proxmox / RDP |
| DC02 | 124 | .24 | Oriol | AD DS, DNS, catálogo global | Consola de Proxmox / RDP |
| FS01 | 125 | .25 | Oriol | Ficheros (DFS-N, DFS-R, FSRM, ABE), agente Bareos (`svc_backup`) | Consola de Proxmox / RDP |
| FS02 | 126 | .26 | Oriol | Réplica DFS | Consola de Proxmox / RDP |
| VIP | — | .27 | Max | Web, SFTP y *listener* del AG (la mueve Pacemaker) | `http://192.168.202.27/portal/`, `sftp` |
| LNX01 | 128 | .28 (y 10.10.10.28) | Max | Apache + PHP-FPM, SFTP, SQL Server (AG), Kea primario, nodo Pacemaker | SSH |
| LNX02 | 129 | .29 (y 10.10.10.29) | Max | Igual que LNX01, Kea en espera | SSH |
| BKP01 | 130 | .30 | Max | Bareos Director + almacenamiento + catálogo, réplica de solo configuración del AG, tercer nodo Pacemaker | SSH |
| BKP02 | 131 | .31 | Max | Almacenamiento Bareos secundario y Director en espera (parado) | SSH |
| CLI01 | 132 | .32 | Oriol | Cliente de pruebas (`Equipos\Barcelona`) | Consola de Proxmox |
| BCN-RECEPCION | 133 | .33 | Oriol | Cliente de recepción (`Equipos\Recepcion`) | Consola de Proxmox |

Red: 192.168.200.0/22, puerta 192.168.200.254, DNS .23 y .24 (los DC reenvían a 8.8.8.8 y 1.1.1.1). Red aislada del DHCP: `vmbr1`, 10.10.10.0/24.

### 1.2 Cuentas de administración (dónde se usan, nunca la contraseña)

| Cuenta | Dónde | Para qué |
|---|---|---|
| `adm.*` (grupo `G_Admin_Sistemas`) | Dominio; SSH con `sudo` en los Linux | Administración diaria |
| `Administrador@cibernova.local` | Dominio | Unir equipos, reparar el canal seguro |
| `admincibernova` (local) | LNX01, LNX02, BKP01, BKP02 | **Acceso de emergencia** si caen los dos DC |
| `root@pam` | Proxmox | Administración del host |
| `fence@pve` | Proxmox | Solo lo usa el *fencing* de Pacemaker (VMs 128–130) |
| `hacluster` | LNX01, LNX02, BKP01 | Autenticación de `pcs` |
| `sa` | SQL Server (LNX01, LNX02, BKP01) | Administración de SQL Server |
| `svc_backup` | Servicio del agente Bareos de FS01 | Copias (sin inicio de sesión interactivo) |

El inventario completo de credenciales está en el [inventario de servicios](05-inventario-servicios-usuarios-grupos.md).

### 1.3 Quién hace qué

| Área | Responsable | Suplente |
|---|---|---|
| Proxmox, Linux, clúster, SQL Server, web, SFTP, DHCP, Bareos | Max | Oriol |
| AD, DNS, GPO, ficheros, clientes | Oriol | Max |

Toda intervención (prevista o por incidencia) se apunta en la [bitácora](../gestion/bitacora.md): qué pasó, a qué hora, qué se hizo y cómo se comprobó.

---

## 2. Operación diaria

### 2.1 Arranque

Los servidores solo se encienden en horario de proyecto (o fuera de él con permiso del profesor). No arrancan solos (`onboot 0`, decisión del 30/11).

1. Shell de Proxmox (PROC), arranque en orden (DC → BKP → FS → LNX, con esperas):

```bash
pvesh create /nodes/PROC/startall --force 1 --vms 123,124,130,131,125,126,128,129
```

2. Cuando los servidores estén en marcha, los clientes (si hacen falta):

```bash
qm start 132 && qm start 133
```

3. Comprobaciones de arranque (apartado 2.3). Como mínimo: `pcs status` sin errores, AG `HEALTHY`, portal por la VIP con `200` y `repadmin /replsummary` sin errores.

**Por qué este orden:** el resto depende del DNS y de AD (DC primero); BKP01 aporta el tercer voto del clúster, así que arranca antes que LNX01 y LNX02.

**Arranque en frío del AG:** si `pcs status` muestra `ag_cluster` con fallos y SQL Server rechaza promover una réplica (error **41142**, base de datos sin sincronizar), es la protección del RPO 0. Se limpia el fallo y Pacemaker promueve la réplica correcta:

```bash
sudo pcs resource cleanup ag_cluster
```

### 2.2 Apagado

1. **Martes: no apagar antes de las 16:55** (copia completa programada a las 16:45). **Jueves: no apagar antes de que terminen las copias de las 18:30** (`sudo bconsole <<< "status director"` sin trabajos en marcha).
2. DC01: comprobar que no hay una copia de `wbadmin` en curso:

```powershell
wbadmin get status
```

3. **Los Windows se apagan desde dentro**, en este orden: clientes, FS02, FS01, DC02 y DC01 (escritorio remoto o consola, PowerShell como administrador):

```powershell
shutdown /s /t 0
```

Comprobar en Proxmox que cada VM queda `stopped` antes de seguir. **Por qué (hallazgo del 4/12):** los Windows no tienen el agente QEMU y no hacen caso a la señal de apagado de Proxmox (`qm shutdown 123` no apagó DC01 en 5 minutos); `stopall` acaba apagándolos a la fuerza al agotar la espera, y al arrancar DC02 y FS01 avisaron de un «apagado inesperado» (evento 6008). En un DC eso puede dañar la base de datos de AD. Mejora: instalar el agente QEMU (`virtio-win-guest-tools`) en los Windows.

4. Parar el clúster desde cualquier nodo Linux (para que apagar la réplica principal no provoque una conmutación):

```bash
sudo pcs cluster stop --all
```

5. Apagar el resto (los Linux; los Windows ya están parados) en orden inverso:

```bash
pvesh create /nodes/PROC/stopall --vms 123,124,130,131,125,126,128,129
```

### 2.3 Comprobación de salud

| Qué | Dónde | Comando | Resultado correcto |
|---|---|---|---|
| VMs | PROC | `qm list` | Las 10 VMs `running` (8 servidores + clientes si se usan) |
| *Thin pool* | PROC | `lvs` | `Data%` de `data` por debajo del 80 % |
| Clúster | LNX01/LNX02/BKP01 | `sudo pcs status` | 3 nodos `Online`, `ag_cluster` `Promoted` en lnx01 o lnx02, `virtualip` y `apache` en el mismo nodo, sin *Failed Resource Actions* |
| Quórum | LNX01 | `sudo corosync-quorumtool -s` | `Quorate: Yes`, 3 votos |
| *Fencing* | LNX01 | `sudo pcs stonith status` | `fence-proxmox` `Started` |
| AG | Cualquier Linux | `sqlcmd -S 192.168.202.27 -U sa -C -W -Q "SELECT ar.replica_server_name, rs.role_desc, rs.connected_state_desc, rs.synchronization_health_desc FROM sys.availability_replicas ar JOIN sys.dm_hadr_availability_replica_states rs ON ar.replica_id = rs.replica_id;"` | lnx01 y lnx02 `CONNECTED` y `HEALTHY`, una `PRIMARY` |
| Web | PROC | `curl -s -o /dev/null -w "%{http_code}\n" http://192.168.202.27/portal/` | `200` |
| SFTP | PC de administración | `sftp sara.hidalgo@cibernova.local@192.168.202.27` | Entra y `ls` muestra `datos` |
| Sincronización web/SFTP | Nodo con la VIP | `sudo tail -n 5 /var/log/web-sync.log` | Vacío (sin errores) |
| DHCP | LNX01 | `curl -s -X POST -H "Content-Type: application/json" -d '{"command":"ha-heartbeat"}' http://10.10.10.28:8000/` | `"state": "hot-standby"` |
| Copias | BKP01 | `sudo bconsole <<< "list jobs last"` | Últimos trabajos con estado `T` |
| Calendario | BKP01 | `sudo bconsole <<< "status scheduler days=8"` | Copias del martes y del jueves programadas |
| Director en espera | BKP02 | `sudo cat /srv/bareos/standby/ultima-sincronizacion.txt` | Hora de hace menos de 30 min (si BKP01 lleva más de 30 min encendida) |
| AD | DC01 | `repadmin /replsummary` | 0 errores en las dos direcciones |
| AD (completo) | DC01 | `dcdiag /q` | Sin errores nuevos |
| DFS | FS01 | `Get-DfsnFolder -Path "\\cibernova.local\empresa\*" \| ForEach-Object { Get-DfsnFolderTarget -Path $_.Path }` | Todos los destinos `Online`; FS02 `global-low` |
| DFS-R | FS01 y FS02 | `Get-Service DFSR` | `Running` |
| Hora | DC02, FS01, FS02 | `w32tm /query /source` | `DC01.cibernova.local` |
| Linux en el dominio | Cualquier Linux | `realm list` | `kerberos-member` y `g_admin_sistemas@cibernova.local` en `permitted-groups` (en LNX01 y LNX02, también `g_sftp@cibernova.local`) |
| Canal seguro | FS01, FS02, clientes | `Test-ComputerSecureChannel` | `True` |

---

## 3. Procedimientos de mantenimiento

### 3.1 Conmutación manual de la base de datos, la web y el SFTP

Siempre con Pacemaker, **nunca** con `ALTER AVAILABILITY GROUP ... FAILOVER` (con `CLUSTER_TYPE = EXTERNAL` la VIP se quedaría en el nodo equivocado).

```bash
sudo pcs resource move ag_cluster-clone lnx02 --promoted
```

Comprobar que no queda ninguna restricción temporal (esta versión de `pcs` la borra sola) y que la VIP y Apache han seguido a la réplica principal:

```bash
sudo pcs constraint location && sudo pcs status
```

Corte esperado: ≈ 30–35 s (medido el 26/11). No hay preferencia de nodo: después de una caída, la réplica principal se queda donde está.

### 3.2 Mantenimiento de un nodo Linux del clúster (actualizaciones, cambios de red)

Cambiar la red de un nodo del clúster (`netplan apply`, `networkctl reload`) puede borrar la VIP (incidencia del 27/11). Antes de cualquier cambio de red, reinicio o actualización:

```bash
sudo pcs node standby lnx01
```

Esperar a que `pcs status` muestre los recursos en el otro nodo, hacer el cambio y devolver el nodo:

```bash
sudo pcs node unstandby lnx01
```

BKP01 no puede quedarse fuera a la vez que otro nodo (se perdería el quórum). Para actualizar los tres nodos: de uno en uno, empezando por los que no tienen la réplica principal. **No actualizar a Ubuntu 26.04** aunque el sistema lo ofrezca (SQL Server 2025 necesita 24.04).

### 3.3 Firewall de los Linux

Las reglas están en [`configs/linux/ufw/reglas-ufw.md`](../../configs/linux/ufw/reglas-ufw.md). Un cambio en `ufw` se aplica de nodo en nodo, empezando por uno sin la réplica principal, y comprobando `sudo pcs status` después de cada uno (un error en los puertos de Corosync haría que Pacemaker reiniciara el nodo).

### 3.4 Altas de usuarios

1. DC01, con el CSV actualizado (crea la cuenta, los grupos y la contraseña inicial cifrada en `C:\CiberNova-Privado`):

```powershell
.\02-alta-usuarios.ps1 -RutaCsv C:\CiberNova\usuarios_cibernova.csv
```

2. FS01, carpeta personal, unidad H:, perfil y cuota. El alta son dos scripts: el 02 en DC01 (cuentas) y el 07 en FS01 (carpetas y cuotas), porque cada uno trabaja en su servidor (decisión del 3/12; unirlos queda como mejora). Primero en simulación:

```powershell
.\07-personales-cuotas-perfiles.ps1 -Simular
```

```powershell
.\07-personales-cuotas-perfiles.ps1
```

3. FS02, solo la cuota (las cuotas no se replican con DFS-R):

```powershell
.\07-personales-cuotas-perfiles.ps1 -SoloCuotas
```

4. Comprobar con `.\91-comprobar-usuarios.ps1` (DC01) y `.\96-comprobar-carpetas-permisos.ps1` (FS01 y FS02: 0 errores).

Los scripts son idempotentes: se pueden volver a ejecutar sin duplicar nada. Las bajas y los cambios de departamento (Anexo I, apartados 11 y 12) se harán con el script de movimientos de personal (AD-17) cuando lo indique el profesorado.

### 3.5 Alta de un usuario de SFTP

1. DC01: añadirlo al grupo y quitar «cambiar la contraseña en el siguiente inicio» (una cuenta solo SFTP no tiene terminal y no puede cambiarla):

```powershell
Add-ADGroupMember -Identity G_SFTP -Members nombre.apellido
```

```powershell
Set-ADUser nombre.apellido -ChangePasswordAtLogon $false
```

2. Nodo con la VIP (`ip -br addr | grep 192.168.202.27`), carpeta *chroot* (la copia al otro nodo la hace `sftp-sync` en un minuto):

```bash
U="nombre.apellido@cibernova.local"; sudo sss_cache -E && sudo install -d -o root -g root -m 755 "/srv/sftp/$U" && sudo install -d -m 700 "/srv/sftp/$U/datos" && sudo chown "$U": "/srv/sftp/$U/datos"
```

Los cambios de contraseña de estas cuentas se hacen siempre desde AD.

### 3.6 Cambios en la web

Los ficheros de la web se cambian **siempre en el nodo que tiene la VIP**: `web-sync.sh` copia cada minuto desde ese nodo al otro y sobrescribe lo que haya en el pasivo. `/etc/cibernova/web.ini` no se copia: si cambia, se edita a mano en LNX01 y LNX02.

### 3.7 Ampliar un disco

En caliente, sin parar la VM. Ejemplo, disco de datos de FS01 (+50 GB):

```bash
qm resize 125 sata1 +50G
```

Después, en Windows: Administración de discos → Extender volumen (o `Resize-Partition`). En Linux: `growpart` y `resize2fs` (o `lvextend -r`). Antes, comprobar el *thin pool* con `lvs`: hay más espacio asignado (≈ 1,94 TiB) que real (1,63 TiB).

### 3.8 Reparar el canal seguro de un equipo Windows

Síntoma: `Test-ComputerSecureChannel` → `False` (pasó con FS01 tras la importación, 30/11). Antes, comprobar IP fija, DNS (.23/.24) y hora. Después:

```powershell
$cred = New-Object System.Management.Automation.PSCredential("Administrador@cibernova.local", (Read-Host -AsSecureString "Contraseña"))
```

```powershell
Test-ComputerSecureChannel -Repair -Server dc01.cibernova.local -Credential $cred
```

---

## 4. Copias de seguridad

### 4.1 Qué se copia y cuándo

| Trabajo | Origen | Contenido | Cuándo |
|---|---|---|---|
| `backup-lnx01`, `backup-lnx02` | LNX01, LNX02 | `/etc`, `/root`, `/home`, `/usr/local/sbin`, `/var/www`, `/srv/sftp` y las copias de SQL Server (`/var/opt/mssql/backup`, hechas antes por `bareos-sql-backup.sh`) | Completa martes 16:45, incremental jueves 18:30 |
| `backup-bkp01` | BKP01 | `/etc` (toda la configuración de Bareos), `/root`, `/home`, `/usr/local/sbin` | Igual |
| `backup-fs01` | FS01 | `D:/datos` con VSS (conserva las ACL) | Igual |
| `BackupCatalog` | BKP01 | Catálogo de Bareos | Martes y jueves, después de los clientes |
| `backup-dc01` | DC01 | Estado del sistema (`D:\WindowsImageBackup`) | **Solo a mano** (apartado 4.3) |
| `copia-a-bkp02` | BKP01 → BKP02 | Lo que aún no tiene copia (regla 3-2-1): el *pool* lo pone la programación `CiberNova-Copia` (`Full` martes y jueves, `Incremental` jueves) | Al final de cada tanda (prioridad 15) |
| `copia-a-bkp02-inc` | — | **Desactivado** (`Enabled = no`, 4/12): duplicaba las copias de `copia-a-bkp02` (la programación ya incluye el *pool* `Incremental`) | — |
| `bareos-standby-sync` (cron) | BKP01 → BKP02 | `/etc/bareos` y volcado del catálogo para el Director en espera | Cada 30 min |

FS02 no tiene agente: es una réplica de FS01 por DFS-R.

### 4.2 Lanzar una copia a mano y comprobarla

```bash
sudo bconsole <<< $'run job=backup-fs01 level=Incremental yes\nwait\nlist jobs job=backup-fs01'
```

Estado `T` = correcta. `E`/`f` = error: ver el detalle con `sudo bconsole <<< "list joblog jobid=N"`. Si un agente no conecta, comprobar el firewall (9102 en el cliente desde .30 y .31; 9103 en BKP01 y BKP02 desde el cliente).

### 4.3 Copia de DC01 (manual)

Antes de una intervención importante en AD o antes del pentest de la Fase 3:

1. DC01 (tarda hasta 2 h la primera vez):

```powershell
wbadmin start systemstatebackup -backupTarget:D: -quiet
```

```powershell
wbadmin get versions -backupTarget:D:
```

2. BKP01, cuando `wbadmin` haya terminado:

```bash
sudo bconsole <<< $'run job=backup-dc01 level=Full yes\nwait\nlist jobs job=backup-dc01'
```

```bash
sudo bconsole <<< $'run job=copia-a-bkp02 yes\nwait'
```

### 4.4 Restaurar un fichero de FS01

Con `svc_backup` las restauraciones fallan («Acceso denegado»): el agente se pasa a LocalSystem solo mientras dura la restauración.

1. FS01:

```powershell
sc.exe config Bareos-fd obj= LocalSystem; Restart-Service Bareos-fd
```

2. BKP01: buscar la ruta exacta (el catálogo distingue mayúsculas: la carpeta es `datos`) y restaurar en su sitio:

```bash
sudo bconsole <<< "list files jobid=N" | grep nombre-del-fichero
```

```bash
sudo bconsole <<< $'restore client=fs01-fd fileset=CiberNovaFS01 where= file=D:/datos/ruta/exacta/fichero.ext yes\nwait'
```

3. FS01: comprobar el fichero (`Test-Path`, `Get-FileHash`, `icacls`) y **volver a `svc_backup`**: `services.msc` → *Bareos File Backup Service* → *Iniciar sesión* → `CIBERNOVA\svc_backup` → Reiniciar. Comprobarlo (la lista de `services.msc` no se refresca sola):

```powershell
Get-CimInstance Win32_Service -Filter "Name='Bareos-fd'" | Select-Object StartName, State
```

Resultado correcto: `CIBERNOVA\svc_backup`, `Running`.

### 4.5 Restaurar ficheros de un Linux

En otra carpeta, para comparar antes de sustituir nada:

```bash
sudo bconsole <<< $'restore client=lnx01-fd fileset=CiberNovaLinux where=/tmp/restaurado file=/ruta/exacta yes\nwait'
```

Para restaurar un trabajo completo: `restore jobid=N client=lnx01-fd where=/tmp/restaurado all done yes`. Comparar con `sha256sum` y copiar a su sitio.

### 4.6 Restaurar una base de datos de SQL Server

Las copias de SQL Server son ficheros `.bak` (`COPY_ONLY`) dentro de la copia de LNX01/LNX02.

1. Restaurar el `.bak` con el apartado 4.5 (`file=/var/opt/mssql/backup/<bd>.bak`) y copiarlo donde SQL Server pueda leerlo:

```bash
sudo install -o mssql -g mssql -m 640 /tmp/restaurado/var/opt/mssql/backup/cibernova_portal.bak /var/opt/mssql/backup/restaurar.bak
```

2. Ver los ficheros lógicos y restaurarla **con otro nombre** (probado el 27/11):

```bash
sqlcmd -S localhost -U sa -C -Q "RESTORE FILELISTONLY FROM DISK = N'/var/opt/mssql/backup/restaurar.bak';"
```

```bash
sqlcmd -S localhost -U sa -C -Q "RESTORE DATABASE cibernova_portal_restaurada FROM DISK = N'/var/opt/mssql/backup/restaurar.bak' WITH MOVE '<nombre_logico_datos>' TO '/var/opt/mssql/data/cibernova_portal_restaurada.mdf', MOVE '<nombre_logico_log>' TO '/var/opt/mssql/data/cibernova_portal_restaurada_log.ldf';"
```

(`<nombre_logico_datos>` y `<nombre_logico_log>`: la columna `LogicalName` que muestra `RESTORE FILELISTONLY`.) De ahí se recuperan las filas perdidas con `INSERT ... SELECT` por la VIP.

**Sustituir la base de datos del AG** [NO PROBADO]: quitarla del AG (`ALTER AVAILABILITY GROUP [sqlag_cibernova] REMOVE DATABASE ...` en la principal), restaurarla en la principal con `WITH REPLACE`, hacer una copia completa y volver a añadirla (`ADD DATABASE`, *seeding* automático a la secundaria). Solo si los datos del AG están dañados: ante la caída de un nodo, el AG no pierde datos.

---

## 5. Plan de recuperación

### 5.1 Objetivos

| Indicador | Objetivo | Medido |
|---|---|---|
| RPO base de datos ante la caída de un nodo | 0 | 0 (26/11 y 30/11: ninguna fila perdida) |
| RTO base de datos y web ante la caída de un nodo | < 1 min | ≈ 29–43 s |
| RPO web y SFTP ante la caída del nodo activo | 1 min (`web-sync`, `sftp-sync`) | — |
| RPO de las copias (ficheros, configuración) | 24 h en producción | **2 a 5 días** en el laboratorio (copias solo en horario de sesión; aceptado el 3/12) |
| RTO restauración de una carpeta | < 30 min | Minutos (27/11, 1/12, 2/12) |
| RTO reconstrucción de un servidor | < 4 h | No medido |

### 5.2 Escenarios

| # | Escenario | Qué pasa solo | Qué hay que hacer | Apartado |
|---|---|---|---|---|
| R-01 | Cae LNX01 o LNX02 | Pacemaker hace *fencing* del nodo, promueve la otra réplica y mueve VIP y Apache (≈ 36–43 s); Kea pasa al otro nodo si era el primario | Comprobar que el nodo vuelve (lo reinicia `fence_pve`) y se resincroniza | 5.3 |
| R-02 | Un nodo no vuelve o el *fencing* falla | Los recursos se quedan parados (protección contra dos principales) | Intervención manual | 5.4 |
| R-03 | Caen dos de los tres nodos del clúster | Sin quórum: Pacemaker para los recursos | Arrancar los nodos | 5.5 |
| R-04 | Cae Kea en un nodo | El otro sirve las concesiones (`partner-down`) | Arrancar Kea; vuelve solo a `hot-standby` | 5.6 |
| R-05 | Cae un DC | El otro autentica y resuelve | Arrancarlo y comprobar la replicación | 5.7 |
| R-06 | Se pierde DC01 para siempre | DC02 sigue funcionando, pero sin roles FSMO | Tomar los roles en DC02 y crear un DC nuevo | 5.8 |
| R-07 | Hay que recuperar AD de una copia (objetos borrados, corrupción) | — | Restaurar el estado del sistema | 5.9 |
| R-08 | Cae FS01 | Los clientes siguen por FS02 (referencias DFS) | Arrancarla; DFS-R sincroniza | 5.10 |
| R-09 | Se pierde FS01 para siempre | FS02 tiene todos los datos | Reconstruir FS01 | 5.11 |
| R-10 | Se borra o se daña un fichero | — | Restaurar con Bareos | 4.4, 4.5 |
| R-11 | Se daña una base de datos | — | Restaurar con Bareos | 4.6 |
| R-12 | Cae BKP01 (Director o almacenamiento) | El clúster sigue con LNX01 y LNX02 (2 votos de 3); no hay copias | Activar el Director en BKP02 | 5.12 |
| R-13 | Se pierde el host Proxmox | Todo cae | Reconstrucción completa | 5.13 |

### 5.3 R-01 · Cae un nodo Linux (automático)

Comprobar desde un nodo que sigue en marcha:

```bash
sudo pcs status && sudo pcs stonith history
```

Correcto: `reboot of lnx01 successful`, la réplica `Promoted` y la VIP en el otro nodo y, al cabo de 1–2 min, el nodo caído otra vez `Online` como secundaria. Comprobar el AG (apartado 2.3): las dos réplicas `HEALTHY`. Si quedan *Failed Resource Actions*: `sudo pcs resource cleanup`.

### 5.4 R-02 · Un nodo no vuelve o el *fencing* falla

1. En PROC: `qm status 128`. Si está parado: `qm start 128`.
2. Si el *fencing* falla (por ejemplo, la API de Proxmox no responde), Pacemaker no promueve la otra réplica: es lo correcto, porque no sabe si el nodo caído sigue escribiendo. Ver el motivo con `sudo pcs stonith history` y `sudo journalctl -u pacemaker --since "-15 min"`.
3. **Solo después de comprobar en Proxmox que la VM está realmente parada** (`qm status 128` → `stopped`), se le confirma a Pacemaker que el nodo está apagado:

```bash
sudo pcs stonith confirm lnx01
```

**Cuidado:** confirmar un nodo que sigue encendido puede dejar dos réplicas principales y perder datos.

### 5.5 R-03 · Caen dos nodos del clúster

Con un solo voto de tres no hay quórum y Pacemaker para todo (es lo esperado: evita que un nodo aislado actúe solo). Arrancar los nodos parados (`qm start 128`, `129` o `130`) y comprobar con `sudo pcs status`. Si el AG no promueve (error 41142): `sudo pcs resource cleanup ag_cluster`.

### 5.6 R-04 · Cae Kea

El nodo en espera toma las concesiones a los 30 s (`partner-down`). Arrancar Kea en el nodo caído y comprobar que los dos vuelven a `hot-standby` (≈ 1 min):

```bash
sudo systemctl start kea-dhcp4-server
```

Si caen los dos, los clientes de `vmbr1` conservan su IP hasta que caduca la concesión (1 h).

### 5.7 R-05 · Cae un DC

Los clientes y servidores usan el otro DNS. Si cae DC01, el emulador de PDC no está disponible: los cambios de contraseña tardan más en propagarse y la hora del dominio no se corrige hasta que vuelva. Arrancarlo y comprobar en el DC que estaba en marcha:

```powershell
repadmin /syncall /AdeP
```

```powershell
repadmin /replsummary
```

Si al arrancar `repadmin /replsummary` da el error **8524** («error en la consulta DNS»), suele ser que el DC arrancó antes de que respondiera el DNS del otro: comprobar con `Resolve-DnsName <GUID>._msdcs.cibernova.local` y forzar con `repadmin /syncall <DC> /Ade` (pasó el 4/12 en DC01; quedó en 0 errores).

**Nunca** encender una copia antigua de un DC (OVA de VirtualBox, instantánea): provocaría un *USN rollback*.

### 5.8 R-06 · Se pierde DC01 para siempre [NO PROBADO]

1. DC02: tomar los cinco roles FSMO:

```powershell
Move-ADDirectoryServerOperationMasterRole -Identity DC02 -OperationMasterRole SchemaMaster,DomainNamingMaster,PDCEmulator,RIDMaster,InfrastructureMaster -Force
```

2. DC02 pasa a ser la fuente de hora del dominio:

```powershell
w32tm /config /manualpeerlist:"hora.roa.es,0x8 es.pool.ntp.org,0x8" /syncfromflags:manual /reliable:yes /update
```

3. Limpiar el DC perdido: en *Usuarios y equipos de Active Directory*, borrar la cuenta de DC01 de `Domain Controllers` (Windows hace la limpieza de metadatos) y sus registros en DNS.
4. Clientes y servidores: quitar .23 de los DNS o dejarlo para el DC nuevo.
5. DC nuevo: **instalación limpia** (nunca un clon), unir y promocionar como DC adicional con DNS y catálogo global (procedimiento de DC02 en la [guía 07](07-guia-dominio-dc02-union.md)). Se le puede poner la IP .23 y otro nombre; si se reutiliza el nombre DC01, la limpieza del paso 3 tiene que haber terminado y replicado.
6. Volver a crear el disco D: de copias y el agente de Bareos (apartado 4.3 y [`LEEME-agente-bareos-windows.md`](../../configs/windows/bareos/LEEME-agente-bareos-windows.md)).

Mientras haya un DC sano, **es preferible a restaurar una copia**: AD está completo en DC02 por replicación.

### 5.9 R-07 · Restaurar AD desde el estado del sistema [NO PROBADO]

Solo si hay que volver atrás (objetos borrados por error, corrupción que se ha replicado). Probado hasta ahora: copia del estado del sistema y restauración de ficheros sueltos de la copia (2/12, SHA-256 idéntico); la restauración completa de AD no se ejecuta sobre el entorno en marcha.

1. Si el disco D: de DC01 no tiene la versión buscada, restaurar `D:\WindowsImageBackup` desde Bareos (trabajo `backup-dc01`, con el agente en LocalSystem).
2. DC01: arrancar en modo de restauración de servicios de directorio (DSRM) y reiniciar:

```powershell
bcdedit /set safeboot dsrepair
```

3. En DSRM (cuenta local de Administrador con la contraseña de DSRM): ver las versiones y restaurar la que toque con el identificador que muestra `get versions`:

```powershell
wbadmin get versions -backupTarget:D:
```

```powershell
wbadmin start systemstaterecovery -version:<identificador> -backupTarget:D: -quiet
```

4. Restauración **no autoritativa** (lo normal): al reiniciar, DC01 recibe de DC02 los cambios posteriores a la copia. Para recuperar objetos borrados hace falta una restauración **autoritativa** de esos objetos con `ntdsutil` antes de reiniciar.
5. Quitar el arranque en DSRM, reiniciar y comprobar la replicación:

```powershell
bcdedit /deletevalue safeboot
```

### 5.10 R-08 · Cae FS01

Los clientes pasan a FS02 por las referencias DFS (FS02 es el «último de todos los destinos»). Mientras el cliente detecta la caída, el Explorador se queda unos 40 s sin responder (probado el 4/12). Arrancar FS01 y comprobar que DFS-R vuelve a replicar (`Get-Service DFSR`, destinos `Online`) y que lo escrito en FS02 llega a FS01. Para que un cliente vuelva a FS01 sin esperar a que caduque la referencia (unos 30 min): Propiedades de la carpeta → DFS → **Borrar historial**. Mientras FS01 esté caída, nadie debe trabajar directamente en `\\FS01\...` ni en `\\FS02\...`: siempre por `\\cibernova.local\empresa`.

### 5.11 R-09 · Se pierde FS01 para siempre [NO PROBADO]

1. FS02 tiene todos los datos y permisos (DFS-R). Comprobar el acceso desde un cliente.
2. FS01 nueva: instalación limpia, mismo procedimiento que FS02 (memoria técnica, apartado 2.7): dominio (OU Servidores), disco D: de 150 GB, roles, recursos compartidos, servidor del espacio de nombres y miembro de los grupos de replicación **con FS02 como miembro principal** (es la que tiene los datos).
3. Volver a dar a FS01 la prioridad en las referencias cuando la replicación inicial termine.
4. Cuotas con `07-personales-cuotas-perfiles.ps1 -SoloCuotas` y agente de Bareos con `svc_backup`.
5. Si FS02 también estuviera dañada: restaurar `D:/datos` completo desde Bareos (con VSS, conserva las ACL) en la FS01 nueva antes del paso 2.

### 5.12 R-12 · Cae BKP01: activar el Director en BKP02

Probado el 30/11 (sin apagar BKP01). BKP02 tiene en `/srv/bareos/standby` la configuración del Director y el catálogo de hace como mucho 30 min.

1. Asegurarse de que el Director de BKP01 **no** está en marcha (dos Directores lanzarían las copias dos veces). Si BKP01 sigue viva: `sudo systemctl stop bareos-director`.
2. BKP02, copia de seguridad de la configuración propia:

```bash
sudo cp -a /etc/bareos /root/etc-bareos-bkp02-antes-$(date +%F)
```

3. Configuración del Director de BKP01:

```bash
sudo rsync -a --delete /srv/bareos/standby/bareos/bareos-dir.d/ /etc/bareos/bareos-dir.d/ && sudo cp /srv/bareos/standby/bareos/bconsole.conf /etc/bareos/bconsole.conf && sudo chown -R bareos:bareos /etc/bareos/bareos-dir.d /etc/bareos/bconsole.conf
```

4. Catálogo (si ya existe la base de datos de una prueba anterior, se borra primero):

```bash
sudo -u postgres dropdb --if-exists bareos
```

```bash
sudo -u postgres psql -tc "SELECT 1 FROM pg_roles WHERE rolname='bareos'" | grep -q 1 || sudo -u postgres psql -q -c "CREATE ROLE bareos LOGIN;"
```

```bash
sudo -u postgres createdb -O bareos -E SQL_ASCII -l C -T template0 bareos && sudo zcat /srv/bareos/standby/catalogo-bareos.sql.gz | sudo -u postgres psql -q -d bareos -v ON_ERROR_STOP=1
```

5. Comprobar y arrancar:

```bash
sudo -u bareos bareos-dir -t && sudo systemctl enable --now bareos-director
```

```bash
echo -e "status director\nlist jobs\nlist volumes" | sudo bconsole
```

6. Restaurar desde las copias de BKP02: `list jobs` → los trabajos de tipo `C` (copia) están en `CopiaBKP02-*`; se restaura con su `jobid` (`restore jobid=N client=... where=... all done yes`), como en la PR-06. Los agentes ya admiten conexiones desde .31 (9102) y BKP02 admite el 9103 desde los clientes.
7. Mientras BKP01 no vuelva, las copias nuevas que usen su almacenamiento (`File`, .30) fallarán: solo hay copias en BKP02 (pool `Copia-BKP02`). El clúster Pacemaker sigue con quórum (2 de 3 votos), pero sin margen: si cae otro nodo, se para.
8. Al recuperar BKP01: parar y deshabilitar el Director de BKP02 (`sudo systemctl disable --now bareos-director`) **antes** de arrancar el de BKP01, y llevar a BKP01 el catálogo de BKP02 si se hicieron trabajos durante la caída (`pg_dump` en BKP02 y carga en BKP01) [NO PROBADO].

### 5.13 R-13 · Se pierde el host Proxmox [NO PROBADO]

Es el punto único de fallo aceptado (un solo servidor físico; en producción irían tres hosts en clúster). BKP02 está en el mismo host, así que **hoy una pérdida total del host pierde también las copias** (HV-09: copia de las VMs fuera del host pendiente de un disco externo o almacenamiento del centro). Reconstrucción:

1. Proxmox según la [guía del hipervisor](02-guia-instalacion-hipervisor.md).
2. Servidores en el orden del diseño (DC → BKP → FS → LNX) siguiendo la memoria técnica y los ficheros de `configs/` y `scripts/` del repositorio.
3. Datos desde una copia fuera del host, si existe.

Fallos parciales del host: un disco del RAID 10 → lo cubre la controladora (cambiar el disco); un corte de corriente → arranque normal (apartado 2.1) y comprobaciones de salud.

---

## 6. Pruebas de recuperación realizadas

| Prueba | Fecha | Qué se hizo | Resultado |
|---|---|---|---|
| *Fencing* | 23/11 | `pcs stonith fence lnx02` | LNX02 reiniciada por `fence@pve`; quórum mantenido; vuelve en < 2 min |
| PR-04 BBDD | 26/11 | `qm stop 128` con LNX01 principal | ≈ 36 s sin servicio, 0 filas perdidas |
| Conmutación de la cadena web | 26/11 | `pcs resource move` | ≈ 29 s, 0 filas perdidas |
| Restauración Linux y SQL Server | 27/11 | Restauración de ficheros y del `.bak` en otra base de datos | SHA-256 idénticos; 36 filas, igual que en el AG |
| PR-06 | 27/11 | Restauración desde BKP02 con el almacenamiento de BKP01 parado | 2.225/2.225 ficheros, SHA-256 idénticos |
| PR-05 DHCP | 30/11 | Kea parado en LNX01 | LNX02 da la misma IP; vuelta a `hot-standby` |
| PR-04 web y SFTP | 30/11 | `qm stop 128` con LNX01 activo | ≈ 43 s sin web; SFTP por la VIP con sus datos |
| Director en espera | 30/11 | Activación en BKP02 | 11 trabajos y volúmenes de los dos almacenes visibles |
| Restauración FS01 | 1/12 | Fichero de `RRHH\Nominas` y de `Comun` con LocalSystem | Mismo SHA-256 y mismos permisos |
| Restauración DC01 | 2/12 | Fichero de la copia del estado del sistema | SHA-256 idéntico |
| PR-02 caída de AD/DNS | 4/12 | DC01 apagado con `shutdown /s` | CLI01 inicia sesión con `LOGONSERVER` = `\\DC02`, resuelve DNS y abre DFS; SSSD de LNX01 pasa a dc02; al volver, `repadmin` 0 errores |
| PR-03 caída de ficheros | 4/12 | FS01 apagado con `shutdown /s` | CLI01 pasa a `\\FS02\Comun$` (≈ 40 s) y crea un fichero en `Intercambio`; al volver FS01, el fichero está replicado y el cliente vuelve a FS01 |

Las capturas de cada prueba están en la memoria del proyecto (`docs/Proyecto-memoria.pdf`).

---

## 7. Limitaciones conocidas

- **Un solo host físico y una sola tarjeta de red con cable**: riesgo aceptado (diseño, apartado 7).
- **Copias solo en horario de sesión**: RPO de 2 a 5 días; la base de datos no depende de ellas para su disponibilidad (AG con RPO 0).
- **Copias en el mismo host**: BKP02 simula otra sede, pero está en el mismo servidor físico.
- **Restauraciones de FS01 con LocalSystem**: hay que acordarse de volver a `svc_backup` (apartado 4.4). Mejora: cuenta gMSA.
- **Contraseñas de laboratorio**: se cambian todas al empezar la Fase 3 y se guardan en un gestor.
- **Certificados autofirmados** (Proxmox con `ssl_insecure=1` en el *fencing*, SQL Server con `TrustServerCertificate=yes`): Fase 3.
- **Evaluación de Windows Server 2025**: caduca hacia el 9/05/2027 (`slmgr /dlv`, `slmgr /rearm`).
