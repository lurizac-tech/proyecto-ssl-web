# Generacion del Certificado Digital

## 1. Objetivo

Generar un certificado digital autofirmado para el entorno local de la aplicacion web **CipherGate** y configurarlo en el servidor Kestrel de ASP.NET Core.

> Este procedimiento es para desarrollo local. Un certificado autofirmado no debe utilizarse en produccion.

## 2. Requisitos

- Windows PowerShell.
- .NET SDK.
- OpenSSL instalado.
- Proyecto ASP.NET Core disponible en la carpeta del proyecto.

Rutas utilizadas en este proyecto:

```text
Proyecto SSL Web/
├── certs/
├── scripts/
│   ├── generate-dev-certificate.ps1
│   └── localhost.cnf
└── Properties/
    └── launchSettings.json
```

## 3. Comprobar las herramientas

Comprobar la version de .NET:

```powershell
dotnet --version
```

Comprobar OpenSSL si esta incluido en el `PATH`:

```powershell
openssl version
```

En este equipo OpenSSL esta instalado en:

```text
C:\Program Files\OpenSSL-Win64\bin\openssl.exe
```

Si no se reconoce el comando, agregar la ruta solo para la terminal actual:

```powershell
$env:Path = "C:\Program Files\OpenSSL-Win64\bin;$env:Path"
openssl version
```

Resultado utilizado:

```text
OpenSSL 4.0.1 9 Jun 2026
```

## 4. Preparar la carpeta del proyecto

Abrir PowerShell y situarse en la raiz de la aplicacion:

```powershell
cd "C:\Users\lab1especializado\Downloads\proyecto SSL\Proyecto SSL Web"
```

Crear la carpeta donde se guardaran los certificados:

```powershell
New-Item -ItemType Directory -Path .\certs -Force
```

## 5. Configurar los nombres del certificado

El archivo `scripts/localhost.cnf` contiene la configuracion de OpenSSL. Define:

- Nombre comun: `localhost`.
- Nombre DNS: `localhost`.
- Direccion IP: `127.0.0.1`.
- Algoritmo RSA de 2048 bits.
- Uso extendido de autenticacion de servidor.
- Vigencia de 365 dias.

La inclusion de `subjectAltName` es necesaria para que el certificado sea valido para el nombre y la direccion usados por la aplicacion.

## 6. Generar el certificado con el script

Ejecutar desde la raiz del proyecto:

```powershell
.\scripts\generate-dev-certificate.ps1
```

El script realiza las siguientes acciones:

1. Detiene el proceso si ocurre un error.
2. Comprueba que `openssl` este disponible.
3. Crea la carpeta `certs`.
4. Elimina certificados anteriores de desarrollo.
5. Genera una clave privada RSA temporal.
6. Genera un certificado X.509 autofirmado.
7. Incluye `localhost` y `127.0.0.1` como nombres validos.
8. Convierte el certificado y la clave al formato PKCS#12.
9. Guarda el resultado como `certs/localhost.pfx`.
10. Elimina la clave temporal `localhost.key`.

El resultado esperado es similar a:

```text
Certificado creado en ...\certs\localhost.pfx
Contraseña del certificado: ssl-local-dev
```

## 7. Comandos OpenSSL equivalentes

Si se necesita ejecutar el proceso manualmente, primero crear el certificado PEM y la clave privada:

```powershell
openssl req -x509 -newkey rsa:2048 -sha256 -days 365 -nodes `
  -keyout .\certs\localhost.key `
  -out .\certs\localhost.crt `
  -config .\scripts\localhost.cnf
```

Convertir ambos archivos a un contenedor `.pfx` para Kestrel:

```powershell
openssl pkcs12 -export `
  -out .\certs\localhost.pfx `
  -inkey .\certs\localhost.key `
  -in .\certs\localhost.crt `
  -passout "pass:ssl-local-dev" `
  -name "localhost development certificate"
```

Eliminar la clave temporal despues de crear el PFX:

```powershell
Remove-Item .\certs\localhost.key -Force
```

Archivos resultantes:

- `localhost.crt`: certificado publico en formato PEM.
- `localhost.pfx`: certificado y clave privada en formato PKCS#12.
- `localhost.key`: clave privada temporal, que debe eliminarse o protegerse.

## 8. Configurar Kestrel

En el perfil `https` de `Properties/launchSettings.json` se configura:

```json
"applicationUrl": "https://localhost:7189;http://localhost:5251",
"environmentVariables": {
  "ASPNETCORE_ENVIRONMENT": "Development",
  "Kestrel__Certificates__Default__Path": "certs/localhost.pfx",
  "Kestrel__Certificates__Default__Password": "ssl-local-dev"
}
```

Esto indica a Kestrel que:

1. Escuche mediante HTTPS en el puerto `7189`.
2. Cargue `certs/localhost.pfx`.
3. Use la contraseña del contenedor PKCS#12.
4. Mantenga disponible el puerto HTTP `5251` durante el desarrollo.

## 9. Compilar la aplicacion

```powershell
dotnet build
```

Resultado esperado:

```text
Proyecto SSL Web net10.0 realizado correctamente
Compilacion realizado correctamente
```

## 10. Instalar la confianza local

Para que el navegador confie en el certificado autofirmado, instalar el certificado publico en el almacen de raices del usuario actual:

```powershell
certutil.exe -user -addstore -f Root ".\certs\localhost.crt"
```

El resultado esperado es:

```text
El certificado "localhost" se ha agregado al almacen.
CertUtil: -addstore comando completado correctamente.
```

Esta operacion solo debe hacerse con certificados propios y conocidos del entorno local.

## 11. Ejecutar el servidor HTTPS

```powershell
dotnet run --launch-profile https
```

Kestrel debe mostrar:

```text
Now listening on: https://localhost:7189
Now listening on: http://localhost:5251
Application started.
```

Abrir la aplicacion en:

```text
https://localhost:7189
```

## 12. Validar el certificado

Consultar los datos del certificado PEM:

```powershell
$env:Path = "C:\Program Files\OpenSSL-Win64\bin;$env:Path"
openssl x509 -in ".\certs\localhost.crt" -noout `
  -subject -issuer -dates -ext subjectAltName
```

La salida debe contener:

```text
subject=... CN=localhost
issuer=... CN=localhost
X509v3 Subject Alternative Name:
    DNS:localhost, IP Address:127.0.0.1
```

El emisor y el sujeto son iguales porque el certificado es autofirmado.

## 13. Validar HTTPS con curl

Prueba detallada de la conexion TLS y de la respuesta HTTP:

```powershell
curl.exe -k -v --max-time 15 https://localhost:7189/ -o "$env:TEMP\ciphergate-https.html" 2>&1
```

La opcion `-k` permite probar un certificado autofirmado sin validacion contra una autoridad certificadora publica.

Resultado esperado:

```text
Connected to localhost (::1) port 7189
> GET / HTTP/1.1
< HTTP/1.1 200 OK
< Server: Kestrel
```

Despues de instalar el certificado en el almacen de confianza, tambien se puede probar sin `-k`:

```powershell
curl.exe -I --max-time 15 https://localhost:7189/
```

## 14. Comprobar que el certificado y la clave coinciden

Si existe una copia PEM de la clave privada, comparar la clave publica de ambos archivos:

```powershell
openssl x509 -in .\cert.pem -pubkey -noout |
  openssl pkey -pubin -outform DER |
  openssl dgst -sha256

openssl pkey -in .\key.pem -pubout -outform DER |
  openssl dgst -sha256
```

Los dos hashes deben ser iguales.

## 15. Detener o regenerar

Detener el servidor desde la terminal donde se esta ejecutando:

```text
Ctrl+C
```

Regenerar el certificado cuando sea necesario:

```powershell
cd "C:\Users\lab1especializado\Downloads\proyecto SSL\Proyecto SSL Web"
$env:Path = "C:\Program Files\OpenSSL-Win64\bin;$env:Path"
.\scripts\generate-dev-certificate.ps1
```

Si un puerto queda ocupado, comprobar primero el proceso:

```powershell
Get-NetTCPConnection -LocalPort 7189 -State Listen
Get-NetTCPConnection -LocalPort 5251 -State Listen
Get-Process -Id <PID>
```

## 16. Seguridad y limpieza

- No publicar `localhost.key`, `key.pem` ni `localhost.pfx`.
- No reutilizar la contraseña `ssl-local-dev` en produccion.
- No utilizar este certificado como certificado publico.
- Mantener los archivos privados fuera del control de versiones.
- Eliminar las claves privadas de la carpeta documental antes de compartirla.
- En produccion utilizar un certificado emitido por una autoridad certificadora confiable.
