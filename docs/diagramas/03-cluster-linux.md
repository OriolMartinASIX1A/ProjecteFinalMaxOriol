# Clúster Linux `cibernova-g3` (Pacemaker + Corosync)

**Versión:** 1.0 · 03/12/2026

Tres nodos con un voto cada uno (quórum = 2), sin *qdevice*: BKP01 es nodo del clúster porque aloja la réplica de solo configuración del AG.

```mermaid
flowchart TB
    subgraph CLUSTER["Clúster cibernova-g3 · Corosync knet unicast cifrado · 3 votos, quórum 2"]
        subgraph N1["lnx01 (VMID 128)"]
            AG1["ag_cluster<br/>réplica SQL<br/>Enterprise Developer"]
        end
        subgraph N2["lnx02 (VMID 129)"]
            AG2["ag_cluster<br/>réplica SQL<br/>Enterprise Developer"]
        end
        subgraph N3["bkp01 (VMID 130)"]
            AG3["ag_cluster<br/>solo configuración<br/>Express"]
        end
        PROM{{"Réplica Promoted<br/>(principal)"}}
        VIP["virtualip<br/>IPaddr2 192.168.202.27/22"]
        APA["apache<br/>ocf:heartbeat:apache"]
    end

    STONITH["fence-proxmox<br/>fence_pve → API de PROC<br/>usuario fence@pve<br/>solo VMs 128-130"]

    AG1 -. "puede ser" .-> PROM
    AG2 -. "puede ser" .-> PROM
    PROM -- "colocación INFINITY<br/>orden promote → start" --> VIP
    VIP -- "colocación INFINITY<br/>orden virtualip → apache" --> APA
    APA -. "avoids bkp01" .-x N3
    CLUSTER -- "si un nodo deja de responder" --> STONITH
    STONITH -- "reinicia la VM" --> N1
```

## Secuencia de una caída real (PR-04, 30/11)

```mermaid
sequenceDiagram
    participant C as Cliente (curl a la VIP)
    participant L1 as LNX01 (principal)
    participant B as BKP01
    participant P as Proxmox (fence_pve)
    participant L2 as LNX02 (secundaria)
    Note over L1: qm stop 128 (corte de corriente)
    C->>L1: Sin respuesta
    B->>B: LNX01 sin latido: quórum con BKP01 + LNX02
    B->>P: fence_pve reboot VM 128
    P-->>B: reboot successful
    B->>L2: promote ag_cluster
    L2->>L2: Comprueba que tiene todas las transacciones (RPO 0)
    L2->>L2: start virtualip y apache
    C->>L2: 200 OK (≈ 43 s después)
    P->>L1: LNX01 arranca de nuevo
    L1->>L2: Vuelve como secundaria y se resincroniza
```

| Puerto | Uso | Solo desde |
|---|---|---|
| 5405/udp | Corosync | .28, .29, .30 |
| 2224/tcp | `pcsd` | .28, .29, .30 |
| 5022/tcp | *Endpoint* del AG (certificado, AES) | .28, .29, .30 |
| 1433/tcp | SQL Server | .28, .29, .30 |
