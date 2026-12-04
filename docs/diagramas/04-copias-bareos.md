# Copias de seguridad con Bareos (regla 3-2-1)

**Versión:** 1.1 · 04/12/2026 (un solo trabajo de copia a BKP02) · v1.0 · 03/12/2026

```mermaid
flowchart TB
    subgraph ORIGEN["Origen (1.ª copia: el dato)"]
        L1["LNX01 / LNX02<br/>agente · bareos-sql-backup.sh<br/>(.bak COPY_ONLY)"]
        F1["FS01<br/>agente con svc_backup<br/>D:/datos con VSS"]
        D1["DC01<br/>wbadmin → D:<br/>agente con LocalSystem"]
        K1["BKP01<br/>/etc/bareos"]
    end

    subgraph BKP01["BKP01 .30 (2.ª copia)"]
        DIR["Director<br/>+ catálogo PostgreSQL 16"]
        SD1["Almacenamiento File<br/>/srv/bareos (200 GB)"]
    end

    subgraph BKP02["BKP02 .31 (3.ª copia, simula otra sede)"]
        SD2["Almacenamiento FileBKP02<br/>pool Copia-BKP02"]
        STBY["Director en espera<br/>(parado)<br/>/srv/bareos/standby"]
    end

    DIR -- "9102/tcp" --> L1
    DIR -- "9102/tcp" --> F1
    DIR -- "9102/tcp · solo a mano" --> D1
    L1 -- "datos 9103/tcp" --> SD1
    F1 -- "datos 9103/tcp" --> SD1
    D1 -- "datos 9103/tcp" --> SD1
    K1 --> SD1
    SD1 -- "copia-a-bkp02<br/>(Full martes y jueves,<br/>Incremental jueves)" --> SD2
    DIR -- "bareos-standby-sync<br/>cada 30 min (rsync)" --> STBY
```

| Cuándo | Qué |
|---|---|
| Martes 16:45 | Completa de LNX01, LNX02, BKP01 y FS01 (prioridad 10) → catálogo (11) → copia a BKP02 (15) |
| Jueves 18:30 | Incremental de los mismos → catálogo → copia a BKP02 de las completas e incrementales pendientes |
| Antes de una intervención o del pentest | Estado del sistema de DC01 (`wbadmin`) + `backup-dc01` + copia a BKP02 |
| Cada 30 min (con BKP01 encendida) | Configuración y catálogo del Director a BKP02 |

Las «2 tecnologías» de la regla 3-2-1 se simulan con dos servidores y dos discos distintos; BKP02 está en el mismo host físico (limitación del laboratorio).
