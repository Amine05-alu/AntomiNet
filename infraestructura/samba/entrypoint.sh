#!/bin/sh
set -e

echo "==> Esperando a que LDAP esté disponible..."
until ldapsearch -x -H ldap://ldap \
  -D "cn=admin,dc=antominet,dc=lab" \
  -w "$LDAP_ADMIN_PASSWORD" \
  -b "dc=antominet,dc=lab" >/dev/null 2>&1
do
  echo "LDAP no disponible todavía, esperando 5s..."
  sleep 5
done

echo "==> Creando shares..."
mkdir -p /shares/public /shares/privado
chmod 0777 /shares/public || true
chmod 0770 /shares/privado || true

echo "==> Inicializando secrets.tdb..."
touch /var/lib/samba/private/secrets.tdb
chmod 0600 /var/lib/samba/private/secrets.tdb

echo "==> Registrando contraseña LDAP admin en Samba..."
if command -v smbpasswd >/dev/null 2>&1; then
  smbpasswd -w "$LDAP_ADMIN_PASSWORD"
fi

echo "==> Arrancando nmbd y smbd en foreground con debug..."
# nmbd en background
/usr/sbin/nmbd -F --no-process-group -d 3 &
# smbd en foreground
exec /usr/sbin/smbd -F --no-process-group -d 3
