# Anexo de necesidades de IA – Fase 1

**Grupo 3:** Max (Linux) · Oriol (Windows)
**Versión:** 1.0 · 03/12/2026 (Max confirmó el 3/12 que el detector de anomalías en los registros es la línea principal para la Fase 2)

> El enunciado pide un documento breve con tres cosas: **qué métricas genera la infraestructura**, **qué tareas son repetitivas** y **qué ideas de automatización o IA podrían aplicarse en la Fase 2**. La Fase 2 se monta en los servidores Linux.

---

## 1. Métricas y registros que genera la infraestructura

Todo esto ya existe hoy en las máquinas. La columna «Utilidad» dice qué se podría detectar con esos datos.

| Fuente | Dónde está | Qué contiene | Utilidad para la IA |
|---|---|---|---|
| **Inicios de sesión SSH/SFTP** | `journalctl -u ssh` en LNX01/LNX02 (y el resto de Linux) | Usuario, IP de origen, éxito o fallo, sesiones SFTP con *chroot* | Fuerza bruta, accesos a horas raras, IP nuevas |
| **Accesos denegados por grupo** | `journalctl` de `sshd` con `pam_sss` | Usuario del dominio rechazado en la fase `account` | Usuarios que intentan entrar donde no tienen permiso |
| **Firewall `ufw`** | `/var/log/ufw.log` (`[UFW BLOCK]`) en los cuatro Linux | IP y puerto de origen y destino de cada conexión bloqueada | Escaneos de puertos (la red del aula es compartida con otros grupos) |
| **Apache** | `/var/log/apache2/access.log` y `error.log` en el nodo activo | Peticiones, códigos HTTP, IP, agente de usuario | Picos de errores 4xx/5xx, rutas raras, rastreo de la web |
| **SQL Server** | `/var/opt/mssql/log/errorlog` y vistas `sys.dm_hadr_*` | Inicios de sesión fallidos (18456), estado y salud del AG, conmutaciones | Fallos de autenticación, AG degradado |
| **Pacemaker y Corosync** | `journalctl -u pacemaker -u corosync`, `pcs stonith history` | Conmutaciones, *fencing*, recursos fallidos, tiempos de cada acción | Conmutaciones inesperadas, nodos inestables |
| **Kea DHCP** | `/var/lib/kea/kea-leases4.csv`, `journalctl -u kea-dhcp4-server` | Concesiones (MAC, IP, hora), cambios de estado HA | Equipos desconocidos en la red, `partner-down` |
| **Bareos** | Catálogo PostgreSQL de BKP01 (tablas `Job`, `File`, `Media`) | Por trabajo: estado, duración, ficheros, bytes, errores | **Datos ya estructurados**: copias que fallan, que tardan más o que de repente pesan mucho más (posible cifrado por *ransomware*) |
| **Scripts de sincronización** | `/var/log/web-sync.log`, `sftp-sync`, `/var/log/bareos-standby-sync.log` | Errores de las copias cada minuto o cada 30 min | Réplicas que dejan de sincronizar |
| **Seguridad de Windows** | Registro *Security* de los DC, FS01 y FS02 | Inicios de sesión (4624/4625), bloqueos de cuenta (4740), accesos a ficheros auditados (4663) en `RRHH\Nominas`, `RRHH\Expedientes` y `Proyectos\Sanitario` | Accesos a datos sensibles fuera de lo normal, cuentas bloqueadas |
| **DFS Replication** | Registro *DFS Replication* de FS01 y FS02 | Inicio y parada del servicio, conflictos, errores de replicación | Replicación atascada, conflictos de ficheros |
| **FSRM** | Registro *Aplicación* de FS01 y FS02 | Aviso al 90 % de la cuota | Usuarios que se acercan al límite, crecimiento anormal |
| **Directory Service / DNS** | Registros de DC01 y DC02 | Errores de replicación y de DNS | AD degradado |
| **Proxmox** | *Task History*, `pvesh get /nodes/PROC/status`, gráficas RRD de cada VM | CPU, RAM, disco y red de cada VM y del host; arranques, paradas y *fencing* | Consumo fuera de lo normal, *thin pool* cerca del límite |

**Métricas medidas en la Fase 1** que sirven como referencia («lo normal»): conmutación de la base de datos y la web en ≈ 29–43 s, copia completa de FS01 con 148 elementos, copia del estado del sistema de DC01 de ≈ 13 GB en 7 min, RPO 0 en el AG.

---

## 2. Tareas repetitivas

| Tarea | Cada cuánto | Cómo se hace hoy | Problema |
|---|---|---|---|
| Comprobación de salud tras el arranque (clúster, AG, web, DHCP, copias, AD, DFS, hora) | Cada sesión | ≈ 18 comandos en 8 máquinas (manual de operación, apartado 2.3) | Lento; fácil olvidarse de uno |
| Revisar que las copias del martes y del jueves han ido bien y han llegado a BKP02 | 2 veces por semana | `bconsole` a mano | El 2/12 se descubrió que las incrementales no se copiaban a BKP02 desde el 27/11 (hallazgo BKP-04) |
| Revisar los bloqueos de `ufw` y los accesos fallidos | Sin hacer de forma sistemática | `grep` en varios ficheros | Nadie lo mira si no hay un problema |
| Altas, bajas y cambios de departamento | Cuando lo pide RRHH | Scripts 02 y 07, en dos servidores | Pasos en dos máquinas y comprobación con los scripts 91 y 96 |
| Restaurar un fichero de FS01 | Bajo demanda | Cambiar la cuenta del agente a LocalSystem, restaurar y volver a `svc_backup` | Si se olvida el último paso, el agente se queda con LocalSystem (el 1/12 pasó) |
| Arranque y apagado ordenados | Cada sesión | `pvesh` + `pcs cluster stop` + no apagar durante las copias | Apagar en mal momento corta copias |
| Medir y documentar tiempos de conmutación y pruebas | Cada prueba | Bucles de `ping`/`curl` y lectura a mano del registro | Mucho trabajo manual para sacar una cifra |
| Registrar en la bitácora lo que se hizo | Cada sesión | A mano | Se olvidan detalles |

---

## 3. Ideas de IA y automatización para la Fase 2

Las tres líneas del enunciado, aplicadas a esta infraestructura:

### 3.1 Detector de anomalías en los registros (monitorización inteligente) · **línea principal elegida** (Max, 3/12)

- **Qué:** reunir los registros del apartado 1 en un servidor Linux y entrenar un modelo de detección de anomalías (por ejemplo, *Isolation Forest* sobre contadores por ventana de tiempo: inicios de sesión fallidos, bloqueos de `ufw`, errores HTTP, accesos a carpetas auditadas, tamaño y duración de las copias) que genere **alertas con contexto** («5 veces más inicios de sesión fallidos que lo normal desde 192.168.x.x contra la VIP»).
- **Por qué:** cubre a la vez seguridad (fuerza bruta, escaneos, accesos a nóminas) y operación (copias anormales, replicación parada) y aprovecha que Bareos ya guarda sus datos estructurados.
- **KPI posibles:** porcentaje de anomalías inyectadas que se detectan, falsos positivos por día, tiempo desde el evento hasta la alerta.
- **Limitación:** los servidores solo están encendidos ≈ 4 h a la semana, así que habrá pocos datos reales. Se combinarán con **datos sintéticos** para entrenar y se validará con los datos reales del entorno, como pide el enunciado.

### 3.2 Asistente conversacional sobre la documentación

- **Qué:** un asistente (RAG) que responda con la documentación del repositorio: manual de operación, memoria técnica, bitácora, matriz de permisos. Ejemplos: «¿cómo restauro un fichero de FS01?», «¿qué grupos tienen acceso a `Proyectos\Sanitario`?», «¿qué pasó con la VIP el 27/11?».
- **Por qué:** la documentación ya es grande (la memoria técnica tiene unas 1.400 líneas) y sirve para que un técnico nuevo encuentre los procedimientos.

### 3.3 Automatización asistida

- **Comprobación de salud automática:** un script que ejecute las comprobaciones del manual (apartado 2.3) en todas las máquinas y devuelva un resumen; la IA lo explica en lenguaje natural y propone la acción del plan de recuperación.
- **Vigilancia de copias:** aviso si un trabajo de Bareos falla, si una copia no llega a BKP02 o si el agente de FS01 se queda con LocalSystem después de una restauración.
- **Acciones con supervisión:** que la IA proponga el comando (por ejemplo, `pcs resource cleanup` tras un arranque en frío) y una persona lo confirme.

---

## 4. Qué haría falta preparar

| Necesidad | Detalle | Estado |
|---|---|---|
| Centralizar los registros | `rsyslog`/`journald` de los Linux y reenvío de eventos de Windows (o un agente) hacia un servidor Linux | Por hacer en la Fase 2 |
| Dónde se ejecuta la IA | Un servidor Linux. El rango .23–.33 está todo asignado: reutilizar una IP o pedir más al profesorado (con la segmentación de la Fase 3 se liberan direcciones del aula) | Por decidir en la Fase 2 |
| Recursos | El host tiene ≈ 88 GB de RAM libres; CPU sin GPU | Suficiente para modelos clásicos de detección de anomalías |
| Registro de operaciones SFTP | Hoy no se guardan las operaciones con ficheros (falta `/dev/log` en el *chroot*) | Mejora pendiente de la Fase 1 |
| Protección de los datos | Los registros contienen nombres de usuario e IP: acceso restringido y mínimo necesario (control de la Fase 3, ISO 27001) | Por definir |
