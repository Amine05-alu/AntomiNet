FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive


RUN apt-get update && apt-get install -y --no-install-recommends \
    samba \
    samba-common-bin \
    smbclient \
    ldap-utils \
    smbldap-tools \
    && rm -rf /var/lib/apt/lists/*

#RUN apt-get update \
# && apt-get install -y --no-install-recommends \
#    samba samba-common-bin smbclient ldap-utils smbldap-tools \
# && rm -rf /var/lib/apt/lists/*

#RUN apt-get update && apt-get install -y iputils-ping netcat-traditional procps

# Copiamos configuración y entrypoint
COPY smb.conf /etc/samba/smb.conf
COPY entrypoint.sh /entrypoint.sh
COPY smbldap.conf /etc/smbldap-tools/smbldap.conf
COPY smbldap_bind.conf /etc/smbldap-tools/smbldap_bind.conf
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
