# Lista de tareas de la Fase 1 (control de requisitos)

**Grupo 3:** Max (Linux) · Oriol (Windows)
**Versión:** 1.15 · 04/12/2026 (4/12, Max: **PR-02 y PR-03 ✅** (caída de DC01 y de FS01); trabajo de copia duplicado `copia-a-bkp02-inc` desactivado (BKP-04); opción de copia de las VMs valorada (HV-09). 3/12, sesión 6, Max y Oriol: **15 pruebas del Anexo I** hechas, 13 con el script `98-pruebas-anexo1.ps1` v1.0/v1.1 y las 9 y 10 a mano; unidades y redirección comprobadas en CLI01; cuenta `adm.` denegada en CLI01: PR-01, GPO-01 a GPO-04 y GPO-06 ✅) · v1.14 · 02/12/2026 (V24 conjunta. **Oriol, 30/11–1/12:** CLI-01, CLI-02 y DOM-03 ✅; GPO-03 parcial, falta la prueba 10; clientes también en `vmbr1` con IP de Kea; CLI02 pasa a llamarse BCN-RECEPCION. **Max, 1/12 sesión 5 y tarde, y 2/12 fuera de horario: agentes de Bareos en FS01 y DC01 con copia, restauración y copia en BKP02; `svc_backup` como cuenta del agente de FS01; segundo trabajo de copia para las incrementales; inicio de sesión de dominio en Linux probado: BKP-02, DOM-02 y FS-15 ✅; BKP-04 corregido) · v1.13 · 30/11/2026, noche (Max, fuera de horario: Windows arrancados en Proxmox con IP fija y canal seguro de FS01 reparado; Linux en el dominio; orden de arranque; prueba del Director en BKP02; caída del DHCP; SFTP con *chroot* y `G_SFTP`; caída de web y SFTP: AD-10, AD-11b, FS-01, LNX-05, HV-06, DHCP-02, PR-05, SFTP-01, SFTP-03, PR-04 ✅; DOM-02 y DOM-05 parciales) · v1.12 · 27/11/2026, noche · **V22 definitiva (fusión del 28/11).** Max (27/11 fuera de horario: ufw en LNX02, SFTP con mismas claves y rsync, Bareos con copia a BKP02 y restauración con BKP01 caída, calendario, copia de BKP01, Director en espera, Portal CiberNova, WEB-03, Kea HA en red aislada: LNX-06, DB-05, DB-06, WEB-01, WEB-03, SFTP-02, BKP-01, BKP-03, BKP-04, BKP-05, PR-06, DHCP-01 ✅; DHCP-02, SFTP-03, BKP-02 parciales) · v1.11 · 27/11/2026 (Oriol, tarde: los cuatro Windows importados en Proxmox, 123–126, AD-11b y FS-01 siguen parciales hasta arrancarlos; red aislada `vmbr1` para el DHCP, DHCP-01 ✅ y DHCP-02 parcial; HV-08 con SATA/E1000) · v1.10 · 27/11/2026 (V21 conjunta. **Oriol, 26–27/11:** permisos P-01 a P-44 aplicados con los scripts 06 y 96; carpetas personales y cuotas con el script 07; Perfiles en DFS; GPO de unidades y de redirección; OVA de los Windows exportadas: FS-03 a FS-11, FS-13 y GPO-08 ✅, FS-12, GPO-01/02/04, AD-11b y FS-01 parciales. **Max,** sesión 4 Linux, 26/11: base de datos en el AG y conmutación manual y automática probadas; Apache + PHP-FPM con los drivers de SQL Server; Apache en Pacemaker con la VIP; usuario `web_cibernova`; firewall `ufw` en LNX01 y BKP01: DB-04, WEB-02 y WEB-04 ✅, PR-04 parcial, LNX-06 y DB-06 parciales) · v1.9 · 24/11/2026 (FS02 unida y configurada, DFS-R FS01 ↔ FS02 probada: DOM-01 ✅, FS-02 y FS-08 ✅ en VirtualBox, FS-03 parcial) · v1.8 · 24/11/2026 (AG `sqlag_cibernova` en Pacemaker con VIP .27: DB-03 y HA-03 ✅, DB-04 parcial; FS01: carpetas del espacio de nombres, FS-02 parcial) · v1.7 · 23/11/2026 (FS01 en VirtualBox: unida al dominio, disco de datos, roles, espacio de nombres con ABE y cuatro recursos compartidos; DOM-01 y FS-01 parciales, FS-08 parcial) · v1.6 · 23/11/2026 (clúster Pacemaker de 3 nodos y fencing: HV-07, HA-01 y HA-02 ✅) · v1.5 · 19/11/2026 (sesión 2 Linux: SQL Server configurado en LNX01, LNX02 y BKP01; BKP02 creada) · v1.4 · 19/11/2026 (DC02 promovido y comprobado en VirtualBox; reenviadores de DC02) · v1.3 · 19/11/2026 (reenviadores corregidos, revisión general de documentos, DC02 en VirtualBox)

> **Para qué sirve:** es la lista de todo lo que pide la práctica y en qué punto está. **Regla:** solo se marca ✅ lo que Max u Oriol han confirmado que está hecho (con su captura o comprobación). Todo lo demás está pendiente. Antes de dar por terminado un servicio o una máquina, se revisa esta lista.
>
> **Fuentes:** enunciado `0379_PROYECTO_INTERMODULAR.pdf` (Fase 1, normas y evaluación), `Proyecto_Intermodular_-_Anexo_1.pdf` (usuarios, grupos, carpetas, permisos, pruebas) y la presentación del proyecto.
>
> **Fecha límite:** todo lo que deba estar en la entrega tiene que estar **subido a GitHub el viernes 4/12/2026** (después no se puede modificar el repositorio).

**Leyenda:** ✅ hecho (confirmado) · ⏳ pendiente · ❓ falta una decisión o un dato (no se puede empezar sin él) · 📸 necesita captura

---

## 0. Resumen por servicio obligatorio (enunciado, Fase 1)

| Servicio que pide el enunciado | Configurado | Redundante | Prueba de caída 📸 |
|---|---|---|---|
| Plataforma de virtualización (Proxmox) | ✅ Instalado (9.2.21, nodo PROC) | Host único: riesgo aceptado | — |
| Identidades (AD DS) | ✅ DC01 (OU, grupos, usuarios, cuentas especiales) · ✅ DC02 promovido (19/11, en VirtualBox) | ✅ Replicación DC01 ↔ DC02 | ✅ PR-02 (4/12): con DC01 apagado, inicio de sesión en CLI01 con DC02 y SSSD de los Linux con dc02; al volver, 0 errores de replicación |
| DNS | ✅ DC01 (interfaz gráfica + reenviadores 8.8.8.8 / 1.1.1.1) | ✅ DC02 (zonas replicadas, reenviadores 8.8.8.8 / 1.1.1.1, DNS cruzado) | ✅ PR-02 (4/12): con DC01 apagado, CLI01 y LNX01 resuelven con DC02 |
| DHCP | ✅ Kea 2.4.1 en LNX01 y LNX02, solo en la red aislada `vmbr1` (10.10.10.0/24, `ens19`), *pool* .100–.200 (27/11) | ✅ Kea HA hot-standby (LNX01 primario, LNX02 en espera), `ha-heartbeat` OK (27/11) | ✅ PR-05 (30/11): LNX02 da la IP con Kea parado en LNX01 |
| Servidor web | ✅ Apache 2.4 (`mpm_event`) + PHP-FPM 8.3 + `sqlsrv`/`pdo_sqlsrv` en LNX01 y LNX02 (26/11) · ✅ **Portal CiberNova** (intranet de incidencias, BD `cibernova_portal` en el AG, 27/11) | ✅ Apache como recurso de Pacemaker con la VIP .27 y la réplica principal (26/11) · ✅ código igual en los dos nodos (`web-sync.sh`, 27/11) | ✅ Conmutación con toda la cadena: ≈ 29 s sin servicio, sin pérdida de datos (26/11) · ✅ conmutación con el portal (27/11) |
| FTP/SFTP | ✅ sshd con *chroot* para `G_SFTP` (grupo de dominio) en LNX01 y LNX02 (30/11) | ✅ Mismas claves de host en LNX01 y LNX02 y `/srv/sftp` copiado cada minuto desde el nodo con la VIP (27/11) · VIP .27 | ✅ PR-04 (30/11): ≈ 43 s, datos intactos |
| Base de datos | ✅ SQL Server 2025 configurado (19/11): Enterprise Developer en LNX01/LNX02, Express en BKP01, Always On activado | ✅ AG `sqlag_cibernova` en Pacemaker con VIP .27 (24/11) y base de datos `cibernova_pruebas` sincronizada (26/11) | ✅ Conmutación manual y caída de LNX01 (`qm stop`): ≈ 36 s sin servicio, RPO 0 (26/11) |
| Ficheros con DFS | ✅ FS01 y FS02 (23–24/11, en VirtualBox): espacio de nombres `\\cibernova.local\empresa` con ABE y cuatro carpetas · ✅ permisos NTFS y cuotas (26/11) | ✅ DFS-N con dos servidores + DFS-R (4 grupos, prueba OK) · ✅ prioridad de FS01 en las referencias (26/11) | ✅ PR-03 (4/12): con FS01 apagado, CLI01 pasa a FS02 y escribe; al volver, DFS-R replica y el cliente vuelve a FS01 |
| Usuarios y grupos con permisos y accesos | ✅ usuarios y grupos globales · ✅ 63 grupos `DL_`, permisos (matriz P-01 a P-44), carpetas personales, cuotas, perfiles y GPO (26/11–1/12) | — | ✅ 15 pruebas del Anexo I (3/12) |
| Backups | ✅ Bareos 25.1.3: Director + catálogo PostgreSQL en BKP01; copias de LNX01, LNX02 (con las BD del AG) y BKP01; calendario en horario de sesión (27/11) · ✅ FS01 con VSS (agente con `svc_backup`) y DC01 con el estado del sistema (`wbadmin`, copia manual) (1–2/12) | ✅ Copia a BKP02 de completas e incrementales (regla 3-2-1; incrementales desde el 2/12) · ✅ Director en espera en frío en BKP02 (27/11) | ✅ Restauración con SHA-256 y restauración desde BKP02 con BKP01 caída (PR-06, 27/11) · ✅ activación del Director en BKP02 (30/11) · ✅ restauraciones de FS01 (permisos incluidos) y de DC01 (1–2/12) |

---

## 1. Plataforma y host (Proxmox)

| ID | Tarea | Quién | Estado | Notas / evidencia |
|---|---|---|---|---|
| HV-01 | Instalar Proxmox VE, IP 192.168.202.3, `vmbr0` | Ambos | ✅ | Guía del hipervisor; capturas en la memoria |
| HV-02 | Script *PVE Post Install* | Ambos | ✅ | |
| HV-03 | Comprobar RAID 10 por hardware y almacenamiento (`lsblk`, `pvesm status`) | Max | ✅ | 17/11: un disco `sda` de 1,6 TB (RAID 10 por hardware), `local-lvm` LVM-thin 1,5 TB, `local` 98 GB (~24 GB libres) |
| HV-04 | NIC cableadas (`ip -br link`); si hay dos, bond active-backup | Max | ❓ | 17/11: solo `nic0` con cable (punto único de fallo aceptado). Preguntar si se puede cablear otra (Q-06). `vmbr1` sin uso conocido |
| HV-05 | Máscara /22 en `vmbr0` | Max | ✅ | 17/11: `vmbr0` = 192.168.202.3/22 |
| HV-06 | Orden de arranque de las VMs (DC → BKP → FS → LNX → clientes) y arranque automático | Ambos | ✅ | `qm set <id> --startup order=…` · **30/11 (Max):** `--startup order=1..8,up=60/60/20/20/30/30/15/15` (DC01, DC02, BKP01, BKP02, FS01, FS02, LNX01, LNX02) y **`onboot 0`** (decisión de Max: no se encienden solas); `pvesh create /nodes/PROC/startall --force 1` y `stopall` 📸 · clientes (132, 133) al final cuando estén |
| HV-07 | Usuario de Proxmox con permisos mínimos para `fence_pve` | Max | ✅ | 23/11: `fence@pve` con rol `FenceCiberNova` (`VM.PowerMgmt` + `VM.Audit`) solo sobre `/vms/128`–`130`. 📸 `proxmox_usuario-fence` |
| HV-08 | Rendimiento de Windows en Proxmox (VirtIO, agente QEMU) | Oriol | ✅ (descartado) | 27/11: importados con disco SATA y tarjeta E1000 y agente QEMU activado en Proxmox. Falta instalar los controladores VirtIO y el agente dentro de Windows y cambiar disco y tarjeta · **3/12 (Max): VirtIO se descarta antes del cierre** (cambiar disco y tarjeta de los Windows tiene riesgo); queda como mejora |
| HV-09 | Copia de las VMs (norma 2 del enunciado: "copias actualizadas de su infraestructura") | Max | ❓ | 27/11: no es obligatoria en la Fase 1 (la norma 2 la pide "especialmente antes de las fases de pentest") y no cabe en `local` (≈ 24 GB libres; ≈ 1.290 GB asignados en `local-lvm`). Pendiente de preguntar al profesorado por un disco externo o almacenamiento del centro. Hacer antes de la Fase 3 · **4/12:** opción valorada (sin hacer): volumen de copias de ≈ 400 GB dentro de `local-lvm` (1.137 GB libres; copias de ≈ 180–250 GB con `vzdump`); riesgos: mismo disco que las VMs y *thin pool* sobreasignado (diseño, pendientes) |

## 2. Identidades: Active Directory (Oriol)

| ID | Tarea | Estado | Notas / evidencia |
|---|---|---|---|
| AD-01 | Bosque `cibernova.local` en DC01 (.23) | ✅ | 16/11 |
| AD-02 | 23 OU (script 01 v2.1) | ✅ | 📸 hecha |
| AD-03 | 27 grupos globales (departamento, sede, transversales, becarios, política) | ✅ | 📸 hecha |
| AD-04 | Políticas de cuentas: general (12, complejidad, historial 10, 90 días, bloqueo 5/15 min) y PSO de 15 caracteres | ✅ | Script 02 v2.2 |
| AD-05 | Alta de los 89 empleados por script idempotente con cambio de contraseña obligatorio | ✅ | Script 02 v2.2, 📸 hecha |
| AD-06 | Becarios: caducidad 30/06/2027 y horario L-V 8-15 | ✅ | Script 02 |
| AD-07 | 6 cuentas `adm.` en Admins. del dominio (cuentas personales de Sistemas estándar) | ✅ | Script 02 |
| AD-08 | Cuentas especiales `recepcion.bcn`, `auditor.ext`, `svc_*` con sus restricciones | ✅ | Script 03, 26 comprobaciones OK |
| AD-09 | Borrar la OU vacía `Cuentasespeciales` (sin espacio) si quedó de la v1 | ✅ | Revisado el 18/11 (confirmado por Max) |
| AD-10 | Exportar DC01 a OVA e importarlo en Proxmox (VMID 123, IP .23 de nuevo) | ✅ | **No se hizo en la sesión 1 (D-05)**; primero en la sesión 2. Si el asistente falla, método manual · 📸 · la copia de VirtualBox no se vuelve a encender · **30/11:** importado el 27/11 (Oriol) y arrancado en Proxmox (123) con IP fija .23 de nuevo (Max) 📸 |
| AD-11 | DC02: instalación limpia y promoción con DNS y catálogo global **en VirtualBox** junto a DC01 (decisión del 19/11) | ✅ | 19/11 (guía 07, apartado 2). Hora desde DC01, GPO de dominio aplicadas, FSMO en DC01 · 📸 FSMO y licencia |
| AD-11b | Exportar DC01 y DC02 a OVA e importarlos en Proxmox (123 y 124, DC01 primero, IP de nuevo) | ✅ | **OVA exportadas e importadas el 27/11 (Oriol, memoria 2.9)**: 123 y 124 creadas y paradas; falta arrancar DC01, IP de nuevo y comprobar · De uno en uno (≈ 24 GB libres en `local`) · no volver a encender las copias de VirtualBox · 📸 `replsummary` y `nslookup` en Proxmox · **30/11 (Max):** DC01 y DC02 arrancados en Proxmox; la tarjeta nueva no tenía máscara ni DNS → IP fija (DC01 .23 con DNS .24 + 127.0.0.1; DC02 .24 con DNS .23 + 127.0.0.1); `ipconfig /registerdns`; `repadmin /replsummary` 0 errores y `/syncall /AdeP` correcto 📸 |
| AD-12 | Replicación DC01 ↔ DC02 (`repadmin /replsummary`, usuario de prueba) | ✅ | 19/11: 0 errores en las dos direcciones, 5 particiones correctas, SYSVOL compartido y en estado 4, usuario de prueba replicado. `dcdiag`: solo avisos DFSREvent/SystemLog de la promoción (16:27) · 📸 |
| AD-13 | Fuente de hora del PDC (DC01) | ✅ | 18/11: `hora.roa.es` y `es.pool.ntp.org` con `w32tm` (confirmado por Max) |
| AD-14 | Caducidad de `auditor.ext` al final de la Fase 3 | ❓ | Fecha sin comunicar |
| AD-15 | Uso real de `svc_web` y `svc_bbdd` en los servicios Linux (mínimo privilegio) | ⏳ Parcial | 26/11: la web entra en SQL Server con el login **`web_cibernova`** (SQL Server, no del dominio), creado en LNX01 y LNX02 con el **mismo SID** y solo con `db_datareader` + `db_datawriter` en su base de datos (decisión de Max). Mejora prevista: cambiarlo por `svc_web` del dominio (autenticación de AD con *keytab*) cuando los DC estén en Proxmox. `svc_bbdd` sin uso (mejora para la Fase 3, como `svc_web`) |
| AD-16 | Evaluación de Windows: `slmgr /rearm` antes del ≈ 9/05/2027 | ⏳ | Fase 3; revisar también DC02, FS01, FS02 |
| AD-17 | Script de **movimientos de personal** (baja, cambio de departamento, alta, becario → júnior) | ⏳ | Anexo I ap. 11-12: se aplican cuando lo indique el profesorado |

## 3. DNS (Oriol)

| ID | Tarea | Estado | Notas / evidencia |
|---|---|---|---|
| DNS-01 | Zona `cibernova.local` integrada en AD; tarjeta de DC01 solo con 127.0.0.1; reenviadores 8.8.8.8 y 1.1.1.1 | ✅ | 16/11 y 18/11 (la red del aula intercepta el DNS: bitácora 18/11) |
| DNS-02 | Configurar el DNS: actualizaciones seguras, sin transferencias, zona inversa, registros fijos de los Linux, limpieza | ✅ | Script 04 v1.0 ejecutado el 17/11 y deshecho con `84-deshacer-dns.ps1`; el 18/11 se volvió a configurar todo **por la interfaz gráfica** y se verificó (paso 8). Confirmado por Max |
| DNS-03 | Nombres de servicio hacia la VIP .27 (`www`, `sftp`, `sqlag`) | ✅ | Creados el 18/11 (nombres del diseño). El listener del AG se llamará `sqlag` |
| DNS-04 | DNS cruzado entre DC (DC01 → .24 + 127.0.0.1; DC02 → .23 + 127.0.0.1) y reenviador en DC02 | ✅ | 19/11: DNS cruzado (`ipconfig /all`). Reenviadores: DC02 → 8.8.8.8 y 1.1.1.1 (quitado DC01, que puso el asistente); DC01 → quitado DC02. Motivo: evita bucles y dependencia mutua. `nslookup` directo e inverso de lnx01 contra 127.0.0.1 en DC02 correcto |
| DNS-05 | `93-comprobar-dns.ps1 -Servidor 192.168.202.24`: DC02 responde lo mismo | ⏳ | 📸 |
| DNS-06 | Verificación final: `nslookup` (directa, inversa, SRV, Internet) y `dcdiag /test:dns` | ✅ | Confirmado por Max el 18/11 (paso 8 de la guía gráfica) |

## 4. Unión al dominio (todas las máquinas)

| ID | Tarea | Quién | Estado | Notas |
|---|---|---|---|---|
| DOM-01 | FS01 y FS02 en la OU Servidores | Oriol | ✅ | **FS01 (23/11) y FS02 (24/11), en VirtualBox:** cuenta preconfigurada en `OU=Servidores,OU=CiberNova`, unión por interfaz gráfica, `gpresult` con las GPO de servidores 📸 |
| DOM-02 | LNX01, LNX02, BKP01, BKP02 con realmd + SSSD, solo `G_Admin_Sistemas` | Max | ✅ | `realm list` 📸 · necesita Internet para `apt` ❓ · **30/11:** `realm join -v` (DC01 .23, `OU=Servidores`) en LNX01, LNX02, BKP01 y BKP02; `realm permit -g g_admin_sistemas@cibernova.local` (+ `g_sftp` en LNX01/LNX02); sudo en `/etc/sudoers.d/g_admin_sistemas`; `mkhomedir` 📸. **2/12:** `adm.miguel.torres` entra en LNX01 por SSH con `sudo` (`(ALL : ALL) ALL`) y `irene.moreno`, con su contraseña correcta, es rechazada (`pam_sss(sshd:account): Access denied`) 📸 |
| DOM-03 | CLI01 y BCN-RECEPCION en la OU Equipos | Oriol | ✅ | **30/11–1/12:** CLI01 → `Equipos\Barcelona` (se unió antes de crear la cuenta y se movió con `Move-ADObject`), BCN-RECEPCION (antes CLI02) → `Equipos\Recepcion` (`recepcion.bcn` solo puede iniciar sesión en ese equipo); comprobado en DC01 📸. Edición: Windows 11 Pro (confirmado 3/12) |
| DOM-04 | Host Proxmox (PROC) | — | ✅ | **No se une** (decisión de Max, 3/12): la plataforma de virtualización no debe depender de las VMs que aloja (si los DC no arrancan, no se podría entrar en Proxmox con cuentas del dominio) |
| DOM-05 | `Get-ADComputer` con todas las máquinas en su OU | Oriol | ⏳ Parcial | 📸 · **30/11:** `Get-ADComputer` en `OU=Servidores`: FS01, FS02, LNX01, LNX02, BKP01, BKP02 📸. Faltan los clientes en `OU=Equipos`. `dNSHostName` de los Linux sin el sufijo del dominio (`lnx01` en vez de `lnx01.cibernova.local`): mejora pendiente, no afecta a la unión ni a Kerberos |

## 5. Servidor de ficheros con DFS (Oriol)

| ID | Tarea | Estado | Notas / evidencia |
|---|---|---|---|
| FS-01 | FS01 (.25) y FS02 (.26): instalación limpia (VirtualBox → OVA → Proxmox), disco de datos | ✅ | **FS01 ✅ en VirtualBox (23/11):** 2 vCPU, 4 GB, sistema 50 GB, **datos 150 GB dinámico** (D: `Datos`, GPT, NTFS), confirmado por Max y Oriol. **FS02 ✅ en VirtualBox (24/11)** con los mismos recursos. **OVA exportadas e importadas el 27/11** (125 y 126, `sata0` 50 G + `sata1` 150 G, memoria 2.9); falta arrancarlas y comprobar DFS-R · **30/11 (Max):** FS01 y FS02 arrancadas en Proxmox con IP fija (.25/.26, DNS .23/.24); FS01 tenía la IP del DHCP del aula y el canal seguro roto (contraseña de la cuenta de equipo desincronizada) → `Test-ComputerSecureChannel -Repair` → `True`; FS02 sin puerta de enlace → `New-NetRoute`; DFS: 5 carpetas × 2 destinos `Online` 📸 |
| FS-02 | Espacio de nombres DFS de dominio `\\cibernova.local\empresa` con los nombres exactos del Anexo I (ap. 8) | ✅ (VirtualBox) | Raíz creada el 23/11 (`Domain V2`, modo 2008, ABE) con destino FS01 📸. Recursos `Personales$`, `Departamentos$`, `Proyectos$`, `Comun$` creados. **Carpetas del espacio de nombres creadas el 24/11** (`Comun`, `Departamentos`, `Personales`, `Proyectos` → `\\FS01\<Carpeta>$`, las cuatro `Online`) 📸. **FS02 como segundo servidor del espacio de nombres (24/11)** 📸 |
| FS-03 | Replicación DFS-R FS01 ↔ FS02; FS01 con prioridad en las referencias | ✅ (VirtualBox) | **DFS-R ✅ (24/11):** cuatro grupos de replicación, FS01 miembro principal, malla completa; prueba con `prueba-replicacion.txt` FS01 → FS02 📸. **26/11:** destinos de FS02 como *Último de todos los destinos* (`GlobalLow`) 📸, borrado replicado 📸, informe de estado de DFS-R con 0 errores 📸. Quinta carpeta `Perfiles` con la misma configuración |
| FS-04 | Estructura de carpetas creada por script | ✅ (VirtualBox) | `06-carpetas-permisos.ps1` v1.3 (26/11): 50 carpetas del Anexo I ap. 8 📸; replicadas a FS02 |
| FS-05 | **Matriz de permisos** P-01 a P-44 (carpetas en filas, grupos en columnas) | ✅ | `docs/fase1/08-matriz-permisos.md` v1.0 (26/11), simulada con los 89 usuarios del CSV: 0 errores · visto bueno de Max (3/12) |
| FS-06 | Grupos `DL_<Carpeta>_<Nivel>` y anidamiento `G_` → `DL_` (AGDLP) | ✅ | 63 grupos `DL_` + `G_RRHH_Nominas_Consulta` (script 06, 26/11); script 96 v1.2: 0 errores en FS01 y FS02 📸 · falta el diagrama de anidamientos (DOC-05) |
| FS-07 | Permisos NTFS según la matriz; decisión recurso compartido vs NTFS justificada | ✅ (VirtualBox) | **Decisión (23/11, visto bueno de Max):** recurso compartido con *Usuarios autentificados* Control total y permisos reales solo en NTFS (bitácora 23/11). **NTFS aplicados (26/11)** con el script 06 v1.3 (50 ACL) y comprobados con el 96 v1.2 en FS01 y FS02 (0 errores) 📸 · ejemplo manual de `RRHH\Nominas` por interfaz gráfica 📸 |
| FS-08 | Enumeración basada en acceso (ABE) en todos los recursos | ✅ | ✅ En la raíz DFS y en los cuatro recursos de FS01 (23/11) y de FS02 (24/11), `AccessBased` 📸 · pruebas 3, 5, 14 |
| FS-09 | Depósito `RRHH\Buzon_Documentacion` (P-10) e `Comun\Intercambio` (P-41) con CREATOR OWNER | ✅ (configurado) | Niveles D e I del script 06; `icacls` de Intercambio comprobado (26/11) · pruebas 7 y 8 pendientes (clientes) |
| FS-10 | Becarios con permisos reducidos sin denegaciones genéricas (P-17, P-21, P-31) y sin acceso nunca a Proyectos (P-38) | ✅ (configurado) | Grupos `G_Becarios_*` propios y una sola denegación (`DL_Proyectos_Denegar`), justificado en el documento 08 · prueba desde cliente pendiente |
| FS-11 | Auditoría de acceso en `Nominas`, `Expedientes` y `Proyectos\Sanitario`, también para Sistemas (P-11, P-39) | ✅ (configurado) | SACL (Todos, éxito y error) con el script 06; `auditpol` en FS01 → *Aciertos y errores* 📸 · prueba 15 pendiente |
| FS-12 | Carpetas personales `Personales\<usuario>` **creadas por el script de alta**, solo el usuario con Modificar | ✅ | **89 carpetas creadas (26/11)** con `07-personales-cuotas-perfiles.ps1` (solo el usuario con Modificar; H: en AD) 📸 · **decisión (Max, 3/12):** el alta son dos scripts, 02 en DC01 y 07 en FS01 (cada uno en su servidor); unirlos queda como mejora |
| FS-13 | Cuotas FSRM: 2 GB general, 5 GB Desarrollo y Sistemas, 500 MB becarios, aviso al 90 % y bloqueo | ✅ (configurado) | Script 07 (26/11): 3 plantillas con límite estricto y aviso al 90 % (evento); 89 cuotas en FS01 y 89 en FS02 📸 · aviso solo como evento (basta: Max, 3/12) · prueba 12 pendiente |
| FS-14 | (Valorable) vaciado automático de `Intercambio` (archivos de más de 30 días) | ⏳ | Tarea programada o FSRM |
| FS-15 | `svc_backup` con privilegio de copia en FS01/FS02 | ✅ (FS01) | **1–2/12 (Max):** inicio de sesión interactivo y por RDP denegado por `GPO_Dominio_CuentasServicio` (`G_Cuentas_Servicio`); en el grupo local Operadores de copia de seguridad de FS01; es la cuenta del agente de Bareos de FS01 (copias con VSS correctas). Restauraciones con LocalSystem mientras duran (decisión del 1/12). FS02 sin agente (réplica DFS-R) 📸 |

## 6. GPO, perfiles y unidades de red (Oriol)

| ID | Tarea | Estado | Notas |
|---|---|---|---|
| GPO-01 | Perfil **móvil** para Dirección y Comercial | ✅ | `ProfilePath` en los 16 usuarios "Movil" (script 07) y carpeta `Perfiles` en DFS con FS01 y FS02 (26/11) · **prueba 9 superada (3/12):** javier.lozano conserva el fondo al cambiar de cliente 📸 |
| GPO-02 | Perfil local con **redirección** de Documentos y Escritorio para el resto | ✅ | `GPO_Usuarios_Redireccion` (26/11) · **comprobado en CLI01 (3/12):** Documentos de daniel.carrasco en `\\cibernova.local\empresa\Personales\daniel.carrasco`, disponible sin conexión 📸 |
| GPO-03 | Perfil **obligatorio** para `recepcion.bcn` | ✅ | 1/12: `NTUSER.MAN`, solo lectura (memoria 2.11) · **prueba 10 superada (3/12):** el fondo no se conserva al volver a entrar 📸 |
| GPO-04 | Unidades H:, G:, P: (solo con acceso a algún proyecto) y S: (también recepcion) | ✅ | H: en la cuenta de AD (script 07); G:, P:, S: con `GPO_Usuarios_Unidades` · **comprobado en CLI01 (3/12)** con daniel.carrasco: H:, G:, P: y S: 📸 |
| GPO-05 | Denegar inicio de sesión interactivo a `G_Cuentas_Servicio` | ✅ | `GPO_Dominio_CuentasServicio` (script 05 v1.1, 18/11), aplicada en DC01; script 94: 25 OK |
| GPO-06 | Cuentas `adm.` sin inicio de sesión en equipos de usuarios | ✅ | `GPO_Equipos_SinCuentasAdm` (18/11) · **3/12:** `adm.miguel.torres` no puede iniciar sesión en CLI01 (script 98, `-IncluirGPO06`) 📸 |
| GPO-07 | Firewall de Windows por GPO (compensación de la red plana) | ✅ | `GPO_Dominio_Firewall` (18/11), aplicada en DC01 (3 perfiles activados); falta comprobarla en el resto al unirlos |
| GPO-08 | Auditoría avanzada de acceso a archivos en FS01/FS02 | ✅ | `GPO_Servidores_Auditoria` creada y vinculada (18/11); **aplicada en FS01 y FS02** (`gpresult`, 23 y 24/11). SACL de las carpetas aplicadas el 26/11 (FS-11) |

## 7. Clientes de prueba (Oriol)

| ID | Tarea | Estado | Notas |
|---|---|---|---|
| CLI-01 | Instalar CLI01 (.32) y BCN-RECEPCION (.33) con Windows 11 que permita dominio | ✅ | **30/11–1/12:** instalados en VirtualBox (en Proxmox la ISO no arrancaba), BIOS clásica y `LabConfig`, importados como 132 y 133 con IP fija; segunda tarjeta en `vmbr1` con IP de Kea (10.10.10.100 y .101) 📸 |
| CLI-02 | Unirlos al dominio en su OU | ✅ | DOM-03 · registros DNS `cli01` .32 y `bcn-recepcion` .33 📸 |

## 8. Servidores Linux: base (Max)

| ID | Tarea | Estado | Notas |
|---|---|---|---|
| LNX-01 | LNX01 instalada de cero en VirtualBox y exportada a OVA | ✅ | 17/11, D-03 |
| LNX-02 | Importar LNX01 en Proxmox (VirtIO), IP .28 en `ens18` | ✅ | 17/11, VMID 128, importación manual (el asistente falló); netplan fijo e instantánea `base-limpia` |
| LNX-03 | WEB01 (usaba la .25 de FS01) | ✅ | Borrada el 17/11 con las demás VMs antiguas (100–107) |
| LNX-04 | LNX02, BKP01 y BKP02 con Ubuntu 24.04 | ✅ | LNX02 (129, .29) y BKP01 (130, .30) clonadas de LNX01 el 17/11 (opción A) y personalizadas (BKP01 el 18/11). BKP02 (131, .31) clonada el 19/11 de la instantánea `base-limpia` (sin SQL Server) y personalizada. Las cuatro con el mismo kernel (6.8.0-151). 📸 `*_personalizado`, `*_kernel*` |
| LNX-05 | IP fija, DNS .23/.24, hora con los DC en las cuatro | ✅ | Guía 07, apartado 3.3 · **30/11:** IP fija (desde el 17–19/11); DNS del dominio con `/etc/systemd/resolved.conf.d/cibernova.conf` (.23/.24, `Domains=~cibernova.local`, sin tocar `ens18`) en las cuatro; hora sincronizada (`timedatectl`) 📸 · `configs/linux/resolved/cibernova.conf` |
| LNX-06 | Firewall (ufw/nftables) solo con los puertos necesarios | ✅ | 26/11: `ufw` en LNX01 y BKP01. **27/11:** LNX02 con las mismas 15 reglas; BKP02 con 22/tcp y 9103/tcp (desde .30, y desde .28/.29 para restaurar). Reglas de Kea (67/udp y 8000/tcp) solo en `ens19` de LNX01 y LNX02. **1–2/12:** 9103 de BKP01 y BKP02 abierto también a FS01 (.25) y DC01 (.23). Ver `configs/linux/ufw/reglas-ufw.md` 📸 |
| LNX-07 | Salida a Internet para `apt` desde el rango .23–.33 | ✅ | 17/11 con LNX01 (DNS públicos en netplan porque el DNS del aula no responde) |

## 9. Base de datos: SQL Server 2025 AG (Max)

| ID | Tarea | Estado | Notas |
|---|---|---|---|
| DB-01 | SQL Server 2025 Enterprise Developer en LNX01 y LNX02 | ✅ | 19/11: `mssql-conf setup` (opción 2), `hadr.hadrenabled 1` y Agente activado. `sqlcmd` → Enterprise Developer, `alwayson = 1`. 📸 `lnx0x_mssql-status`, `lnx0x_mssql-comprobacion` |
| DB-02 | SQL Server Express en BKP01 (réplica de solo configuración) | ✅ | 19/11: `mssql-conf setup` (opción 4) y `hadr.hadrenabled 1` (sin Agente: Express no lo incluye). `sqlcmd` → Express, `alwayson = 1`. Falta añadirla al AG como réplica de solo configuración (DB-03/04). 📸 `bkp01_mssql-*` |
| DB-03 | Always On AG con commit síncrono, endpoints con certificados | ✅ | 24/11: certificado `dbm_certificate` (hasta 31/12/2028) en los tres; *endpoints* 5022 con AES (`ALL` en LNX01/LNX02, `WITNESS` en BKP01); AG `sqlag_cibernova` (`EXTERNAL`), `lnx01`/`lnx02` síncronas y `bkp01` `CONFIGURATION_ONLY`, las tres `CONNECTED`. 📸 `*_endpoint`, `lnx01_crear-ag`, `lnx01_replicas-ag` |
| DB-04 | AG como recurso de Pacemaker, listener en la VIP .27 | ✅ | 24/11: `pacemakerLogin`, recurso `ag_cluster` y VIP .27. **26/11:** base de datos `cibernova_pruebas` (recuperación completa + copia) añadida al AG con *seeding* automático → `SYNCHRONIZED`/`HEALTHY` en LNX01 y LNX02; conmutación manual con `pcs resource move ... --promoted` (en los dos sentidos) y caída real de LNX01 (`qm stop 128`): conmutación automática con *fencing*, sin pérdida de datos. Punto de control del 1/12 cumplido (sin plan B) 📸 `2026-11-26_sesion04_*` |
| DB-05 | Base de datos de la aplicación web | ✅ | 27/11: `cibernova_portal` en el AG (`configs/linux/web/portal/cibernova_portal.sql` v1.0), `SYNCHRONIZED`/`HEALTHY` en lnx01 y lnx02; `web_cibernova` solo con `SELECT`/`INSERT`/`UPDATE` en `dbo.incidencias`; `backup_cibernova` con `db_backupoperator` 📸 |
| DB-06 | Acceso a la BBDD solo desde los nodos web y BKP01 | ✅ | 1433/tcp solo desde .28, .29 y .30 en LNX01, BKP01 (26/11) y LNX02 (27/11) 📸 |

## 10. Clúster Pacemaker + Corosync (Max)

| ID | Tarea | Estado | Notas |
|---|---|---|---|
| HA-01 | Clúster `cibernova-g3` de **3 nodos (LNX01, LNX02, BKP01)** en unicast (knet), sin qdevice | ✅ | 23/11: 3 nodos `Online`, `Quorate: Yes` (3 votos, quórum 2). Decisión del 23/11: BKP01 es nodo porque aloja la réplica de solo configuración. 📸 `pcs-status-3-nodos`, `quorum` |
| HA-02 | Fencing `fence_pve` contra Proxmox | ✅ | 23/11: recurso `fence-proxmox` con `pcmk_host_map`. Prueba real: `pcs stonith fence lnx02` → reinicio correcto, quórum mantenido. 📸 `fence-lnx02-*` |
| HA-03 | VIP .27 junto al primario del AG | ✅ | 24/11: `virtualip` (`IPaddr2`, /22) con colocación `INFINITY` con la réplica `Promoted` y orden `promote → start` (`Mandatory`). `Started lnx01`, .27 en `ens18` de LNX01. 📸 `lnx01_pcs-status-vip` |

## 11. Web (Max)

| ID | Tarea | Estado | Notas |
|---|---|---|---|
| WEB-01 | Decidir la aplicación web (debe usar SQL Server) | ✅ | 27/11 (Max): **interna y sencilla: Portal CiberNova**, intranet de incidencias de Sistemas (`index.php` v1.1, `/var/www/html/portal`, `640 root:www-data`). Alternativas: Moodle, WordPress/Joomla (sin SQL Server), web estática. Autenticación contra el AD desde Apache (`mod_authnz_ldap`) cuando estén los DC ⏳ 📸 |
| WEB-02 | Apache mpm_event + PHP-FPM + driver ODBC + `sqlsrv` en LNX01 y LNX02 | ✅ | 26/11: Apache 2.4.58 (`mpm_event`), PHP-FPM 8.3.6, `proxy_fcgi`, `sqlsrv` y `pdo_sqlsrv` 5.13.3 (PECL) en los dos nodos. Página `bbdd.php` que entra por la VIP con `web_cibernova` (credenciales en `/etc/cibernova/web.ini`, `640 root:www-data`, fuera de la carpeta web) 📸 |
| WEB-03 | Mismo contenido web en los dos nodos | ✅ | 27/11 (Max): `scripts/linux/web-sync.sh` v1.0 + cron cada minuto desde el nodo con la VIP; clave `/root/.ssh/web_sync` restringida con `rrsync` a `/var/www/html`. `web.ini` se mantiene a mano. Probado: fichero nuevo y borrado propagados 📸 |
| WEB-04 | Apache como recurso de Pacemaker con la VIP | ✅ | 26/11 (opción A, decisión de Max): recurso `apache` (`ocf:heartbeat:apache`, comprueba `server-status` cada 20 s), `apache2` quitado del arranque de systemd; colocación `INFINITY` con `virtualip`, orden `virtualip` → `apache` y `avoids bkp01`. Conmutación probada: la web sigue a la réplica principal 📸 |

## 12. SFTP (Max)

| ID | Tarea | Estado | Notas |
|---|---|---|---|
| SFTP-01 | SFTP con chroot en LNX01 y LNX02 | ✅ | **30/11 (Max):** `/etc/ssh/sshd_config.d/60-sftp-cibernova.conf`: `Match Group g_sftp@cibernova.local`, `ChrootDirectory /srv/sftp/%u`, `ForceCommand internal-sftp -l INFO`, sin TTY ni redirecciones; `/srv/sftp/<usuario>` de root 755 con `datos` del usuario 700. Pruebas: `ssh` → solo SFTP; `sftp` por la VIP → `pwd` = `/`, subida a `datos`, `cd /etc` imposible 📸 · `configs/linux/ssh/60-sftp-cibernova.conf`. Pendiente (mejora): registro de las operaciones con ficheros dentro del *chroot* (`/dev/log`) |
| SFTP-02 | Quién usa el SFTP (usuarios de AD o locales) y qué carpeta | ✅ | 27/11 (Max): usuarios del dominio (grupo `G_SFTP`, decidido el 30/11), carpeta `/srv/sftp` · **30/11:** grupo de dominio **`G_SFTP`** (`OU=Grupos`; usuaria de prueba `sara.hidalgo` (confirmada 3/12); `G_SFTP` no está en el script 01: creado a mano y documentado (decisión del 3/12)); alta sin *cambiar la contraseña en el siguiente inicio* (una cuenta solo SFTP no puede cambiarla) |
| SFTP-03 | Mismas claves de host SSH en los dos nodos (sin aviso tras conmutar) y mismos datos | ✅ | 27/11: claves de host de LNX01 copiadas a LNX02 (misma huella); `sftp-sync.sh` v1.0 + cron cada minuto desde el nodo con la VIP, probado en los dos sentidos (RPO 1 min). Falta la prueba de caída del SFTP con usuarios del dominio 📸 · **30/11:** prueba de caída (PR-04): tras `qm stop 128`, sara entra por la .27 en LNX02 sin aviso de huella y con su fichero |

## 13. DHCP (Oriol, 27/11; diseño de Max)

| ID | Tarea | Estado | Notas |
|---|---|---|---|
| DHCP-01 | Dónde funciona el DHCP | ✅ | **Red aislada `vmbr1`** (27/11): en la red del aula repartiría IP a cualquier equipo del centro mientras el servidor estuviera encendido. `vmbr1` venía creado por defecto, sin tarjeta física y sin uso (comprobado) |
| DHCP-02 | Kea HA hot-standby en LNX01/LNX02 | ✅ | 27/11: `ens19` (10.10.10.28/.29) por Oriol; Kea 2.4.1 por Max (`configs/linux/kea/kea-dhcp4.conf` v1.1): solo `ens19`, *pool* .100–.200, 1 h, solo `domain-name`, HA hot-standby con escuchador HTTP integrado (8000/tcp), `max-unacked-clients` 0. `ha-heartbeat`: los dos en `hot-standby`. Falta PR-05. Los clientes CLI01/BCN-RECEPCION siguen en la red del aula con IP fija 📸 · **30/11:** PR-05 superada |

## 14. Copias de seguridad: Bareos (Max, con Oriol para Windows)

| ID | Tarea | Estado | Notas |
|---|---|---|---|
| BKP-01 | Bareos Director + almacenamiento en BKP01; almacenamiento en BKP02 | ✅ | 27/11: Bareos 25.1.3, catálogo PostgreSQL 16 local, disco de 200 GB en BKP01 y BKP02 (`/srv/bareos`), TLS 1.3, Media Type `File` y `FileBKP02`. Ver `configs/linux/bareos/` 📸 |
| BKP-02 | Agentes en los Windows (FS con VSS, DC con estado del sistema) y en los Linux | ✅ | 27/11: agentes en LNX01, LNX02 y BKP01 (FileSet `CiberNovaLinux` y `CiberNovaBKP01`). **1/12:** FS01 (`fs01-fd`, FileSet `CiberNovaFS01` con VSS, trabajo `backup-fs01`): copia 27 y restauración 28 con el mismo SHA-256 y los mismos permisos 📸. **2/12:** DC01 (`dc01-fd`, LocalSystem, estado del sistema con `wbadmin` en un disco D: de 30 GB, trabajo `backup-dc01` manual): copia 36 (13,6 GB) y restauración 53 con SHA-256 idéntico 📸. 9103 abierto a .25 y .23 en BKP01 y BKP02. FS02 sin agente (réplica DFS-R). Ver `configs/windows/bareos/` |
| BKP-03 | Copia de SQL Server desde la secundaria | ✅ | 27/11: `scripts/linux/bareos-sql-backup.sh` v1.2 (`ClientRunBeforeJob`): `COPY_ONLY` en la secundaria sincronizada (o en la principal si no hay ninguna), `cibernova_pruebas` y `cibernova_portal`, login `backup_cibernova` (`db_backupoperator`) 📸 |
| BKP-04 | Copy jobs BKP01 → BKP02 (3-2-1), programación y retenciones según RPO/RTO | ✅ | 27/11: pool `Copia-BKP02`, `Next Pool`, trabajo `copia-a-bkp02` (`PoolUncopiedJobs`); calendario `CiberNova-Sesiones` (Full martes 16:45, Incremental jueves 18:30), catálogo prioridad 11, copia prioridad 15. RPO de 2 a 5 días (aceptado, 3/12) 📸 · **2/12 (hallazgo):** `copia-a-bkp02` solo copiaba el *pool* `Full`; las incrementales se quedaban solo en BKP01. Corregido con el trabajo `copia-a-bkp02-inc` (`Pool = Incremental`, mismo calendario); incrementales pendientes copiadas 📸 · **4/12 (corrección):** la programación `CiberNova-Copia` ya tenía `Pool=Incremental` los jueves y `copia-a-bkp02` ya copiaba las incrementales; con los dos trabajos, cada copia llegó dos veces a BKP02 (3/12). `copia-a-bkp02-inc` desactivado (`Enabled = no`); `status scheduler` correcto 📸 |
| BKP-05 | Director en *cold standby* en BKP02 + copia del catálogo | ✅ | 27/11 (opción A): Director y PostgreSQL instalados en BKP02, Director `disabled`; `scripts/linux/bareos-standby-sync.sh` v1.0 (cron cada 30 min en BKP01) envía `/etc/bareos` y `pg_dump` del catálogo a `/srv/bareos/standby`. ⏳ Prueba de activación y procedimiento en el manual (DOC-04) 📸 · **30/11: prueba de activación hecha** (rol `bareos` sin contraseña por autenticación `peer`, catálogo de las 19:30 cargado: 11 trabajos; `list volumes` con los volúmenes de BKP01 y BKP02); hallazgo: 9102 de LNX01/LNX02 abierto también desde .31 📸. Procedimiento en DOC-04 |

## 15. Pruebas y evidencias (obligatorias)

| ID | Tarea | Estado | Notas |
|---|---|---|---|
| PR-01 | **15 pruebas del Anexo I** (ap. 10) con captura cada una | ✅ | **3/12:** 1–8 y 11–14 con `98-pruebas-anexo1.ps1` (CLI01, como administrador), 9 y 10 a mano, 15 con `-Modo Auditoria` en FS01. Todas con el resultado esperado; 4 líneas rojas de la v1.0 eran fallos de comprobación del script (corregidos en la v1.1). Memoria técnica 2.12 📸 |
| PR-02 | Caída de AD/DNS: DC01 apagado, el cliente sigue | ✅ | **4/12 (Max):** DC01 apagado con `shutdown /s` (13:44); CLI01: `LOGONSERVER` = `\\DC02`, DNS y DFS correctos; LNX01: SSSD con dc02 e `id` correcto; DC02: DNS correcto y error 1722 hacia DC01; DC01 de vuelta (14:02): `repadmin` 0 errores. Antes de apagar, error 8524 por el arranque, resuelto con `repadmin /syncall` (memoria 2.3.13) 📸 |
| PR-03 | Caída de ficheros: FS01 apagado, DFS sigue con FS02 | ✅ | **4/12 (Max):** FS01 apagado (14:06); CLI01 pasa de `\\FS01\Comun$` a `\\FS02\Comun$` (≈ 40 s) y crea un fichero en `Intercambio` (en la raíz de `Comun`, acceso denegado: correcto, P-41); FS01 de vuelta (14:09): fichero replicado y cliente otra vez en FS01 (memoria 2.3.13) 📸 |
| PR-04 | Caída de BBDD/web/SFTP: LNX01 apagado, la VIP pasa a LNX02 | ✅ | **BBDD ✅ (26/11):** `qm stop 128` con LNX01 principal → *fencing* (17:34:34), LNX02 principal, VIP en LNX02, ≈ 36 s sin servicio (36 de 189 pings perdidos), 0 datos perdidos, LNX01 vuelve sola como secundaria. **Web ✅ (26/11):** conmutación con la cadena completa (VIP → Apache → PHP → SQL Server) ≈ 29 s. (el 26/11 faltaba el SFTP) · **Web y SFTP ✅ (30/11):** `qm stop 128` con LNX01 principal; bucle de `curl` cada segundo desde PROC: último 200 20:37:33, primero 20:38:16 → **≈ 43 s sin servicio**; LNX02 con principal, VIP y Apache; SFTP de sara por la .27 con su fichero; LNX01 vuelve sola 📸 |
| PR-05 | Caída de DHCP: el nodo en espera responde | ✅ | **30/11 (Max):** contenedor LXC 199 (Debian 12, solo `vmbr1`, fuera del dominio) → 10.10.10.100, concesión en los dos Kea; Kea parado en LNX01 → `DHCPACK of 10.10.10.100 from 10.10.10.29`, LNX02 `partner-down`; Kea de vuelta → los dos `hot-standby` 📸 |
| PR-06 | Restauración de copias (archivo, BBDD) y con BKP01 apagado | ✅ | 27/11: restauración con SHA-256 idénticos (trabajo 3) y de la BD (36 filas, id máx. 4002); con el almacenamiento de BKP01 parado, restauración desde BKP02 (trabajo 9: 2.225/2.225 ficheros, SHA-256 idénticos, `.bak` recuperado). Hallazgo: 9103 de BKP02 abierto a .28/.29 📸 · **Windows (1–2/12):** fichero de `RRHH\Nominas` restaurado en FS01 con el mismo SHA-256 y los mismos permisos (28) y fichero de la copia de DC01 con SHA-256 idéntico (53) 📸 |
| PR-07 | Movimientos de personal del Anexo I ap. 11 cuando lo indique el profesorado | ⏳ | |

## 16. Entregables y gestión

| ID | Entregable | Estado | Qué falta |
|---|---|---|---|
| DOC-01 | Documento de diseño (memoria, **diagramas**, justificación, plan de direccionamiento) | ⏳ Borrador v0.18 | ✅ Diagramas en `docs/diagramas` (3/12: red, redundancia, clúster, copias, identidades); cerrar propuestas de recursos y RPO/RTO |
| DOC-02 | Guía de instalación reproducible del hipervisor | ⏳ Borrador v0.4 | Comprobaciones del host, importación de OVA |
| DOC-03 | Memoria técnica de la infraestructura desplegada | ⏳ En curso | Cada servicio al terminarlo |
| DOC-04 | Manual de operación y plan de recuperación | ✅ v1.0 (3/12, falta revisión de Max y Oriol) | `docs/fase1/04-manual-operacion.md`: operación diaria, mantenimiento, copias y restauraciones, 13 escenarios de recuperación (los no probados, marcados) y pruebas realizadas. |
| DOC-05 | Inventario de servicios, usuarios y grupos (matriz de permisos, diagrama de OU y grupos, scripts, evidencias) | ⏳ Parcial | FS-05, FS-06, PR-01 |
| DOC-06 | Anexo de necesidades de IA | ✅ v1.0 (3/12, falta revisión) | `docs/fase1/06-anexo-ia.md`: métricas, tareas repetitivas e ideas para la Fase 2 |
| DOC-07 | Calendario inicial y seguimiento | ✅ | `docs/gestion/calendario-fase1.md` en el repositorio, al que tiene acceso el profesorado (3/12); replanificado por el cierre del 4/12 (D-04) |
| DOC-08 | Bitácora con todos los desfases | ⏳ Continuo | |
| DOC-09 | Repositorio Git: commits significativos con conventional commits | ⏳ Continuo | **Todo subido el 4/12**. GitHub va por la V24 (`b08a8fd`, 3/12); V25 el 4/12 (última antes del cierre). Los 3 primeros commits salen con autor Claude (registrado en la bitácora 19/11); los nuevos, con autoría de Max u Oriol. Primeros ficheros reales de Linux en `configs/linux/` (V21). `scripts/linux` y `docs/diagramas` ya con contenido |
| DOC-10 | Memoria del proyecto (Google Doc → `docs/Proyecto-memoria.pdf`) | ✅ | PDF del 4/12, 223 páginas, con las pruebas del Anexo I; además `docs/pruebas-anexo1.pdf` con los resultados y capturas de las pruebas |
| DOC-11 | Defensa: 5-10 min, los dos participan, demo funcional | ⏳ | **Martes 15/12/2026** (3/12); ensayo y demo en la sesión del 10/12 |

## 17. Preguntas para el profesorado

| ID | Pregunta | Afecta a |
|---|---|---|
| Q-01 | ~~¿Se permite un DHCP propio en la red del aula?~~ Resuelto: DHCP en la red aislada `vmbr1` (27/11) | DHCP-01 |
| Q-02 | ~~¿Se esperan VLAN en la Fase 1?~~ 3/12: el resto de grupos las tiene. Decisión (Max): no se toca la red antes del cierre; segmentación con VLAN y 2 OPNsense en HA diseñada para la Fase 3 (diseño 3.11) | Diseño 3.11 |
| Q-03 | DNS: interceptado (comprobado 17–18/11), se mantienen los reenviadores 8.8.8.8 y 1.1.1.1. ~~NTP~~ **3/12: `w32tm /stripchart /computer:hora.roa.es` desde DC01 funciona**: la red deja pasar NTP | LNX-07, AD-13, DNS-06 |
| Q-04 | ~~Fecha de la defensa~~ **Martes 15/12/2026**; las sesiones del 10/12 y el 15/12 sirven para la demo y la defensa (3/12) | DOC-11, calendario |
| Q-05 | Fin de la Fase 3 (caducidad de `auditor.ext`) | AD-14 |
| Q-06 | ¿Se puede cablear una segunda NIC del host? Depende del centro: riesgo aceptado en la Fase 1 | HV-04 |
