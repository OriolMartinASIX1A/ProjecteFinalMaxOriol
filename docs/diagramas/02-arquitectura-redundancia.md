# Arquitectura de servicios y redundancia

**Versión:** 1.0 · 03/12/2026

Cada servicio va en una pareja de máquinas; ningún servicio depende de una sola VM.

```mermaid
flowchart LR
    U["Usuarios<br/>CLI01 · BCN-RECEPCION"]

    subgraph IDENT["Identidades y DNS"]
        DC01["DC01<br/>AD DS · DNS · FSMO"]
        DC02["DC02<br/>AD DS · DNS · GC"]
        DC01 <-- "replicación multimaestro" --> DC02
    end

    subgraph FICH["Ficheros"]
        NS["\\cibernova.local\empresa<br/>DFS-N de dominio"]
        FS01["FS01<br/>prioridad en las referencias"]
        FS02["FS02<br/>último de todos los destinos"]
        NS --> FS01
        NS -. "si cae FS01" .-> FS02
        FS01 <-- "DFS-R" --> FS02
    end

    subgraph LNXHA["Web, SFTP y base de datos · Pacemaker"]
        VIP(("VIP .27"))
        LNX01["LNX01<br/>Apache · SFTP · SQL AG"]
        LNX02["LNX02<br/>Apache · SFTP · SQL AG"]
        BKP01Q["BKP01<br/>réplica de solo configuración<br/>tercer voto"]
        VIP --> LNX01
        VIP -. "si cae el activo" .-> LNX02
        LNX01 <-- "AG síncrono · rsync cada minuto" --> LNX02
        BKP01Q -. "voto" .- LNX01
        BKP01Q -. "voto" .- LNX02
    end

    subgraph DHCP["DHCP en vmbr1"]
        K1["Kea LNX01<br/>primario"]
        K2["Kea LNX02<br/>en espera"]
        K1 <-- "HA hot-standby<br/>8000/tcp" --> K2
    end

    subgraph COPIAS["Copias 3-2-1"]
        B1["BKP01<br/>Director + almacenamiento"]
        B2["BKP02<br/>almacenamiento + Director en espera"]
        B1 -- "copy jobs · catálogo cada 30 min" --> B2
    end

    U -- "Kerberos · DNS" --> IDENT
    U -- "SMB" --> NS
    U -- "HTTP · SFTP" --> VIP
    U -- "DHCP" --> DHCP
    COPIAS -. "copia" .-> FS01
    COPIAS -. "copia" .-> LNX01
    COPIAS -. "copia" .-> LNX02
    COPIAS -. "copia manual" .-> DC01
```

| Servicio | Pareja | Mecanismo | Prueba de caída |
|---|---|---|---|
| AD / DNS | DC01 · DC02 | Replicación de AD, los clientes usan los dos DNS | PR-02 |
| Ficheros | FS01 · FS02 | DFS-N de dominio + DFS-R, FS01 con prioridad | PR-03 |
| Base de datos | LNX01 · LNX02 (+ BKP01) | AG síncrono gestionado por Pacemaker, RPO 0 | ✅ 26/11: ≈ 36 s |
| Web / SFTP | LNX01 · LNX02 | Apache y VIP en Pacemaker; contenido con `rsync` cada minuto | ✅ 30/11: ≈ 43 s |
| DHCP | LNX01 · LNX02 | Kea HA hot-standby | ✅ 30/11 |
| Copias | BKP01 · BKP02 | *Copy jobs* y Director en espera en frío | ✅ 27/11 y 30/11 |
