	## Red Docker del proyecto AntomiNet

## 1. Introducción

La infraestructura del proyecto AntomiNet requiere que todos los contenedores se comuniquen entre sí dentro de una red interna dedicada.
Para ello se diseña y crea una red Docker personalizada que ofrece:

	Comunicación interna estable y segura

	Rango de IP amplio para todos los servicios

	Aislamiento respecto a la red física del host

	Control manual sobre las IPs internas de cada contenedor

	Mayor organización y facilidad de administración

## 2. Objetivo de la red interna

El objetivo principal de esta red Docker es proporcionar:

	Un entorno de red controlado donde cada servicio tenga una IP fija.

	Evitar conflictos con redes existentes en el equipo.

	Facilitar configuraciones de servicios que dependen de IP estática
	(como LDAP, Samba, DNS, Mail, CUPS, Prometheus y Grafana).

	Mejorar la seguridad al mantener los servicios dentro de una red privada.

## 3. Parámetros técnicos de la red
Parámetro	Valor		Explicación
Nombre		antominet_net	Nombre de la red interna del proyecto
Driver		bridge		Tipo de red recomendado para infraestructura interna
Subnet		172.20.0.0/16	Espacio de direcciones IP privadas suficientemente amplio
Gateway		172.20.0.1	Puerta de enlace interna para los contenedores

Esta configuración permite asignar más de 65.000 IP internas, más que suficiente para todos los servicios y posibles ampliaciones futuras.

## 4. Asignación de IPs internas por servicio

A cada contenedor se le asignará una IP interna fija dentro de la red:

## Servicio	IP interna	Función principal
LDAP		172.20.0.2	Directorio de usuarios y grupos
Samba		172.20.0.3	Servidor de archivos con autenticación LDAP
DNS		172.20.0.4	Resolución interna de nombres (Bind9 / Dnsmasq)
Mail		172.20.0.5	Servidor de correo (Postfix + Dovecot)
CUPS		172.20.0.6	Servidor de impresión en red
Prometheus	172.20.0.10	Monitorización y scraping de métricas
Grafana		172.20.0.11	Paneles gráficos y visualización

💡 Ventaja de usar IPs fijas:
Facilita configuraciones dependientes de red y permite definir reglas estables entre servicios.

## 5. Comando para crear la red Docker

La siguiente instrucción crea la red interna que utilizarán todos los servicios del proyecto:

	docker network create \
	  --driver=bridge \
	  --subnet=172.20.0.0/16 \
	  --gateway=172.20.0.1 \
	  antominet_net


Este comando solamente debe ejecutarse una vez en el host.

## 6. Comprobación de la red creada

📌 Listar todas las redes Docker:

	docker network ls


📌 Inspeccionar los detalles de la red antominet_net:

	docker network inspect antominet_net


Esto permite verificar que:

	La red existe

	Tiene el rango de IP correcto

	No hay conflictos con otras redes

	El gateway está bien asignado

## 7. Integración de la red en docker-compose

Para que Docker Compose utilice esta red, se debe definir en la parte inferior del archivo docker-compose.yml:

	networks:
	  antominet_net:
	    driver: bridge
	    ipam:
	      config:
	        - subnet: 172.20.0.0/16
	          gateway: 172.20.0.1


Luego, cada servicio deberá incluir su IP fija, por ejemplo:

	services:
	  ldap:
	    networks:
	      antominet_net:
	        ipv4_address: 172.20.0.2


Esto garantiza que todos los contenedores funcionen siempre con la misma IP, incluso después de reiniciar el servidor.

## 8. Conclusión

La configuración de la red Docker antominet_net establece la base de toda la infraestructura del proyecto AntomiNet.
Permite una administración clara, conexiones predecibles entre servicios, mayor seguridad y facilidad para la documentación técnica de la memoria FCT.
