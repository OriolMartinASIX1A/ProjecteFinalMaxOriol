# Diagrama de red

**Versión:** 1.0 · 03/12/2026

Red plana en el rango del aula (sin VLAN en la Fase 1, decisión del 16/11) y una red aislada `vmbr1` solo para el DHCP (27/11).

```mermaid
flowchart TB
    INET(("Internet"))
    GW["Puerta de enlace del aula<br/>192.168.200.254<br/>(intercepta el DNS)"]
    DNSEXT["DNS públicos<br/>8.8.8.8 · 1.1.1.1"]
    OTROS["Equipos del centro<br/>y otros grupos<br/>192.168.200.0/22"]

    INET --- GW
    GW --- SW["Switch del aula"]
    OTROS --- SW

    subgraph PROC["Host Proxmox PROC · 192.168.202.3 · RAID 10"]
        NIC["nic0<br/>(única con cable)"]
        VMBR0["vmbr0<br/>192.168.200.0/22"]
        VMBR1["vmbr1<br/>10.10.10.0/24<br/>sin tarjeta física"]
        NIC --- VMBR0

        subgraph WIN["Windows Server 2025"]
            DC01["DC01 .23"]
            DC02["DC02 .24"]
            FS01["FS01 .25"]
            FS02["FS02 .26"]
        end

        subgraph LIN["Ubuntu 24.04"]
            VIP(("VIP .27"))
            LNX01["LNX01 .28<br/>ens19 10.10.10.28"]
            LNX02["LNX02 .29<br/>ens19 10.10.10.29"]
            BKP01["BKP01 .30"]
            BKP02["BKP02 .31"]
        end

        subgraph CLI["Windows 11"]
            CLI01["CLI01 .32<br/>net1 10.10.10.100"]
            REC["BCN-RECEPCION .33<br/>net1 10.10.10.101"]
        end

        CT199["CT 199 dhcp-prueba<br/>(solo vmbr1)"]

        VMBR0 --- WIN
        VMBR0 --- LIN
        VMBR0 --- CLI
        VMBR1 --- LNX01
        VMBR1 --- LNX02
        VMBR1 --- CLI01
        VMBR1 --- REC
        VMBR1 --- CT199
    end

    SW --- NIC
    DC01 -. "reenviadores" .-> DNSEXT
    DC02 -. "reenviadores" .-> DNSEXT
```

| Red | Rango | Puerta | DNS | Uso |
|---|---|---|---|---|
| Aula (`vmbr0`) | 192.168.200.0/22, VMs en .23–.33 | 192.168.200.254 | .23 y .24 (los DC reenvían a 8.8.8.8 y 1.1.1.1) | Todos los servicios |
| Aislada (`vmbr1`) | 10.10.10.0/24, *pool* .100–.200 | Ninguna | Ninguno | Solo el DHCP de Kea HA (no reparte IP a los equipos del centro) |

**Puntos únicos de fallo aceptados:** el host, su única tarjeta con cable y el switch y la puerta de enlace del aula (diseño, apartado 7).
