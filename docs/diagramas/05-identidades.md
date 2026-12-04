# Identidades: unidades organizativas, grupos y GPO

**Versión:** 1.0 · 03/12/2026

## Estructura de OU

```mermaid
flowchart TB
    DOM["cibernova.local"]
    DOM --> DCS["Domain Controllers<br/>DC01 · DC02"]
    DOM --> CN["CiberNova"]
    CN --> USU["Usuarios"]
    USU --> U1["Direccion<br/>(perfil móvil)"]
    USU --> U2["Comercial<br/>(perfil móvil)"]
    USU --> U3["Administracion · RRHH · Marketing<br/>Consultoria · Desarrollo · Sistemas<br/>Soporte · Legal<br/>(perfil local + redirección)"]
    CN --> GRP["Grupos<br/>G_* globales · DL_* dominio local"]
    CN --> CE["Cuentas especiales"]
    CE --> CEA["Administracion<br/>adm.*"]
    CE --> CES["Servicios<br/>svc_*"]
    CN --> EQ["Equipos"]
    EQ --> EQB["Barcelona<br/>CLI01"]
    EQ --> EQM["Madrid"]
    EQ --> EQV["Valencia"]
    EQ --> EQR["Recepcion<br/>BCN-RECEPCION"]
    CN --> SRV["Servidores<br/>FS01 · FS02 · LNX01 · LNX02 · BKP01 · BKP02"]
    CN --> BAJ["Bajas"]
```

## Modelo AGDLP (ejemplo: `RRHH\Nominas`)

```mermaid
flowchart LR
    A1["Cuentas de RRHH<br/>con acceso a nóminas"] --> G1["G_RRHH_Nominas<br/>(global)"]
    A2["rosa.martinez"] --> G2["G_RRHH_Nominas_Consulta<br/>(global)"]
    G1 --> DL1["DL_RRHH_Nominas_M<br/>(dominio local)"]
    G2 --> DL2["DL_RRHH_Nominas_C<br/>(dominio local)"]
    DL1 -- "Modificar" --> P["ACL NTFS de<br/>D:\datos\Departamentos\RRHH\Nominas<br/>+ auditoría"]
    DL2 -- "Consulta (lectura)" --> P
```

Los permisos se dan siempre a grupos `DL_` (63 en total), nunca a usuarios. Matriz completa: [`08-matriz-permisos.md`](../fase1/08-matriz-permisos.md).

## GPO principales

```mermaid
flowchart LR
    subgraph DOMINIO["Vinculadas al dominio"]
        G1["Default Domain Policy<br/>contraseñas"]
        G2["GPO_Dominio_Firewall"]
        G3["GPO_Dominio_CuentasServicio<br/>svc_* sin inicio de sesión interactivo"]
    end
    subgraph OUCN["Vinculadas a la OU CiberNova (filtradas por grupo)"]
        G4["GPO_Usuarios_Unidades<br/>G: · P: · S:"]
        G5["GPO_Usuarios_Redireccion<br/>Documentos y Escritorio<br/>(denegada a Dirección y Comercial)"]
    end
    subgraph OUSRV["Servidores"]
        G6["GPO_Servidores_Auditoria"]
    end
    subgraph OUEQ["Equipos"]
        G7["GPO_Equipos_SinCuentasAdm"]
    end
```

| Perfil | Quién | Cómo |
|---|---|---|
| Móvil | Dirección y Comercial (16) | `ProfilePath` en `\\cibernova.local\empresa\Perfiles` |
| Local con redirección | Resto de empleados | `GPO_Usuarios_Redireccion` |
| Obligatorio | `recepcion.bcn` (solo en BCN-RECEPCION) | `NTUSER.MAN`, solo lectura |
