# Generacion del certificado digital autofirmado

Esta guia documenta la generacion y configuracion del certificado autofirmado para el entorno local de `Proyecto SSL Web`.

> El certificado es adecuado para desarrollo local. No debe utilizarse como certificado de produccion ni como sustituto de un certificado emitido por una autoridad certificadora confiable.

## 1. Requisitos

- Windows PowerShell.
- .NET SDK instalado.
- OpenSSL instalado.
- El proyecto ubicado en:

```powershell
C:\Users\lab1especializado\Downloads\proyecto SSL\Proyecto SSL Web
```

### Comprobar .NET

```powershell
dotnet --version
```

### Comprobar OpenSSL

Si OpenSSL esta incluido en el `PATH`:

```powershell
openssl version
```

En este equipo OpenSSL se encontro en:

```text
C:\Program Files\OpenSSL-Win64\bin\openssl.exe
```

Para utilizarlo en la terminal actual cuando no esta incluido en el `PATH`:

```powershell
$env:Path = "C:\Program Files\OpenSSL-Win64\bin;$env:Path"
openssl version
```

## 2. Archivos de configuracion

El archivo [scripts/localhost.cnf](scripts/localhost.cnf) define los datos del certificado y los nombres con los que sera valido:

- `CN=localhost`
- `DNS:localhost`
- `IP:127.0.0.1`
- Uso extendido: autenticacion de servidor (`serverAuth`)
- Algoritmo RSA de 2048 bits

El certificado se genera para un ano.

## 3. Generar el certificado

Situarse en la carpeta del proyecto:

```powershell
cd "C:\Users\lab1especializado\Downloads\proyecto SSL\Proyecto SSL Web"
```

Ejecutar el script incluido:

```powershell
.\scripts\generate-dev-certificate.ps1
```

El script realiza estos pasos:

1. Comprueba que OpenSSL este disponible.
2. Crea la carpeta `certs` si no existe.
3. Genera una clave privada RSA y un certificado X.509 autofirmado.
4. Incluye `localhost` y `127.0.0.1` en Subject Alternative Name.
5. Convierte el certificado y la clave al formato PKCS#12 (`.pfx`).
6. Elimina la clave privada temporal `.key` despues de crear el `.pfx`.

El comando OpenSSL equivalente utilizado por el script para crear el certificado es:

```powershell
openssl req -x509 -newkey rsa:2048 -sha256 -days 365 -nodes `
    -keyout .\certs\localhost.key `
    -out .\certs\localhost.crt `
    -config .\scripts\localhost.cnf
```

El comando para convertirlo a `.pfx` es:

```powershell
openssl pkcs12 -export `
    -out .\certs\localhost.pfx `
    -inkey .\certs\localhost.key `
    -in .\certs\localhost.crt `
    -passout "pass:ssl-local-dev" `
    -name "localhost development certificate"
```

La contrasena configurada para el certificado de desarrollo es:

```text
ssl-local-dev
```

## 4. Configuracion de ASP.NET Core

El perfil `https` de [Properties/launchSettings.json](Properties/launchSettings.json) utiliza estos valores:

```json
"applicationUrl": "https://localhost:7189;http://localhost:5251",
"environmentVariables": {
  "ASPNETCORE_ENVIRONMENT": "Development",
  "Kestrel__Certificates__Default__Path": "certs/localhost.pfx",
  "Kestrel__Certificates__Default__Password": "ssl-local-dev"
}
```

La ruta del certificado y su contrasena solo se aplican al perfil HTTPS. Por eso el perfil HTTP no depende de que exista el archivo `.pfx`.

## 5. Compilar el proyecto

```powershell
dotnet build
```

El resultado esperado es una compilacion correcta del proyecto `Proyecto SSL Web`.

## 6. Integrar el certificado con el servidor local

La integracion se realiza mediante el perfil `https` de `Properties/launchSettings.json`. Este perfil indica a Kestrel:

1. Que debe escuchar en `https://localhost:7189`.
2. Que tambien puede mantener disponible `http://localhost:5251`.
3. Que debe cargar `certs/localhost.pfx` como certificado predeterminado.
4. Que debe utilizar `ssl-local-dev` para abrir el contenedor PKCS#12.

El comando para iniciar el servidor con el certificado integrado es:

```powershell
dotnet run --launch-profile https
```

Cuando la integracion es correcta, Kestrel muestra:

```text
Now listening on: https://localhost:7189
Now listening on: http://localhost:5251
Application started.
```

La aplicacion se prueba en:

```text
https://localhost:7189
```

## 7. Ejecutar con HTTPS

```powershell
dotnet run --launch-profile https
```

La aplicacion debe mostrar:

```text
Now listening on: https://localhost:7189
Now listening on: http://localhost:5251
```

Abrir en el navegador:

```text
https://localhost:7189
```

Como el certificado es autofirmado, el navegador mostrara una advertencia. Esto es normal en desarrollo local.

## 8. Validar la respuesta HTTPS

Para comprobar la respuesta sin validar la confianza del certificado autofirmado:

```powershell
curl.exe -k -I https://localhost:7189
```

El resultado esperado incluye:

```text
HTTP/1.1 200 OK
Server: Kestrel
```

La opcion `-k` desactiva unicamente la validacion de confianza del certificado para esta prueba local.

## 9. Inspeccionar el certificado

```powershell
$env:Path = "C:\Program Files\OpenSSL-Win64\bin;$env:Path"
openssl x509 -in ".\certs\localhost.crt" -noout `
    -subject -issuer -dates -ext subjectAltName
```

La salida debe confirmar:

```text
subject=... CN=localhost
issuer=... CN=localhost
X509v3 Subject Alternative Name:
    DNS:localhost, IP Address:127.0.0.1
```

El `subject` y el `issuer` son iguales porque el certificado es autofirmado.

## 10. Archivos generados

- `certs/localhost.crt`: certificado X.509 en formato PEM.
- `certs/localhost.pfx`: certificado y clave privada en formato PKCS#12, utilizado por Kestrel.
- `certs/localhost.key`: clave privada temporal; el script la elimina despues de crear el `.pfx`.

Los archivos privados y generados estan excluidos en [.gitignore](.gitignore):

```gitignore
certs/*.crt
certs/*.key
certs/*.pfx
```

No se deben subir claves privadas ni certificados de desarrollo a un repositorio publico.

## 11. Regenerar el certificado

Para crear un certificado nuevo:

```powershell
cd "C:\Users\lab1especializado\Downloads\proyecto SSL\Proyecto SSL Web"
$env:Path = "C:\Program Files\OpenSSL-Win64\bin;$env:Path"
.\scripts\generate-dev-certificate.ps1
```

El script elimina los archivos anteriores y genera un certificado nuevo con una vigencia de 365 dias.

## 12. Detener la aplicacion

Si la aplicacion se esta ejecutando en la terminal actual, pulsar:

```text
Ctrl+C
```

Si el puerto `5251` queda ocupado por una instancia anterior, identificar el proceso con:

```powershell
Get-NetTCPConnection -LocalPort 5251 -State Listen
```

Y detenerlo solo si corresponde a este proyecto:

```powershell
Get-Process -Id <PID>
Stop-Process -Id <PID> -Force
```

## 13. Pruebas y validacion

### Verificacion del funcionamiento bajo HTTPS

Iniciar la aplicacion con el perfil que integra el certificado:

```powershell
dotnet run --launch-profile https
```

Abrir la siguiente direccion en el navegador:

```text
https://localhost:7189
```

Resultado validado:

- La pagina de inicio de sesion se carga correctamente.
- La direccion utiliza el esquema `https`.
- Kestrel responde en el puerto `7189`.
- El certificado contiene `localhost` y `127.0.0.1`.
- El certificado autofirmado fue instalado en `CurrentUser\Root` para que el navegador local pueda confiar en el entorno de desarrollo.

Para instalarlo manualmente en el almacen de confianza del usuario actual:

```powershell
certutil.exe -user -addstore -f Root ".\certs\localhost.crt"
```

La instalacion debe realizarse solo para este certificado de desarrollo. No se recomienda instalar certificados desconocidos en el almacen de confianza.

### Validacion con curl en modo verbose

Ejecutar:

```powershell
curl.exe -k -v --max-time 15 https://localhost:7189/ -o "$env:TEMP\proyecto-ssl-https.html" 2>&1
```

La opcion `-v` muestra la resolucion del host, la conexion al puerto, la negociacion HTTPS y las cabeceras HTTP. La opcion `-k` permite la prueba aunque el certificado sea autofirmado y no proceda de una autoridad publica.

Resultado validado:

```text
Connected to localhost (::1) port 7189
using HTTP/1.x
> GET / HTTP/1.1
< HTTP/1.1 200 OK
< Server: Kestrel
```

### Validacion del certificado presentado

```powershell
$env:Path = "C:\Program Files\OpenSSL-Win64\bin;$env:Path"
openssl x509 -in ".\certs\localhost.crt" -noout `
    -subject -issuer -dates -ext subjectAltName
```

Resultado validado:

```text
subject=... CN=localhost
issuer=... CN=localhost
notAfter=Jul 21 23:45:07 2027 GMT
X509v3 Subject Alternative Name:
    DNS:localhost, IP Address:127.0.0.1
```

El `subject` y el `issuer` coinciden porque se trata de un certificado autofirmado.

### Captura de pantalla

Con el servidor ejecutandose, abrir `https://localhost:7189` en el navegador. La captura debe mostrar:

1. La direccion HTTPS y el indicador de seguridad o candado del navegador.
2. La pantalla `Iniciar sesión`.
3. Los campos `Usuario` y `Contraseña`.
4. El boton `Ingresar`.

Si el navegador muestra inicialmente una advertencia, instalar `certs/localhost.crt` en `CurrentUser\Root` con `certutil` y volver a cargar la pagina. La captura realizada durante esta validacion muestra la pagina de inicio de sesion servida por HTTPS.
