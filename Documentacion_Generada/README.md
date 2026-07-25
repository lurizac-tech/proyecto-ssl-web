# Documentacion generada

Esta carpeta contiene la evidencia y los archivos utilizados para integrar un certificado autofirmado OpenSSL con el servidor local ASP.NET Core.

## Contenido

- `GUIA_INSTALACION.md`: procedimiento reproducible para terceros.
- `capturas_consola/generacion_certificado.txt`: comandos y salida de la generacion.
- `capturas_consola/validacion_https.txt`: comandos y salida de las pruebas HTTPS.
- `cert.pem`: certificado publico en formato PEM.
- `key.pem`: clave privada en formato PEM, incluida solo para la practica local.
- `localhost.pfx`: contenedor PKCS#12 utilizado por Kestrel.
- `localhost.cnf`: configuracion de OpenSSL con SAN para `localhost` y `127.0.0.1`.

## Advertencia de seguridad

`key.pem` y `localhost.pfx` contienen material privado. Estos archivos se incluyen porque forman parte de la evidencia solicitada para esta practica, pero no deben publicarse, enviarse por correo ni reutilizarse en produccion. Para un repositorio compartido, elimina estos archivos o mantenlos fuera del control de versiones.

El certificado es autofirmado y solo es valido para desarrollo local.
