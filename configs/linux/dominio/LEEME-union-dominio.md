# Unión de los Linux al dominio `cibernova.local` (DOM-02)

**Versión:** 1.0 · 30/11/2026 · Max

Requisitos: DNS del dominio (`configs/linux/resolved/cibernova.conf`), hora sincronizada (Kerberos admite como máximo 5 minutos de diferencia) y nombre de equipo definitivo.

```bash
sudo DEBIAN_FRONTEND=noninteractive apt install -y realmd sssd sssd-tools libnss-sss libpam-sss adcli samba-common-bin oddjob oddjob-mkhomedir
realm discover cibernova.local
sudo realm join -v -U Administrador --computer-ou="OU=Servidores,OU=CiberNova,DC=cibernova,DC=local" cibernova.local   # comprobar que habla con .23 o .24
sudo realm deny --all && sudo realm permit -g g_admin_sistemas@cibernova.local
sudo realm permit -g g_sftp@cibernova.local          # solo en LNX01 y LNX02
sudo cp g_admin_sistemas /etc/sudoers.d/ && sudo chmod 440 /etc/sudoers.d/g_admin_sistemas && sudo visudo -c
sudo pam-auth-update --enable mkhomedir
realm list && id administrador@cibernova.local
```

- La cuenta local `admincibernova` sigue entrando siempre (acceso de emergencia si caen los DC).
- Los nombres de usuario y grupo del dominio van en minúsculas y con `@cibernova.local`.
- Para ver un grupo recién creado en AD: `sudo sss_cache -E` (o `sudo systemctl restart sssd`).
- Otros grupos del aula usan también `cibernova.local`: la salida de `realm join -v` tiene que mostrar 192.168.202.23 o .24.
