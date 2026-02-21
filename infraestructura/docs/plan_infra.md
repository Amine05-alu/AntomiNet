# Plan de Infraestructura del Proyecto AntomiNet

## 1. Introducción

Este documento describe la infraestructura completa del proyecto AntomiNet, incluyendo la red interna, servicios desplegados, configuración de contenedores y procedimientos de verificación. 
Está diseñado para ser utilizado como base de la memoria FCT, asegurando trazabilidad y claridad en la documentación.

> Nota: La red interna detallada se encuentra en `red_docker.md`. Se recomienda consultar dicho archivo para información completa sobre IPs, subred y gateway.

---

## 2. Objetivos de la infraestructura

- Crear un entorno interno seguro y aislado para todos los servicios del proyecto.  
- Facilitar la comunicación entre contenedores mediante IPs fijas.  
- Garantizar persistencia de datos a través de volúmenes Docker.  
- Proporcionar una base escalable para nuevos servicios y pruebas.  
- Documentar la configuración paso a paso para memoria FCT.

---

## 3. Red Docker interna

- **Nombre de la red:** antominet_net  
- **Driver:** bridge  
- **Subnet:** 172.20.0.0/16  
- **Gateway:** 172.20.0.1  

> Todos los contenedores se conectan a esta red con IP fija para mantener consistencia y facilitar la configuración de servicios dependientes de red.

---

## 4. Servicios desplegados

### 4.1 OpenLDAP
- **Imagen:** osixia/openldap:1.5.0  
- **Contenedor:** ldap  
- **IP:** 172.20.0.2  
- **Función:** Gestión de usuarios y grupos internos  
- **Volúmenes:** `/var/lib/ldap`, `/etc/ldap/slapd.d`  
- **Notas:** Configurar dominio `antominet.local` y contraseña de admin. Comprobar que el contenedor arranca correctamente y responde a consultas LDAP.

### 4.2 Samba
- **Imagen:** dperson/samba:latest  
- **Contenedor:** samba  
- **IP:** 172.20.0.3  
- **Función:** Compartición de archivos autenticada con LDAP  
- **Volúmenes:** `/mount` (para datos compartidos)  
- **Notas:** Configurar usuarios Samba que coincidan con LDAP. Permitir pruebas de acceso desde otros contenedores.

### 4.3 DNS interno (Bind9)
- **Imagen:** internetsystemsconsortium/bind9:9.18  
- **Contenedor:** dns  
- **IP:** 172.20.0.4  
- **Función:** Resolución de nombres interna para servicios del proyecto  
- **Volúmenes:** `/etc/bind` (para configuración y archivos de zona)  
- **Notas:** Inicialmente sin zonas configuradas. Posteriormente añadir zona `antominet.local` y registros A para servicios internos.

### 4.4 Servidor de correo
- **Imagen:** tvial/docker-mailserver:latest  
- **Contenedor:** mail  
- **IP:** 172.20.0.5  
- **Función:** Servidor de correo interno (Postfix + Dovecot)  
- **Volúmenes:** `/var/mail`, `/var/mail-state`, `/var/log/mail`  
- **Notas:** Configurar dominios y usuarios para pruebas internas. Integrar autenticación LDAP si se requiere.

### 4.5 Servidor de impresión (CUPS)
- **Imagen:** olbat/cupsd:latest  
- **Contenedor:** cups  
- **IP:** 172.20.0.6  
- **Función:** Gestión de impresoras de red  
- **Volúmenes:** `/etc/cups`, `/var/log/cups`  
- **Notas:** Permitir acceso desde contenedores internos para pruebas de impresión.

### 4.6 Monitorización y métricas
#### 4.6.1 Prometheus
- **Imagen:** prom/prometheus:latest  
- **Contenedor:** prometheus  
- **IP:** 172.20.0.10  
- **Función:** Recolección de métricas de contenedores  
- **Volúmenes:** `/prometheus`, `/etc/prometheus/prometheus.yml`  
- **Notas:** Configurar targets para todos los contenedores que requieran monitorización.

#### 4.6.2 Grafana
- **Imagen:** grafana/grafana:latest  
- **Contenedor:** grafana  
- **IP:** 172.20.0.11  
- **Función:** Visualización de métricas de Prometheus  
- **Volúmenes:** `/var/lib/grafana`  
- **Notas:** Dependiente de Prometheus. Configurar dashboards iniciales para visualización.

---

## 5. Comprobaciones y pruebas

1. Verificar que todos los contenedores arrancan sin errores:  
```bash
docker compose ps


Comprobar conectividad entre contenedores mediante ping:

docker exec -it ldap ping 172.20.0.3  # Comprobar Samba
docker exec -it ldap ping 172.20.0.4  # Comprobar DNS


Confirmar autenticación LDAP desde Samba y otros servicios.

Revisar logs de cada contenedor:

docker logs <nombre_contenedor>

6. Persistencia de datos

Cada servicio crítico tiene volúmenes Docker asignados para evitar pérdida de información en reinicios o actualizaciones.

Recomendación: mantener backup de volúmenes regularmente.
