# Documento de diseño de la infraestructura – Fase 1

**Proyecto:** Plan de modernización tecnológica de CiberNova Solutions
**Equipo:** Grupo 3 – Max (Linux) · Oriol (Windows)
**Versión:** 0.19 (borrador) · 04/12/2026 · Max (3/12): segmentación con VLAN y OPNsense como diseño para la Fase 3 (3.11), recursos, RTO y RPO confirmados · Max (4/12): un solo trabajo de copia a BKP02 (3.10), OPNsense valorado de nuevo y descartado antes del cierre (3.11), apagado de los Windows desde dentro (10), opción de copia de las VMs en el *thin pool* (12) · v0.18 (borrador) · 02/12/2026 · Oriol (1/12): clientes también en `vmbr1` con IP de Kea (3.4) · Max (1–2/12): copias de los Windows: FS01 con VSS y `svc_backup`, DC01 con el estado del sistema en un disco propio y copia manual, LocalSystem para restaurar y en DC01, copia de las incrementales a BKP02 (3.10, 6, 9, riesgos) · v0.17 (borrador) · 30/11/2026, noche (Max) · DNS del dominio en los Linux con `systemd-resolved` y riesgo del nombre de dominio repetido (3.3, 11), SFTP con `G_SFTP` y *chroot* (3.7), prueba del Director en espera y 9102 desde BKP02 (3.10), orden de arranque real y *thin pool* (6, 10), pruebas de caída de DHCP, web y SFTP (7, 9.3) · v0.16 (borrador) · 27/11/2026, noche · **V22 definitiva (fusión del 28/11).** Max: DHCP en red aislada `vmbr1` con Kea HA (3.4, 5), Portal CiberNova como aplicación web y WEB-03 (3.6), SFTP con mismas claves y rsync (3.7), Bareos: calendario, copia a BKP02, PR-06 y Director en espera (3.10, 7, 9), dimensionamiento real (6), riesgos nuevos · v0.15 (borrador) · 27/11/2026 · DHCP en la red aislada `vmbr1` (Oriol; 3.4, 5, 7, riesgos) · v0.14 (borrador) · 27/11/2026 · Ficheros y permisos (Oriol, 26/11): FS01 con prioridad `GlobalLow`, permisos AGDLP aplicados, carpetas personales, cuotas, perfiles móviles en DFS, GPO de unidades y de redirección por grupo (3.8, 8.2) · v0.13 (borrador) · 27/11/2026 · Sesión 4 Linux: conmutación del AG probada y tiempos medidos (3.5, 7, 9.3), Apache en Pacemaker con la VIP (opción A, 3.6), usuario `web_cibernova`, firewall `ufw` en los Linux (3.11) y riesgos nuevos · v0.12 (borrador) · 24/11/2026 · FS02 como segundo servidor del espacio de nombres y DFS-R (un grupo por carpeta, FS01 principal) · v0.11 (24/11): AG `sqlag_cibernova`: autenticación por certificado, *endpoint* `WITNESS` en BKP01, `pacemakerLogin` de mínimo privilegio, VIP .27 con colocación y orden · v0.10 (23/11) · FS01: disco de datos de 150 GB justificado, recursos reales, cuatro recursos compartidos y permisos de recurso frente a NTFS · v0.9 (23/11): Clúster Pacemaker de 3 nodos sin qdevice; fencing con usuario de Proxmox de mínimo privilegio · v0.8 (19/11): BKP02 creada desde la instantánea `base-limpia` (sin SQL Server) · v0.7 (19/11): Los DC no se reenvían entre sí (DC02 promovido) · v0.6 (19/11): Reenviadores corregidos a 8.8.8.8 y 1.1.1.1 · v0.5 (18/11): Datos reales del host, LNX01 en Proxmox, un solo dominio, todas las máquinas en el dominio, configuración del DNS (reenviadores por la intercepción DNS del aula) y GPO de seguridad

> Este documento recoge el análisis de necesidades, las decisiones técnicas con sus alternativas y el diseño de la infraestructura de la Fase 1. Es un documento vivo: cada cambio queda registrado en el historial de Git y, si supone un desfase, en la [bitácora](../gestion/bitacora.md).

---

## Índice

1. [Análisis de necesidades](#1-análisis-de-necesidades)
2. [Enfoque del laboratorio](#2-enfoque-del-laboratorio)
3. [Decisiones tecnológicas](#3-decisiones-tecnológicas)
4. [Arquitectura](#4-arquitectura)
5. [Plan de direccionamiento y nombres](#5-plan-de-direccionamiento-y-nombres)
6. [Inventario de máquinas y dimensionamiento](#6-inventario-de-máquinas-y-dimensionamiento)
7. [Redundancia y análisis de puntos únicos de fallo](#7-redundancia-y-análisis-de-puntos-únicos-de-fallo)
8. [Diseño de identidades (resumen)](#8-diseño-de-identidades-resumen)
9. [Estrategia de copias de seguridad](#9-estrategia-de-copias-de-seguridad)
10. [Arranque y apagado del laboratorio](#10-arranque-y-apagado-del-laboratorio)
11. [Riesgos](#11-riesgos)
12. [Pendientes](#12-pendientes)

---

## 1. Análisis de necesidades

### 1.1 Situación de partida (briefing de Dirección)

- Crecimiento del 300 % en 3 años; 89 empleados en 3 sedes (Barcelona, Madrid, Valencia) y 10 departamentos.
- Servidores físicos aislados, copias manuales y ninguna monitorización.
- Clientes de sectores regulados (sanitario y financiero) que exigen seguridad y disponibilidad para renovar contrato.

### 1.2 Requisitos

| Origen | Requisito | Cómo se cubre |
|---|---|---|
| Dirección | Infraestructura **redundante, sin puntos únicos de fallo** | Todos los servicios en parejas de VMs (apartado 7) |
| Dirección | Toda decisión justificada por escrito | Apartado 3 de este documento y bitácora |
| Dirección | Documentación viva en Git | Repositorio del grupo, conventional commits |
| Enunciado F1 | Identidades, DNS, DHCP, web, FTP/SFTP, BBDD, ficheros con DFS, usuarios/permisos, backups | Apartados 3–9 |
| Anexo I | Alta de usuarios por script idempotente desde CSV, modelo AGDLP, ABE, perfiles, cuotas, auditoría | Apartado 8 e Inventario de servicios, usuarios y grupos |
| Anexo I | `svc_backup` lee toda la estructura sin inicio de sesión interactivo | Apartado 9 |
| Normas del centro | Servidores encendidos solo en horario de proyecto; apagado brusco posible | Apartado 10 |
| Fase 2 (previsión) | La IA trabajará con métricas y logs de la infraestructura | Logs centralizables; IPs .32/.33 reutilizables (apartado 12) |

---

## 2. Enfoque del laboratorio

- **Proxmox VE se usa solo como plataforma de virtualización.** Cada VM se trata como si fuera un servidor físico definitivo de CiberNova.
- **La redundancia se diseña entre parejas de VMs.** En producción, cada miembro de una pareja estaría en un host físico distinto (idealmente, 3 hosts Proxmox en clúster).
- **El único host físico es un riesgo aceptado** y mitigado (RAID 10 por hardware, copias en dos servidores, procedimiento de recuperación). Ver apartado 11.
- **Las VMs se construyen en VirtualBox y se importan en Proxmox como OVA.** Se decidió así después de no poder instalar Windows Server directamente en Proxmox (ver [guía del hipervisor](02-guia-instalacion-hipervisor.md#8-incidencias-durante-la-instalación) y [memoria técnica](03-memoria-tecnica.md#2-método-de-construcción-virtualbox--ova--proxmox)). Permite además avanzar fuera del horario del aula.

---

## 3. Decisiones tecnológicas

Cada decisión indica la opción elegida, las alternativas consideradas y el motivo.

### 3.1 Plataforma de virtualización: **Proxmox VE 9.x**

| Alternativa | Por qué no |
|---|---|
| VMware ESXi | Licencia de pago desde la compra por Broadcom; el centro prioriza software libre |
| XCP-ng | Válida, pero con menos documentación y comunidad en castellano; el equipo ya conoce Proxmox |
| Hyper-V | Requiere licencia de Windows Server en el host; mezcla hipervisor y servicios |

**Motivo:** libre, sin coste de licencias (motivo principal), gestión centralizada desde la interfaz web, posibilidad de crecer en clúster, basado en Debian/KVM, API (útil para el fencing de Pacemaker) y gran comunidad.

Instalación: sistema de archivos ext4 sobre el RAID 10 por hardware (`/dev/sda`), almacenamiento de VMs en `local-lvm` (LVM-thin), repositorios *No-Subscription* configurados con el script *PVE Post Install*. Detalle en la [guía del hipervisor](02-guia-instalacion-hipervisor.md).

### 3.2 Ecosistema: **mixto (Windows + Linux)**

- **Windows Server 2025** para AD DS, DNS y ficheros: el Anexo I está pensado para Active Directory (AGDLP, ABE, perfiles móviles y obligatorios, GPO, FSRM, horarios de inicio de sesión, auditoría de acceso). Hacerlo con Samba AD supondría reproducir a mano funciones que Windows ofrece de forma nativa.
- **Ubuntu Server 24.04 LTS** para web, BBDD, DHCP y backups: libre, ligero, con soporte LTS hasta 2029 y la versión soportada por SQL Server 2025 (desde la CU1). Se eligió frente a Debian por comodidad y familiaridad del equipo.

### 3.3 Identidades y DNS: **Active Directory + DNS integrado**

- Dominio: `cibernova.local` · NetBIOS: `CIBERNOVA`.
- Dos controladores de dominio (DC01, DC02), ambos catálogo global y DNS integrado en AD.
- **Un solo dominio (decidido 17/11/2026).** Alternativa descartada: un dominio por sede o dos dominios. Motivos: el Anexo I pide una única plantilla y una única estructura de carpetas para las tres sedes; la redundancia la dan los **dos DC del mismo dominio**; las sedes se representan con OU y atributos (y, si hiciera falta, Sitios de AD); la frontera de seguridad real de AD es el bosque, así que un segundo dominio añade confianzas, grupos duplicados y 4 DC sin aislar de verdad.
- **Todas las máquinas en el dominio (decidido por Max, 17/11/2026):** DC02 como segundo DC; FS01, FS02 y clientes como miembros; LNX01, LNX02, BKP01 y BKP02 con **realmd + SSSD** (alternativas descartadas: Linux con cuentas locales, por tener dos sistemas de identidades; Samba/winbind, más complejo). En los Linux solo inicia sesión `G_Admin_Sistemas` y se conserva una cuenta local de emergencia; los servicios del clúster no dependen del dominio para arrancar. Host Proxmox: **no se une** (dependencia circular; decisión de Max, 3/12). Procedimiento: [guía 07](07-guia-dominio-dc02-union.md).
- **Configuración del DNS:** zonas integradas en AD (se replican a DC02), solo actualizaciones seguras, sin transferencias de zona, zona inversa 192.168.202.0/24, reenviadores, registros fijos de los Linux y nombres de servicio hacia la VIP. **Reenviadores 8.8.8.8 (Google) y 1.1.1.1 (Cloudflare)** (18/11/2026; corregido el 18/11 a las 17:35, antes se había anotado 1.1.1.1 y 9.9.9.9): la red del aula intercepta el DNS y no permite la resolución propia desde los servidores raíz, que era la opción preferida. Dos proveedores distintos para tener redundancia. **Los DC no se reenvían entre sí** (19/11): evita bucles y dependencia mutua; los dos tienen las mismas zonas y cada uno sale a Internet por su cuenta. Justificación de cada punto en la [memoria técnica, apartado 3.3](03-memoria-tecnica.md).
- **DNS del dominio en los Linux (30/11, Max):** fichero aparte de `systemd-resolved` (`/etc/systemd/resolved.conf.d/cibernova.conf`: `DNS=192.168.202.23 192.168.202.24`, `Domains=~cibernova.local`). Las consultas de `cibernova.local` (incluidos los SRV de Kerberos y LDAP) van a los DC y el resto sigue con los DNS públicos del netplan. **Alternativa descartada:** cambiar los DNS de `ens18` en netplan, que el 27/11 borró la VIP .27 (habría que poner cada nodo en *standby*). Ventaja añadida: si caen los dos DC, los Linux siguen resolviendo Internet.
- **Linux unidos (30/11):** `realm join -v` a `OU=Servidores` en LNX01, LNX02, BKP01 y BKP02 (`realm deny --all` + `realm permit -g g_admin_sistemas@cibernova.local`, sudo para ese grupo en `/etc/sudoers.d/`). SSSD calcula `uid`/`gid` a partir del SID, así que coinciden en todos los nodos (necesario para que `rsync` mantenga los dueños del SFTP).
- **Nombre de dominio repetido en el aula:** otros grupos usan también `cibernova.local` en la misma red /22. No interfiere mientras cada máquina pregunte a nuestros DNS (los DC solo devuelven sus propios registros, y dos dominios con el mismo nombre tienen SID y claves distintos). Se comprueba la IP del DC en cada unión (`realm join -v` → .23). El nombre NetBIOS puede repetirse (avisos en el registro); desactivar NetBIOS es un endurecimiento de la Fase 3.
- **Nota sobre `.local`:** es un sufijo reservado para mDNS (RFC 6762). Se mantiene por decisión del equipo; para evitar conflictos, en los Ubuntu no se instala `avahi`/`libnss-mdns`. En producción se recomendaría un subdominio de un dominio propio (p. ej. `ad.cibernova.es`).

### 3.4 DHCP: **ISC Kea en HA (hot-standby)**

| Alternativa | Por qué no |
|---|---|
| ISC DHCP (dhcpd) | Fin de mantenimiento desde 2022 |
| DHCP de Windows Server (failover) | Válido, pero el equipo decidió repartir los servicios de red en Linux para equilibrar la carga entre plataformas |

**Particularidad:** la red del aula ya tiene un DHCP, y uno nuestro repartiría IP a los equipos del centro y los dejaría sin red.

**Decisión (27/11, Oriol; subred aceptada por Max): DHCP en una red aislada.** Se usa `vmbr1`, un puente de Proxmox sin tarjeta física (lo que pasa en esa red no sale del servidor), con la red **10.10.10.0/24**. LNX01 y LNX02 tienen una segunda tarjeta (`ens19`, VirtIO) con 10.10.10.28 y 10.10.10.29, configurada en un fichero de netplan aparte (`60-vmbr1.yaml`), sin puerta de enlace ni DNS.

| Alternativa | Por qué no |
|---|---|
| Kea en la red del aula con *pool* solo para clientes conocidos (diseño inicial) | Sigue siendo un DHCP en una red compartida y dependía del permiso del profesorado |
| Clientes CLI01/BCN-RECEPCION en `vmbr1` con puerta de enlace NAT (VIP 10.10.10.1 en Pacemaker) o tarjetas en `vmbr1` en los DC/FS | Más trabajo y riesgo (DC con dos tarjetas, NAT) para la Fase 1; queda como base de la segmentación de la Fase 3 |

- **Implementación (27/11, Max):** Kea 2.4.1 de Ubuntu (`kea-dhcp4-server` sin paquetes recomendados), escucha **solo en `ens19`**, *pool* 10.10.10.100–200, concesiones de 1 h, solo la opción `domain-name` (red cerrada). **Alta disponibilidad hot-standby**: LNX01 primario, LNX02 en espera; latido cada 10 s y relevo a los 30 s; `max-unacked-clients: 0` (prueba con un solo cliente). Los dos Kea se comunican con el **escuchador HTTP integrado** (8000/tcp en `ens19`), sin `kea-ctrl-agent` (un servicio menos; en Ubuntu pide una contraseña al instalarlo). Fichero: `configs/linux/kea/kea-dhcp4.conf` v1.1.
- **Kea fuera de Pacemaker:** tiene su propia alta disponibilidad (cada nodo con su servicio y su copia de las concesiones) y no usa la VIP.
- **Firewall:** 67/udp y 8000/tcp (solo desde el otro nodo) únicamente en `ens19`. Kea recibe el DHCP con *sockets raw*, que `ufw` no filtra: la protección real es que solo escuche en `ens19`.
- **Clientes:** CLI01 y BCN-RECEPCION siguen en la red del aula con IP fija (.32, .33) y en el dominio. **1/12 (Oriol):** además tienen una segunda tarjeta en `vmbr1` que recibe IP de Kea (10.10.10.100 y .101), sin puerta de enlace ni DNS y sin registro en el DNS del dominio; así el DHCP se demuestra también con equipos del dominio. El DHCP se demuestra con una **VM de prueba** en `vmbr1` (contenedor LXC 199, que se guarda parado para la demo: decisión de Max, 3/12), que no se une al dominio (no llega a los DC): **excepción temporal** a la regla de dominio único; se borra después de la prueba.
- **Procedimiento:** cualquier cambio de red en LNX01/LNX02 se hace con el nodo en `pcs node standby` (incidencia del 27/11: `networkctl reload` reconfiguró `ens18` y borró la VIP durante ≈ 3 s).

### 3.5 Base de datos: **SQL Server 2025 Enterprise Developer – Always On AG**

| Alternativa | Por qué no |
|---|---|
| MariaDB Galera | Válida y libre; se descarta para trabajar con un motor empresarial habitual en clientes del sector financiero y sanitario |
| PostgreSQL + Patroni | Requiere etcd/Consul adicional |
| SQL Server en Windows (WSFC) | Necesitaría 2 VMs Windows más y licencias de evaluación adicionales |

- **Licencia:** Enterprise Developer es gratuita y tiene toda la funcionalidad de Enterprise, pero **solo para desarrollo y pruebas**. Se justifica por tratarse de un laboratorio; en producción CiberNova adquiriría licencias Enterprise.
- **Alta disponibilidad:** Availability Group con commit síncrono entre LNX01 y LNX02, conmutación automática con **Pacemaker + Corosync**, **réplica de solo configuración** (SQL Server Express) en BKP01 como tercer voto, y **fencing con `fence_pve`** contra la API de Proxmox.
- **Implementación (24/11):** AG **`sqlag_cibernova`** (`CLUSTER_TYPE = EXTERNAL`; nombre distinto del listener `sqlag` para no confundir el grupo con la dirección de conexión). Las réplicas se autentican con un **certificado** (`dbm_certificate`, caduca el 31/12/2028) y no con cuentas del dominio, así el AG no depende de AD. *Endpoints* en el puerto **5022** con cifrado AES; en BKP01 el *endpoint* es `WITNESS` (único rol válido en Express). Pacemaker entra en SQL Server con **`pacemakerLogin`**, con permisos solo sobre el AG (`ALTER`, `CONTROL`, `VIEW DEFINITION`) y `VIEW SERVER STATE`, no con `sa`. Recurso `ag_cluster` (`ocf:mssql:ag`, promocionable) y VIP .27 (`IPaddr2`) con colocación `INFINITY` con la réplica principal y orden *promover → arrancar VIP*.
- **Pruebas (26/11):** base de datos `cibernova_pruebas` en el AG con *seeding* automático; conmutación manual con `pcs resource move ... --promoted` (nunca con `ALTER AVAILABILITY GROUP ... FAILOVER`, porque con `CLUSTER_TYPE = EXTERNAL` manda Pacemaker) y caída real de LNX01 (`qm stop`): *fencing*, promoción de LNX02 y VIP en LNX02 en **≈ 36 s, sin pérdida de datos**. **Sin preferencia de nodo** para la réplica principal (decisión de Max): con `prefers lnx01`, la vuelta de LNX01 tras una caída provocaría otro corte de unos 30 s. Los saltos de `IDENTITY` tras cada conmutación (caché de 1000 valores) se aceptan y se documentan.

### 3.6 Web: **Apache 2.4 (mpm_event + PHP-FPM)**

| Alternativa | Por qué no |
|---|---|
| nginx | Igual de válido; se elige Apache por familiaridad del equipo, soporte de `.htaccess` y módulos maduros |
| Apache con mod_php | Peor rendimiento y aislamiento que PHP-FPM |

- Conexión a SQL Server con el driver ODBC de Microsoft y la extensión `sqlsrv`/`pdo_sqlsrv`.
- Apache es un recurso de Pacemaker (`ocf:heartbeat:apache`): si el servicio falla, se mueve de nodo aunque la máquina siga viva.
- **Implementación (26/11, opción A, decisión de Max):** un solo Apache activo, siempre en el nodo de la VIP y de la réplica principal (colocación `INFINITY` con `virtualip`, orden VIP → Apache y `avoids bkp01`); `apache2` fuera del arranque de systemd; PHP-FPM activo en los dos nodos.

| Alternativa para Apache en el clúster | Por qué no |
|---|---|
| B. Apache clonado en LNX01 y LNX02 | Más reglas y dos Apache que vigilar para ganar ≈ 1 s: de los 35 s de una conmutación, Apache solo tarda 1 s en arrancar (22 s son la promoción del AG) |
| C. Apache fuera de Pacemaker (systemd) | Un Apache caído no se detectaría y la VIP podría quedarse en un nodo sin web (punto único de fallo escondido) |
| Recurso `systemd:apache2` | Solo comprueba que el servicio está arrancado; `ocf:heartbeat:apache` pide `server-status` y detecta un Apache colgado |

- **Acceso a la base de datos:** login de SQL Server **`web_cibernova`** con `db_datareader` y `db_datawriter` en su base de datos, creado en LNX01 y LNX02 **con el mismo SID** (los *logins* no viajan con el AG; con SID distintos el usuario quedaría huérfano tras conmutar). La web se conecta siempre a la **VIP**. Credenciales en `/etc/cibernova/web.ini` (`640 root:www-data`), fuera de la carpeta web. Mejora prevista: `svc_web` del dominio cuando estén los DC en Proxmox.
- **Aplicación (27/11, Max): web interna y sencilla, el Portal CiberNova.** El enunciado solo pide un servidor web; se elige una intranet porque el dominio es `.local`, no hay IP pública y la red es plana (exponer una web hacia fuera exigiría DMZ, proxy inverso y HTTPS con un certificado de confianza: Fase 3). Es una página para registrar, ver y cerrar incidencias del departamento de Sistemas (`index.php` v1.1 en `/var/www/html/portal`, `640 root:www-data`), con base de datos propia **`cibernova_portal`** en el AG (`cibernova_portal.sql` v1.0). `web_cibernova` solo tiene `SELECT`, `INSERT` y `UPDATE` sobre `dbo.incidencias`. Consultas preparadas, salida escapada, sin recursos externos. Cada incidencia guarda la réplica y el nodo web que la atendió (demostración de la alta disponibilidad).

| Alternativa de aplicación | Por qué no |
|---|---|
| Moodle (admite SQL Server) | Pesado; necesita una carpeta `moodledata` compartida entre los dos nodos (otro punto que redundar) |
| WordPress / Joomla | Solo MySQL/MariaDB (Joomla 4 ya no admite SQL Server): otra base de datos y otro clúster |
| Web estática | No usaría la base de datos |

- **Sin inicio de sesión propio en la Fase 1:** el acceso lo limita la red. Prevista la **autenticación contra el AD desde Apache (`mod_authnz_ldap`)** cuando los DC estén en Proxmox: la aplicación no guarda contraseñas.
- **Mismo código en los dos nodos (WEB-03, 27/11, Max):** `web-sync.sh` v1.0 copia `/var/www/html` cada minuto desde el nodo con la VIP al otro, con una clave restringida con `rrsync`. Los cambios se hacen siempre en el nodo activo; `web.ini` se mantiene a mano. Alternativas: `git pull` desde GitHub (credenciales en los servidores; el repositorio se cierra el 4/12) y copia a mano (los nodos pueden quedar distintos).

### 3.7 FTP/SFTP: **OpenSSH (SFTP con chroot)**

- Se elige SFTP frente a FTP/FTPS porque cifra credenciales y datos con un solo puerto (22) y no necesita software adicional.
- Usuarios enjaulados (`ChrootDirectory`) y limitados a `internal-sftp`.
- **Usuarios del dominio del grupo `G_SFTP`** (SFTP-02; grupo decidido el 30/11, opción A). Alternativas descartadas: un grupo de departamento existente (da acceso a quien no lo necesita o se queda corto) y todos los empleados (`G_Sede_*`, demasiada superficie). Las cuentas `adm.` siguen entrando por SSH para administrar.
- **Implementación (30/11):** `/etc/ssh/sshd_config.d/60-sftp-cibernova.conf` en LNX01 y LNX02: `Match Group g_sftp@cibernova.local`, `ChrootDirectory /srv/sftp/%u`, `ForceCommand internal-sftp -l INFO`, sin TTY ni redirecciones. Cada usuario tiene `/srv/sftp/<usuario>@cibernova.local` (de `root`, 755, exigencia de OpenSSH para el *chroot*) y dentro `datos` (del usuario, 700). Se entra siempre por la VIP .27. La carpeta se crea en el nodo activo (`sftp-sync` la copia; en el pasivo la borraría `--delete`).
- **Alta de usuarios SFTP:** sin *cambiar la contraseña en el siguiente inicio de sesión*. Una cuenta solo SFTP no tiene terminal y no puede cambiar una contraseña caducada (comprobado el 30/11); la contraseña se pone desde AD.
- **Registro:** los accesos quedan en el registro de `ssh`; las operaciones con ficheros (`-l INFO`) no, porque dentro del *chroot* no hay `/dev/log` (mejora pendiente).
- **Mismas claves de host SSH en LNX01 y LNX02** (27/11): el SFTP se usa por la VIP y, con claves distintas, el cliente vería una huella diferente tras cada conmutación (aviso de posible ataque). Alternativa descartada: un segundo `sshd` solo para la VIP.
- **Datos (`/srv/sftp`) copiados cada minuto** desde el nodo con la VIP al otro (`sftp-sync.sh` v1.0, clave restringida con `rrsync`): RPO del SFTP de 1 minuto (riesgo aceptado). Alternativas: DRBD (replicación en bloque, demasiado complejo) y lsyncd (otro servicio).

### 3.8 Ficheros: **Windows Server + DFS-N (dominio) + DFS-R + FSRM**

- Espacio de nombres de dominio `\\cibernova.local\empresa` con destinos en FS01 y FS02. **FS01 y FS02 son los dos servidores del espacio de nombres** (24/11): la raíz no depende de un solo servidor.
- **DFS-R con un grupo de replicación por carpeta** (Personales, Departamentos, Proyectos, Comun), coherente con los cuatro recursos compartidos; **FS01 como miembro principal** (manda en la replicación inicial), malla completa y replicación continua (dos servidores en la misma red). Probado el 24/11.
- DFS-R replica el contenido **y las ACL NTFS** entre los dos servidores.
- **DFS-R no bloquea ficheros abiertos:** para evitar conflictos de edición simultánea, FS01 tiene prioridad en las referencias (todos los clientes trabajan contra FS01; FS02 es la réplica en caliente y toma el relevo si FS01 cae). **Aplicado el 26/11:** destinos de FS02 como *Último de todos los destinos* (`GlobalLow`). Alternativa descartada: *Último de los destinos de igual costo* (`SiteCostLow`), que dejaría de garantizar el orden si se crean sitios de AD por sede.
- FSRM para cuotas (2 GB / 5 GB / 500 MB con aviso al 90 %); ABE en todos los recursos compartidos. **Aplicado el 26/11** (script 07): cuotas por carpeta personal con límite estricto, en FS01 **y en FS02** (las cuotas de FSRM son de cada servidor y no se replican). El aviso al 90 % queda como evento del servidor; avisar por correo necesitaría un servidor SMTP (**basta con el evento**: decisión de Max, 3/12; en producción se enviaría por correo).
- **Carpetas personales:** el usuario tiene Modificar directamente en su carpeta (única excepción a AGDLP, porque la carpeta es suya); SYSTEM y Administradores con control total para administrarla y copiarla; nadie más. La unidad H: se asigna en la cuenta de AD.
- **Perfiles móviles (Dirección y Comercial) en una quinta carpeta DFS, `Perfiles`**, con destinos FS01 y FS02 y la misma prioridad de FS01. **Justificación:** el perfil también debe sobrevivir a la caída de FS01, y Microsoft solo admite perfiles móviles sobre DFS-R si se usa un único destino a la vez, que es justo lo que garantiza la prioridad. Alternativa descartada: perfiles solo en FS01 (punto único de fallo).
- **Espacio de nombres en modo Windows Server 2008** (`Domain V2`), raíz en `C:\DFSRoots\empresa`, con ABE: el modo 2008 es el que permite ABE en el espacio de nombres (creado el 23/11 en FS01).
- **Cuatro recursos compartidos ocultos** en el disco de datos: `Personales$`, `Departamentos$`, `Proyectos$` y `Comun$`, uno por carpeta principal del Anexo I y cada uno como carpeta del espacio de nombres. **Justificación:** cada bloque se replica, se copia y se audita por separado, y un problema en uno no afecta a los demás; encaja con las unidades H:, G:, P: y S:. El `$` obliga a entrar por `\\cibernova.local\empresa` (la ruta redundante). Alternativa descartada: un solo recurso `Datos$` (una única replicación DFS-R para todo).
- **Permisos de recurso compartido abiertos y permisos reales en NTFS:** en el recurso, *Usuarios autentificados* con Control total (sin *Todos*); lo que puede hacer cada usuario lo deciden los permisos NTFS (matriz P-01 a P-44, modelo AGDLP). **Justificación:** una sola capa de permisos que mantener y sin sorpresas por la combinación de las dos (manda la más restrictiva). Alternativa descartada: permisos detallados también en el recurso (doble mantenimiento).
- **Disco de datos aparte de 150 GB (dinámico) en FS01 y FS02:** la suma de las cuotas personales del Anexo I es de **232 GB** (65 × 2 GB + 20 × 5 GB + 4 × 0,5 GB, según `usuarios_cibernova.csv`). Una cuota es un límite máximo, no un consumo previsto, así que se asigna menos (**sobreasignación**): unos 100 GB para carpetas personales, unos 30 GB para Departamentos, Proyectos y Común, y el resto de margen para el *staging* de DFS-R y para no pasar del 80-85 % de ocupación. Se amplía en caliente si hace falta (`qm resize` + `Resize-Partition`) y FSRM avisa al 90 % de cada cuota. Alternativas descartadas: 250 GB (reserva espacio que no se usará y aumenta la sobreasignación del *thin pool*) y 60 GB (menos de un tercio de las cuotas). Disco separado del de sistema para que, si se llena, Windows siga funcionando y para que DFS-R, FSRM y las copias con VSS trabajen sobre su propio volumen.

### 3.9 Alta disponibilidad Linux: **Pacemaker + Corosync**

- Gestiona en un único sitio la VIP, Apache y el AG de SQL Server, con restricciones de colocación (la VIP va siempre con la réplica primaria).
- Se descarta keepalived porque no sabe gestionar el AG de SQL Server; usar ambos duplicaría herramientas.
- Clúster `cibernova-g3`, comunicación unicast (knet, cifrada) para no interferir con otros grupos del aula.
- **Quórum: 3 nodos (LNX01, LNX02, BKP01), sin qdevice** (decidido el 23/11). La réplica de solo configuración del AG tiene que estar en un nodo del clúster (esquema de Microsoft para el AG en Linux), así que BKP01 es el tercer nodo y aporta el tercer voto. Un qdevice tendría que estar fuera del clúster y sería redundante. Alternativa descartada: 2 nodos + qdevice en BKP02 (BKP01 fuera del clúster, réplica de solo configuración sin sentido). BKP01 nunca aloja la réplica primaria (Express); la VIP y Apache llevan restricciones para no ir a BKP01.
- **Fencing:** `fence_pve` contra la API de Proxmox con el usuario `fence@pve` (rol propio con solo `VM.PowerMgmt` y `VM.Audit` sobre las tres VMs del clúster).

### 3.10 Copias de seguridad: **Bareos**

| Alternativa | Por qué no |
|---|---|
| Proxmox Backup Server | Depende del hipervisor; el diseño trata cada VM como un servidor físico |
| Borg / restic | Sin gestión centralizada ni agente Windows con VSS |
| UrBackup | Más sencillo pero con menos control de retenciones y copias encadenadas |

**Motivo:** libre, cliente-servidor, agente Windows con **VSS** (copia ficheros abiertos y **conserva ACL NTFS**), retenciones, catálogo y *copy jobs* entre servidores de almacenamiento. Se instala desde el repositorio oficial (la versión debe coincidir en Director, almacenamiento y agentes).

- **Implementación (27/11):** Bareos 25.1.3. Director, catálogo **PostgreSQL 16 local** y almacenamiento en BKP01; almacenamiento en BKP02. **Disco de datos de 200 GB** en cada una (`/srv/bareos`), separado del sistema. TLS 1.3 entre componentes. Media Type distinto por almacenamiento (`File`, `FileBKP02`). Configuración en `configs/linux/bareos/`.
- **SQL Server:** antes de cada copia de LNX01/LNX02, `bareos-sql-backup.sh` (v1.2) hace `BACKUP ... WITH COPY_ONLY` en la **secundaria sincronizada** (o en la principal si no hay ninguna) de `cibernova_pruebas` y `cibernova_portal`, con el login `backup_cibernova` (`db_backupoperator`). No se usa `fn_hadr_backup_is_preferred_replica`: la réplica de solo configuración de BKP01 no permite cambiar su prioridad (error 47112).
- **Copia a BKP02:** pool `Copia-BKP02` y trabajo `copia-a-bkp02` (`PoolUncopiedJobs`).
- **Director en espera en frío en BKP02 (BKP-05, 27/11, Max):** Director y PostgreSQL instalados y el Director deshabilitado; `bareos-standby-sync.sh` (cron cada 30 min en BKP01) envía `/etc/bareos` y un `pg_dump` del catálogo a `/srv/bareos/standby`. Activación manual (manual de operación). Alternativas: Director en caliente con PostgreSQL replicado (demasiado complejo; dos Directores no pueden trabajar a la vez) y recuperar configuración y catálogo de los volúmenes con `bextract`/`bscan` (último recurso, horas).
- **Prueba de activación (30/11):** el catálogo de BKP01 usa autenticación `peer` por *socket* (sin contraseña guardada), así que en BKP02 el rol `bareos` se crea sin contraseña; con el volcado de las 19:30, el Director de BKP02 vio los 11 trabajos y los volúmenes de los dos almacenes. **Hallazgo:** el 9102 de los agentes solo admitía BKP01; se abre también desde BKP02 (.31) en LNX01 y LNX02 para que una activación real funcione a la primera (alternativa descartada: abrirlo durante la recuperación). El procedimiento empieza por `dropdb` + carga del volcado más reciente.
- **Windows (1–2/12, Max):** agente en **FS01** (`D:/datos` con VSS; conserva permisos NTFS y propietario) y en **DC01** (estado del sistema con `wbadmin` en un disco D: de 30 GB y copia de esa carpeta). FS02 no lleva agente (réplica DFS-R de FS01). El agente de Windows abre él mismo la conexión al almacenamiento: 9103 de BKP01 y BKP02 abierto a .25 y .23. Detalle en `configs/windows/bareos/`.
- **Copia de las incrementales a BKP02 (2/12, corregido el 4/12):** el 2/12 se creó un segundo trabajo, `copia-a-bkp02-inc`, porque `copia-a-bkp02` tiene `Pool = Full`. El 4/12 se vio que no hacía falta: la programación `CiberNova-Copia` ya incluye `Run = Pool=Incremental thu at 18:30`, y el *pool* de la programación manda sobre el del trabajo, así que `copia-a-bkp02` ya copiaba las incrementales los jueves (las lanzadas a mano otros días se copian el jueves siguiente). Con los dos trabajos, cada copia llegaba dos veces a BKP02 (3/12). **Decisión (Max, 4/12): `copia-a-bkp02-inc` desactivado** (`Enabled = no`; se conserva el fichero para documentar el hallazgo). Alternativa descartada: dejarlo y solo documentarlo (el doble de espacio en BKP02).

### 3.11 Arquitectura de red: **red plana, sin VLAN (Fase 1)**

Todas las VMs están en la red del aula (192.168.200.0/22), con IPs del rango asignado (192.168.202.23–.33), conectadas al puente `vmbr0` de Proxmox y sin firewall propio entre ellas.

**Requisito:** ningún documento del proyecto (enunciado, presentación y Anexo I) exige VLAN. Se pide un plan de direccionamiento, diagramas de red y una infraestructura sin puntos únicos de fallo. Las VLAN aportan **segmentación** (seguridad), no **redundancia**.

| Alternativa | Por qué no en la Fase 1 |
|---|---|
| VLAN por función (servidores, DMZ web, clientes por sede, copias) con firewall virtual en HA (p. ej. 2× OPNsense con CARP) | Requiere 2 VMs más y redes internas en Proxmox; con el firewall como única salida, este también debe ser redundante. Con 8 máquinas disponibles y 8 sesiones de laboratorio, pondría en riesgo los servicios obligatorios |
| Red interna solo para los clientes de prueba | Necesita un router entre redes (otra VM o funciones de router en los servidores Linux) y complica el DHCP |

**Motivo:** cumple todos los requisitos de la Fase 1, usa las IPs asignadas por el profesorado y concentra el tiempo en los servicios obligatorios y su redundancia.

**Medidas que compensan la falta de segmentación:**
- Firewall de cada servidor: Firewall de Windows (por GPO) y **`ufw`** en Ubuntu (LNX01 y BKP01 el 26/11, LNX02 y BKP02 el 27/11), abriendo solo los puertos de cada servicio: 22/tcp desde la red del aula, 80/tcp en los nodos web, y Corosync (5405/udp), `pcsd` (2224/tcp), *endpoint* del AG (5022/tcp) y SQL Server (1433/tcp) solo entre .28, .29 y .30.
- La base de datos solo acepta conexiones de los nodos web y de BKP01.
- Cuentas de servicio con mínimo privilegio y sin inicio de sesión interactivo.

**Mejora prevista para la Fase 3:** la auditoría detectará previsiblemente la red plana como hallazgo ("sin segmentación de red"). Se planifica como **remediación** de la Fase 3: separar en VLAN al menos servidores, DMZ web y clientes, con un firewall redundante, y verificarlo en el re-test. Esto se recoge en la previsión del plan de mejora.

**OPNsense valorado de nuevo (26/11):** no sustituye al firewall de cada servidor, porque solo filtra el tráfico que pasa a través de él y en la red plana los servidores hablan directamente. Exigiría segmentar la red (VLAN o el puente `vmbr1`), cambiar la IP de todas las VMs (clúster, AG, VIP, DNS) y 2 VMs en HA con unas 3 direcciones más del aula, y el rango .23–.33 ya está todo asignado.

**Revisión del 3/12 (Max): el resto de grupos ha montado VLAN u OPNsense en la Fase 1**, así que se entiende que el profesorado lo espera, aunque no figure en el enunciado ni en el Anexo I. **Decisión: no se cambia la red antes del cierre del repositorio (4/12) y se documenta la segmentación como diseño listo para la Fase 3.**

| Alternativa | Valoración |
|---|---|
| **Documentar y no tocar la red** | **Elegida.** Todos los servicios y sus pruebas de caída están hechos y comprobados sobre la red actual |
| Montarlo para la demo del 10/12 | Descartada: quedaría fuera del repositorio (cerrado el 4/12) y obligaría a repetir todas las pruebas cinco días antes de la defensa |
| Montarlo antes del 4/12 | Descartada: cambiar la IP de los 10 equipos, los registros DNS, Corosync, los *endpoints* del AG, la VIP y las reglas de firewall en un día pondría en riesgo toda la infraestructura |

**Diseño de segmentación previsto para la Fase 3** [PROPUESTA, sin aplicar]:

- Las VLAN se crean **dentro de Proxmox** (puente `vmbr0` con *VLAN aware* o puentes internos como `vmbr1`), sin tocar el switch del aula.
- **Dos OPNsense en HA (CARP)** hacen de puerta de enlace y firewall entre segmentos. Solo su parte externa (WAN) queda en la red del aula: 3 direcciones (una por OPNsense y la IP virtual CARP), que quedan libres al mover los servidores a las redes internas.

| Segmento | Máquinas | Qué puede entrar |
|---|---|---|
| Servidores de infraestructura | DC01, DC02, FS01, FS02 | DNS, Kerberos, LDAP y SMB desde clientes y servidores |
| Servicios publicados (DMZ) | LNX01, LNX02 y la VIP | HTTP y SFTP desde clientes; 1433 solo entre los nodos del clúster |
| Copias | BKP01, BKP02 | 9102/9103 solo con los servidores que se copian |
| Clientes | CLI01, BCN-RECEPCION | Nada desde otros segmentos; DHCP de Kea (pasa de `vmbr1` a esta red) |
| Gestión | Host Proxmox | SSH y la web de Proxmox solo desde el segmento de administración |

- El firewall de cada servidor (`ufw` y Firewall de Windows por GPO) **se mantiene**: OPNsense filtra entre segmentos y el firewall local dentro de cada uno (defensa en profundidad).
- Se hará como remediación del hallazgo «red sin segmentar» de la auditoría interna, con re-test de todas las pruebas de caída.

**Revisión del 4/12 (a propuesta de Max): montar OPNsense o pfSense antes del cierre.** Descartado: para filtrar, los servidores tienen que estar detrás del firewall, lo que obliga a cambiar la IP de todos (AD y DNS, Corosync, AG y VIP, Kea, Bareos, `ufw`, GPO y clientes); el rango .23–.33 no tiene direcciones libres para la parte WAN; un solo firewall sería un punto único de fallo nuevo; y habría que repetir todas las pruebas (7–11 h estimadas). Entre OPNsense y pfSense se mantiene OPNsense (mismas funciones, y es lo que ya recoge este diseño).

**Mientras tanto, la red plana se compensa con:** firewall en cada servidor con solo los puertos necesarios, red aislada `vmbr1` para el DHCP (ya es un primer segmento sin salida), mínimo privilegio en las cuentas de servicio y auditoría de accesos a las carpetas sensibles.

---

## 4. Arquitectura

```mermaid
flowchart TB
    subgraph AULA["Red del aula 192.168.200.0/22 · GW 192.168.200.254"]
        PVE["Proxmox VE 9.x<br/>192.168.202.3<br/>vmbr0"]
    end

    subgraph WIN["Windows Server 2025 (Oriol)"]
        DC01["DC01 .23<br/>AD DS · DNS"]
        DC02["DC02 .24<br/>AD DS · DNS"]
        FS01["FS01 .25<br/>DFS · FSRM · ABE"]
        FS02["FS02 .26<br/>Réplica DFS"]
    end

    subgraph LNX["Ubuntu 24.04 (Max)"]
        VIP(("VIP .27<br/>web · SFTP · SQL"))
        LNX01["LNX01 .28<br/>Apache · SFTP<br/>SQL AG · Kea"]
        LNX02["LNX02 .29<br/>Apache · SFTP<br/>SQL AG · Kea"]
        BKP01["BKP01 .30<br/>Bareos Dir+SD<br/>SQL config-only · nodo Pacemaker"]
        BKP02["BKP02 .31<br/>Bareos SD"]
    end

    subgraph CLI["Clientes de prueba"]
        C1["CLI01 .32<br/>Windows 11"]
        C2["BCN-RECEPCION .33<br/>Windows 11"]
    end

    PVE --- WIN
    PVE --- LNX
    PVE --- CLI

    DC01 <-->|Replicación AD| DC02
    FS01 <-->|DFS-R| FS02
    VIP -.->|primario| LNX01
    VIP -.->|en caso de fallo| LNX02
    LNX01 <-->|AG síncrono · Corosync · Kea HA| LNX02
    BKP01 -.->|voto| LNX01
    BKP01 -.->|voto| LNX02
    BKP01 -->|copy jobs| BKP02
```

---

## 5. Plan de direccionamiento y nombres

### 5.1 Datos de red

| Parámetro | Valor |
|---|---|
| Red | 192.168.200.0/22 (255.255.252.0) |
| Puerta de enlace | 192.168.200.254 |
| DNS externo (reenviadores de los DC) | 8.8.8.8 y 1.1.1.1 (el DNS del aula, 192.168.200.254, no responde; la red intercepta el DNS) |
| Host Proxmox | 192.168.202.3 |
| Rango asignado a VMs | 192.168.202.23 – 192.168.202.33 |

Todos los servidores y clientes usan como DNS **.23 y .24** (los DC). Solo los DC reenvían hacia fuera (8.8.8.8 y 1.1.1.1).

### 5.2 Asignación

| IP | Nombre (FQDN) | Función |
|---|---|---|
| 192.168.202.23 | dc01.cibernova.local | AD DS, DNS |
| 192.168.202.24 | dc02.cibernova.local | AD DS, DNS |
| 192.168.202.25 | fs01.cibernova.local | Ficheros (DFS, FSRM) |
| 192.168.202.26 | fs02.cibernova.local | Ficheros (réplica DFS) |
| 192.168.202.27 | www / sftp / sqlag.cibernova.local | **VIP** (Pacemaker): web, SFTP, listener del AG |
| 192.168.202.28 | lnx01.cibernova.local | Apache, SFTP, SQL Server, Kea |
| 192.168.202.29 | lnx02.cibernova.local | Apache, SFTP, SQL Server, Kea |
| 192.168.202.30 | bkp01.cibernova.local | Bareos Director + SD, SQL config-only, tercer nodo Pacemaker |
| 192.168.202.31 | bkp02.cibernova.local | Bareos SD secundario |
| 192.168.202.32 | cli01.cibernova.local | Cliente Windows 11 (IP fija) |
| 192.168.202.33 | bcn-recepcion.cibernova.local | Cliente Windows 11 de recepción (IP fija) |

Los servidores y los clientes tienen IP estática en la red del aula.

**Red aislada del DHCP (`vmbr1`, 10.10.10.0/24, 27/11):**

| IP | Máquina | Función |
|---|---|---|
| 10.10.10.28 | LNX01 (`ens19`) | Kea primario |
| 10.10.10.29 | LNX02 (`ens19`) | Kea en espera |
| 10.10.10.100 – 10.10.10.200 | VM de prueba | *Pool* de Kea |

Sin puerta de enlace ni DNS: red cerrada que solo sirve para el DHCP.

---

## 6. Inventario de máquinas y dimensionamiento

Recursos del host: 2× Xeon E5-2620 v2 (12 núcleos / 24 hilos), 128 GB RAM, 4× 900 GB en RAID 10 por hardware (~1,6 TiB útiles, LVM-thin).

> **Confirmado (Max, 3/12):** los recursos de la tabla son los valores reales de las VMs.

| VM | SO | vCPU | RAM | Disco SO | Disco datos | Orden de arranque |
|---|---|---|---|---|---|---|
| DC01 | WS 2025 | 2 | 4 GB | 50 GB | 30 GB (copias de `wbadmin`, 1/12) | 1 |
| DC02 | WS 2025 | 2 | 4 GB | 50 GB | — | 2 |
| BKP01 | Ubuntu 24.04 | 2 | 4 GB | 60 GB | 200 GB | 3 |
| BKP02 | Ubuntu 24.04 | 2 | 4 GB | 60 GB | 200 GB | 4 |
| FS01 | WS 2025 | 2 | 4 GB | 50 GB | 150 GB | 5 |
| FS02 | WS 2025 | 2 | 4 GB | 50 GB | 150 GB | 6 |
| LNX01 | Ubuntu 24.04 | 2 | 4 GB | 60 GB | — | 7 |
| LNX02 | Ubuntu 24.04 | 2 | 4 GB | 60 GB | — | 8 |
| CLI01 | Windows 11 | 2 | 4 GB | 64 GB | — | 9 |
| BCN-RECEPCION (133) | Windows 11 | 2 | 4 GB | 64 GB | — | 10 |
| **Total** | | **20** | **40 GB** | | **1,94 TiB asignados** (1/12, aviso de LVM) | |

- **Valores reales (30/11, `qm list` y creación de cada VM):** todas las VMs tienen **4 GB de RAM**; LNX01 y LNX02 se crearon con **2 vCPU y 4 GB** (no 4 vCPU y 8 GB como proponía el diseño) y los DC tienen un disco de **50 GB**. La tabla se ajusta a los valores reales. Con la carga de laboratorio es suficiente (SQL Server Enterprise Developer funciona con 4 GB); si hiciera falta, se amplía en caliente.
- RAM: con 40 GB asignados quedan ~88 GB libres para el host y para la Fase 2 (IA) y la Fase 3.
- vCPU: 20 asignadas sobre 24 hilos (valores reales, 30/11); la carga real es baja.
- **LNX01 (17/11):** se instaló con un disco de sistema de **60 GB** en vez de los 40 GB propuestos (57 GB útiles en `/`). LNX02 tiene también 60 GB (es un clon), así que la pareja es simétrica.
- **FS01 (23/11):** creada con **2 vCPU, 4 GB de RAM y 50 GB de sistema** (valores reales, la tabla se ajusta a ellos) y disco de datos de **150 GB** dinámico (confirmado por Max y Oriol, justificación en el apartado 3.8). FS02 llevará los mismos recursos.
- **Ajuste con los valores reales (27/11, `qm config`):** LNX01 y LNX02 tienen **un solo disco de 60 GB** (el disco de datos de 60 GB no se creó: SQL Server está en el disco de sistema, ampliable en caliente). LNX02, BKP01 y BKP02 son clones de LNX01, así que también tienen 60 GB de sistema. BKP01 y BKP02 tienen **200 GB de datos** (en lugar de 250) para los volúmenes de Bareos (como máximo 150 GB de copias en BKP02). Total asignado: **≈ 1.290 GB** de ~1,5 TB de `local-lvm`.
- **Orden de arranque real (30/11, HV-06):** `--startup order=1..10` con esperas de 60 s tras cada DC, 20 s tras cada BKP, 30 s tras cada FS y 15 s tras cada LNX (ver apartado 10).
- **Sobreasignación del *thin pool* (30/11):** con los clientes y el contenedor de prueba del DHCP, LVM avisa de que la suma de los discos *thin* (**1,83 TiB**) supera el grupo de volúmenes (1,63 TiB). El uso real es muy inferior; se vigila con `lvs` (columna `Data%`).
- Disco: aprovisionamiento fino (thin). Lo asignado ocupa ya el 85 % del *thin pool*, pero lo ocupado real es mucho menor; se vigilará el uso real para que no supere el 80 % (las cuotas de FSRM y el máximo de volúmenes de Bareos lo limitan).

---

## 7. Redundancia y análisis de puntos únicos de fallo

| Servicio | Mecanismo | Qué pasa si cae un nodo | Prueba de caída |
|---|---|---|---|
| AD DS | 2 DC, replicación multimaestro | El otro DC autentica; los clientes usan el DNS secundario | Apagar DC01 → iniciar sesión en un cliente |
| DNS | Integrado en AD en ambos DC | Los clientes consultan el segundo DNS | `nslookup` con DC01 apagado |
| Ficheros | DFS-N de dominio + DFS-R | Las referencias DFS llevan al cliente a FS02 | Apagar FS01 → abrir `\\cibernova.local\empresa` |
| BBDD | AG síncrono + Pacemaker + config-only en BKP01 | Pacemaker hace *fencing*, promociona la secundaria y mueve la VIP | Apagar LNX01 → la web sigue consultando la BBDD · **✅ 26/11: ≈ 36 s, 0 datos perdidos** |
| Web / SFTP | Apache (recurso de Pacemaker con la VIP) y SFTP en ambos nodos | Apache arranca en el nodo superviviente junto con la VIP | Apagar LNX01 → recargar la web · **✅ web 26/11: ≈ 29 s** (conmutación planificada) · **✅ 30/11, caída real (`qm stop`): web ≈ 43 s y SFTP por la .27 con sus datos** |
| DHCP | Kea HA hot-standby en la red aislada `vmbr1` | El nodo en espera toma el relevo | Apagar Kea en LNX01 → el contenedor de prueba renueva su IP con LNX02 · **✅ 30/11:** misma IP (10.10.10.100) servida por LNX02, que pasa a `partner-down` y vuelve a `hot-standby` |
| Backups | Dos servidores Bareos con *copy jobs* y Director en espera en BKP02 | Las copias siguen disponibles en BKP02; se activa su Director (manual) | **✅ 27/11:** restauración desde BKP02 con el almacenamiento de BKP01 parado (2.225/2.225 ficheros, SHA-256 idénticos) · activación del Director ⏳ |

### Puntos únicos de fallo restantes (aceptados y documentados)

| Punto | Mitigación en el laboratorio | Solución en producción |
|---|---|---|
| Host físico único | RAID 10 por hardware, copias en dos servidores, plan de recuperación | 3 hosts Proxmox en clúster con Ceph |
| Conexión de red del host (`vmbr0`) | **Confirmado (17/11): solo `nic0` tiene cable**; las otras tres NIC están libres. Un segundo cable para un bond active-backup depende del centro: **riesgo aceptado** en la Fase 1 | Bond en dos switches distintos |
| Switch y puerta de enlace del aula | Fuera de nuestro control | Switches apilados y doble salida |
| Director de Bareos (solo activo en BKP01) | **Implementado (27/11):** Director en BKP02 en *cold standby*, con la configuración y el catálogo sincronizados cada 30 min. **Activación probada el 30/11** | Director en HA |

---

## 8. Diseño de identidades (resumen)

El detalle (matriz de permisos P-01 a P-44, grupos y script) va en el *Inventario de servicios, usuarios y grupos*. Aquí solo se fija la estructura.

### 8.1 Estructura de OU (creada en DC01)

```
cibernova.local
└── CiberNova
    ├── Usuarios
    │   ├── Direccion        (perfil móvil)
    │   ├── Comercial        (perfil móvil)
    │   ├── Administracion
    │   ├── RRHH
    │   ├── Marketing
    │   ├── Consultoria
    │   ├── Desarrollo
    │   ├── Sistemas
    │   ├── Soporte
    │   └── Legal
    ├── Grupos
    ├── Cuentas especiales
    │   ├── Administracion   (adm.*)
    │   └── Servicios        (svc_*)
    ├── Equipos
    │   ├── Barcelona
    │   ├── Madrid
    │   ├── Valencia
    │   └── Recepcion        (BCN-RECEPCION)
    ├── Servidores
    └── Bajas
```

**Justificación:** las OU por departamento permiten vincular las GPO de perfil (móvil o local con redirección) según el departamento. La sede se gestiona con el atributo `physicalDeliveryOfficeName` y el grupo `G_Sede_*`, no con OU, porque Comercial y Consultoría tienen personal en varias sedes y una OU por sede duplicaría las GPO. Las cuentas especiales van separadas para que no reciban las GPO de los empleados.

**OU Equipos y Servidores (decidido 16/11/2026):** los equipos que se unen al dominio van por defecto al contenedor `Computers`, que no admite GPO. Se crean las OU **Equipos** (una por sede y una para recepción) y **Servidores** para poder vincular GPO de equipo (perfil obligatorio y restricciones de BCN-RECEPCION, perfiles, unidades de red). Los controladores de dominio se quedan en su OU `Domain Controllers`, que es donde se aplica la directiva de controladores de dominio.

### 8.2 Principios

- Modelo **AGDLP**: usuarios → `G_*` (globales) → `DL_<Carpeta>_<Nivel>` (dominio local) → ACL. **Creados el 26/11:** 63 grupos `DL_` y el global `G_RRHH_Nominas_Consulta` con el script 06; matriz completa en [`08-matriz-permisos.md`](08-matriz-permisos.md).
- **GPO de usuario vinculadas a la OU CiberNova con filtrado por grupo** (26/11): `GPO_Usuarios_Unidades` (G:, P: y S: con destino por grupo) y `GPO_Usuarios_Redireccion` (solo `G_Sede_*`, denegada a `G_Direccion` y `G_Comercial`). **Cambio respecto a la idea inicial de vincularlas por OU de departamento:** con grupos, la GPO sigue a la persona aunque cambie de departamento y no hace falta repetir el vínculo en diez OU. Alternativa descartada: una GPO de redirección por OU de departamento.
- Los **becarios** no se meten en el grupo de su departamento: van a `G_Becarios` y a `G_Becarios_<Departamento>`, que recibirán solo los permisos reducidos (sin denegaciones).
- Directivas de contraseña: la general con `Set-ADDefaultDomainPasswordPolicy` y la de 15 caracteres con la **PSO `PSO_CiberNova_15`** aplicada al grupo `G_Politica_15` (Dirección, Sistemas y cuentas adm.).
- Alta mediante **scripts PowerShell idempotentes** que leen `usuarios_cibernova.csv` (UTF-8, `;`): [`01-crear-ou-grupos.ps1`](../../scripts/windows/01-crear-ou-grupos.ps1) y [`02-alta-usuarios.ps1`](../../scripts/windows/02-alta-usuarios.ps1).
- Detalle de grupos, miembros y cuentas en el [inventario](05-inventario-servicios-usuarios-grupos.md).

---

## 9. Estrategia de copias de seguridad

### 9.1 Qué se copia

| Origen | Método | Frecuencia |
|---|---|---|
| DC01 | `wbadmin start systemstatebackup` en un disco D: propio → Bareos copia `D:\WindowsImageBackup` (trabajo `backup-dc01`) | **A mano** (2/12): antes de intervenciones importantes o del pentest. DC02 tiene AD completo por replicación |
| FS01 (estructura `empresa`) | Agente Bareos con VSS (conserva ACL NTFS), cuenta `svc_backup` | Completa los martes y incremental los jueves (horario de sesión). FS02 sin agente (réplica DFS-R) |
| SQL Server | `BACKUP DATABASE` (completa diaria) + `BACKUP LOG` (cada 15 min) desde la réplica secundaria → Bareos | Según tipo |
| LNX01/02, BKP | `/etc`, `/var/www`, configuración de Kea y Pacemaker | Diaria |

**Implementado (27/11):** FileSet `CiberNovaLinux` (LNX01/LNX02: `/etc`, `/root`, `/home`, `/usr/local/sbin`, `/var/www`, `/srv/sftp`, `/var/opt/mssql/backup`; sin los ficheros de datos de SQL Server) y `CiberNovaBKP01` (`/etc`, `/root`, `/home`, `/usr/local/sbin`; sin volúmenes ni PostgreSQL, que se copia con el volcado de `BackupCatalog`). Las copias de log de SQL Server cada 15 min no se han implementado (ver 9.3).

**Calendario (27/11, Max):** las máquinas solo están encendidas en horario de sesión, así que el calendario de ejemplo de Bareos (21:00) no haría ninguna copia. Completa los **martes a las 16:45** e incremental los **jueves a las 18:30**; todos los trabajos a la misma hora con prioridades: servidores (10), catálogo (11) y copia a BKP02 (15). Calendarios de ejemplo con `Enabled = no`. Alternativas descartadas: dejar las 21:00 y lanzar las copias a mano (depende de acordarse) y copias cada hora. Los martes no se apaga antes de las 16:55.

### 9.2 Regla 3-2-1

1. Dato original (servidor de origen).
2. Copia en **BKP01** (almacenamiento principal).
3. Copia en **BKP02** (*copy jobs*), que simula la copia en otra sede.

### 9.3 Objetivos

> **Confirmados (Max, 3/12).**

| Indicador | Objetivo |
|---|---|
| RPO ficheros | 24 h |
| RPO base de datos | 15 min (copias de log) |
| RTO restauración de una carpeta | < 30 min |
| RTO reconstrucción de un servidor | < 4 h |

**Con el calendario en horario de sesión (27/11), el RPO real de las copias es de 2 a 5 días** (de martes a jueves y de jueves a martes): limitación del entorno del aula, no del diseño (**aceptado**, Max, 3/12). En producción (servidores encendidos siempre) se aplicarían los objetivos de la tabla. La base de datos no depende de las copias para su disponibilidad: el AG mantiene RPO 0 ante la caída de un nodo.

**Medido el 30/11 (caída real del nodo con la VIP, `qm stop`):** ≈ **43 s** sin web (incluye el *fencing* de LNX01 y la promoción del AG); ninguna incidencia ni fichero SFTP perdidos.

**Medido el 26/11 (base de datos y web en alta disponibilidad):** RPO **0** (commit síncrono: ninguna fila perdida en tres conmutaciones) y RTO de **≈ 29–36 s** por conmutación, de los que ≈ 22 s son la promoción del AG (comprobación de que la nueva principal tiene todas las transacciones). Objetivo confirmado (3/12): **RTO < 1 min** para BBDD y web ante la caída de un nodo.

### 9.4 Cuenta `svc_backup`

El servicio del agente Bareos de **FS01** se ejecuta con `svc_backup` (Anexo I, apartado 5): está en el grupo local **Operadores de copia de seguridad** de FS01 (privilegios de copia y restauración y uso de VSS) y tiene **denegado el inicio de sesión local y por RDP** (`GPO_Dominio_CuentasServicio`, grupo `G_Cuentas_Servicio`). Así lee toda la estructura sin permisos NTFS carpeta a carpeta.

**Implementado (1–2/12, Max):**
- Con `svc_backup` las **copias** funcionan, pero las **restauraciones** fallan con «Acceso denegado» (causa probable: el agente pide también el acceso a la auditoría de cada fichero, que exige «Administrar registro de seguridad y auditoría»). **Decisión:** LocalSystem solo mientras dura una restauración, con procedimiento en el manual de operación. Alternativas descartadas: dar ese derecho a `svc_backup` (también permite ver y borrar el registro de seguridad) y LocalSystem siempre (`svc_backup` sin uso, no cumpliría el Anexo). Mejora futura: cuenta gMSA.
- **DC01 con LocalSystem** (excepción justificada): para usar `svc_backup` en un DC habría que meterla en Operadores de copia de seguridad **del dominio** (vale en todos los DC y permite copiar la base de datos de AD), y su contraseña podría atacarse desde la red; LocalSystem no tiene contraseña y en un DC ya tiene ese acceso.

---

## 10. Arranque y apagado del laboratorio

Los servidores solo pueden estar encendidos en horario de proyecto y el centro puede apagarlos de forma brusca. Por eso:

- **Orden de arranque en Proxmox** (apartado 6): DC → BKP → FS → LNX → clientes, con retardos entre grupos. **Configurado el 30/11 sin arranque automático** (`onboot 0`, decisión de Max: el servidor solo se enciende en horario de proyecto). Arranque: `pvesh create /nodes/PROC/startall --force 1 --vms …`; apagado: `pcs cluster stop --all`, **los Windows desde dentro con `shutdown /s /t 0`** (clientes, FS02, FS01, DC02, DC01) y `pvesh create /nodes/PROC/stopall --vms …` para el resto (orden inverso). **Hallazgo del 4/12:** sin el agente QEMU, los Windows no hacen caso a la señal de apagado de Proxmox y `stopall` los acaba apagando a la fuerza (DC02 y FS01 avisaron de un apagado inesperado); mejora prevista: agente QEMU en los Windows. Alternativas descartadas: `onboot 1` (se encenderían solas al arrancar el host) y no configurar nada (el orden dependería de acordarse). Los DC primero porque el resto depende del DNS y de AD; BKP antes que LNX porque aloja el tercer voto del clúster.
- **Apagado ordenado al final de cada sesión**, en orden inverso (lo hace Proxmox al apagar el host).
- Los clústeres deben recuperarse solos después de un apagado completo: se comprobará en las pruebas.

---

## 11. Riesgos

| Riesgo | Probabilidad | Impacto | Mitigación |
|---|---|---|---|
| Poco tiempo de laboratorio: 6 sesiones de 2 h hasta el cierre de GitHub del 4/12 (D-04) | Alta | Alto | Trabajo preparado en casa (scripts, configuraciones, documentación); plan B para el AG |
| Complejidad del AG de SQL Server en Linux con Pacemaker | Media | Alto | Semana dedicada; si no funciona el 1/12, plan B: AG con conmutación manual y documentar el desfase |
| Caducidad de la evaluación de Windows Server 2025 (180 días, ~mayo) | Alta | Alto | Comprobar *rearm* con `slmgr /dlv`; registrar fecha de caducidad |
| ~~DHCP del aula responde a nuestros clientes~~ | — | — | **Resuelto (27/11):** el DHCP va en la red aislada `vmbr1` |
| Un cambio de red en un nodo del clúster borra la VIP (`networkctl reload`, `netplan apply`) | **Ocurrido** (27/11, ≈ 3 s sin web) | Medio | Pacemaker la repuso solo. Procedimiento: `pcs node standby` antes de cambiar la red de LNX01/LNX02 |
| RPO de las copias de 2 a 5 días (máquinas apagadas fuera de sesión) | Cierta | Medio | Copias en horario de sesión; el AG da RPO 0 a la base de datos; documentado como limitación del aula |
| Sobreasignación del *thin pool* (≈ 1.290 GB asignados el 27/11; **1,83 TiB el 30/11 y 1,94 TiB el 1/12** con el disco de copias de DC01, frente a 1,63 TiB del grupo de volúmenes) | Baja | Alto | Uso real muy inferior; cuotas de FSRM y máximo de volúmenes de Bareos; vigilar `lvs` |
| Restauraciones de FS01 con LocalSystem durante la operación (con `svc_backup` fallan) | Cierta | Bajo | Procedimiento en el manual de operación; comprobar la cuenta con `Get-CimInstance` al terminar; mejora futura con gMSA |
| `svc_backup` en Operadores de copia de seguridad de FS01 (puede leer todos los ficheros) | Baja | Alto | Inicio de sesión interactivo y por RDP denegado, contraseña aleatoria fuera de los documentos; no se usa en los DC |
| Apagar DC01 durante una copia de `wbadmin` (≈ 2 h) | Media | Bajo | `wbadmin get status` antes de apagar; si se corta, la versión anterior sigue en D: y en Bareos |
| Copia del SFTP y de la web cada minuto: se pierde lo del último minuto si cae el nodo activo; lo cambiado en el nodo pasivo se sobrescribe | Media | Bajo | RPO de 1 min aceptado; los cambios de la web se hacen siempre en el nodo activo |
| Conflictos con otros grupos en la red compartida | Baja | Medio | Identificadores propios y unicast |
| **Otros grupos con el mismo nombre de dominio** (`cibernova.local`) en la red /22 (30/11) | Media | Medio | DNS propio en todas las máquinas (Windows por la tarjeta, Linux con `systemd-resolved`); comprobar la IP del DC en cada unión; NetBIOS repetido posible (desactivarlo en la Fase 3) |
| Cuentas solo SFTP con la contraseña caducada no pueden cambiarla (sin terminal) | Media | Bajo | Alta sin *cambiar en el siguiente inicio*; cambios de contraseña desde AD (manual de operación) |
| Máquina importada con la IP del DHCP del aula o con el canal seguro roto (30/11, FS01) | **Ocurrido** | Medio | Comprobar IP fija y `Test-ComputerSecureChannel` tras cada importación; `-Repair` con credencial del dominio |
| Red plana sin segmentación: un equipo comprometido llega a todos los servidores | Media | Alto | Firewall en cada servidor y mínimo privilegio; segmentación con VLAN prevista como remediación en la Fase 3 (apartado 3.11) |
| Apagado brusco de los servidores | Media | Medio | Orden de arranque, apagado ordenado, copias |
| Fallo del host físico | Baja | Muy alto | RAID 10, copias en dos servidores, plan de recuperación |
| Problemas al importar OVA de VirtualBox (disco o red no reconocidos, IP perdida) | **Ocurrido** (17/11, LNX01: el asistente no lee la OVA) | Medio | Importación manual (`tar` + `qm create` + `qm importdisk`); Windows con disco SATA y red E1000 hasta instalar VirtIO; reconfigurar la IP |
| **Cierre del repositorio el 4/12/2026** (11 días antes del fin de la fase) | Cierta | Alto | Calendario replanificado (D-04): servicios y pruebas en las sesiones 2–6; subida final el 4/12 |
| Poco espacio en `local` (~24 GB libres) para las OVA | Media | Bajo | Subir y borrar las OVA de una en una |
| **El DNS del aula (192.168.200.254) no responde** a las VMs del rango .23–.33 (comprobado el 17/11), aunque sí hay salida a Internet | **Ocurrido** | Medio | Linux con DNS públicos (8.8.8.8, 1.1.1.1) mientras no estén los DC; después, clientes y servidores → .23/.24 y reenviadores de los DC → **8.8.8.8 y 1.1.1.1** (decidido el 18/11: además, la red del aula **intercepta el DNS**, así que los DC no pueden resolver solos desde los servidores raíz) |
| Clones de VM con identificadores repetidos (`machine-id`, claves SSH, IP) | Media | Alto | Personalizar cada clon antes de conectarlo con el original encendido (memoria técnica 2.3.4) |
| DC duplicado o restaurado desde una copia antigua tras la importación | Baja | Muy alto | Importar cada DC una sola vez y apagar definitivamente la copia de VirtualBox |
| Contraseña de `pacemakerLogin` en texto plano en `/var/opt/mssql/secrets/passwd` (lo exige el agente de Microsoft) | Baja | Medio | Riesgo aceptado: fichero `root` con permisos `400` en cada nodo; el login solo tiene permisos sobre el AG |
| Conmutación del AG de unos 30 s (la promoción tarda ≈ 22 s) | Cierta | Bajo | Aceptado: es el precio de RPO 0. Medido el 26/11; posible ajuste de tiempos del agente en la Fase 3 |
| La web confía en el certificado autofirmado de SQL Server (`TrustServerCertificate=yes`) y la contraseña de `web_cibernova` está en `/etc/cibernova/web.ini` | Baja | Medio | Riesgo aceptado: conexión cifrada igualmente, fichero `640 root:www-data` fuera de la carpeta web y login con permisos mínimos. Fase 3: certificado propio para SQL Server |
| ~~Contenido web distinto en LNX01 y LNX02 (se copia a mano)~~ | — | — | **Resuelto (27/11):** `web-sync.sh` cada minuto desde el nodo activo (WEB-03) |
| Contraseña de `fence@pve` guardada en la configuración de Pacemaker (CIB) y `ssl_insecure=1` (certificado autofirmado de Proxmox) | Baja | Medio | Riesgo aceptado: `fence@pve` solo puede encender y apagar las VMs 128–130. Fase 3: instalar la CA de Proxmox en los nodos y quitar `ssl_insecure` |

---

## 12. Pendientes

> La lista completa de tareas y su estado está en [`docs/gestion/lista-tareas-fase1.md`](../gestion/lista-tareas-fase1.md).

- [x] Host confirmado (17/11): RAID 10 por hardware, LVM-thin, una sola NIC con cable, `vmbr0` /22, Proxmox 9.2.21.
- [x] ~~La VM Ubuntu "WEB01" (192.168.202.25) se adapta a LNX01 (.28)~~ (16/11). **Anulado el 17/11:** WEB01 no era Ubuntu 24.04; LNX01 se instaló de cero en VirtualBox y se importa como OVA (desfase D-03). La .25 queda para FS01.
- [x] LNX02 y BKP01 creadas el 17/11 clonando LNX01 en Proxmox (opción A, con `machine-id`, claves SSH, nombre e IP propios). BKP01 personalizada el 18/11. **BKP02 (19/11): clon de la instantánea `base-limpia` de LNX01**, anterior a SQL Server, para que solo tenga el software que necesita (alternativa descartada: clonar LNX01 actual y desinstalar SQL Server).
- [x] Aplicación web: Portal CiberNova, intranet interna (27/11, Max).
- [x] ~~Hablar con el profesorado del DHCP en la red del aula~~: el DHCP va en la red aislada `vmbr1` (27/11). Sigue pendiente preguntar por una segunda NIC.
- [ ] Fase 2: la IA necesitará al menos una IP; se reutilizarán .32/.33 o se pedirán más.
- [x] VLAN en la Fase 1: el resto de grupos las tiene; se documenta la segmentación para la Fase 3 sin tocar la red antes del cierre (apartado 3.11, 3/12).
- [ ] Fase 3: segmentación de red con VLAN y firewall redundante como remediación (diseño previsto en el apartado 3.11, 3/12).
- [x] Diagramas de red y de arquitectura en `docs/diagramas` (Mermaid), exigidos en el entregable (3/12: cinco diagramas).
- [ ] Decidir el uso de `svc_web` y `svc_bbdd` en los servicios Linux (mínimo privilegio).
- [x] Contenido web y datos del SFTP iguales en LNX01 y LNX02: rsync cada minuto desde el nodo con la VIP (27/11, Max).
- [ ] Copia de las VMs (norma 2 del enunciado): no es obligatoria en la Fase 1 y no cabe en `local` (83,6 GB libres); depende de un disco externo o almacenamiento del centro; hacerla antes de la Fase 3. **Opción valorada el 4/12 (propuesta, sin hacer):** un volumen de unos 400 GB dentro del *thin pool* `local-lvm` (1.137 GB libres; las VMs ocupan de verdad 386 GB, unos 180–250 GB comprimidas con `vzdump` y zstd) como almacenamiento de copias. Riesgos: mismo disco y mismo host que las VMs (no cumple 3-2-1, solo sirve para deshacer errores, por ejemplo antes del pentest) y *thin pool* ya sobreasignado (1.366 GB asignados sobre 1.523 GB: vigilar que no pase del 80 %). Se usará si el centro no da un disco externo antes de la Fase 3.
- [x] Prueba de caída del DHCP y prueba de activación del Director en BKP02 (30/11).
- [x] Agentes de Bareos en FS01 y DC01, con copia, restauración y copia en BKP02 (1–2/12).
