# Guia reproducible de instalacion

## 1. Preparar el entorno

Requisitos:

- Windows PowerShell.
- .NET SDK.
- OpenSSL.
- Acceso a la carpeta del proyecto.

Comprobar las herramientas:

```powershell
dotnet --version
$env:Path = "C:\Program Files\OpenSSL-Win64\bin;$env:Path"
openssl version
```

## 2. Crear el certificado

Situarse en la raiz del proyecto:

```powershell
cd "C:\Users\lab1especializado\Downloads\proyecto SSL\Proyecto SSL Web"
```

Ejecutar el script reproducible:

```powershell
.\scripts\generate-dev-certificate.ps1
```

El script crea:

- `certs/localhost.crt`: certificado X.509 publico.
- `certs/localhost.pfx`: certificado y clave privada para Kestrel.

La clave `.key` solo se utiliza temporalmente y se elimina al finalizar. La contrasena de desarrollo configurada es `ssl-local-dev`.

## 3. Integrar el certificado con ASP.NET Core

El perfil `https` de `Properties/launchSettings.json` debe contener:

```json
"applicationUrl": "https://localhost:7189;http://localhost:5251",
"environmentVariables": {
  "ASPNETCORE_ENVIRONMENT": "Development",
  "Kestrel__Certificates__Default__Path": "certs/localhost.pfx",
  "Kestrel__Certificates__Default__Password": "ssl-local-dev"
}
```

Compilar:

```powershell
dotnet build
```

## 4. Confiar en el certificado local

Para evitar la advertencia del navegador, instalar solamente el certificado de esta practica en las raices confiables del usuario actual:

```powershell
certutil.exe -user -addstore -f Root ".\certs\localhost.crt"
```

No instalar certificados desconocidos en este almacen.

## 5. Ejecutar y probar

Iniciar el perfil HTTPS:

```powershell
dotnet run --launch-profile https
```

Abrir:

```text
https://localhost:7189
```

Validar con curl:

```powershell
curl.exe -k -v --max-time 15 https://localhost:7189/
curl.exe -I --max-time 15 https://localhost:7189/
```

La respuesta esperada es `HTTP/1.1 200 OK` y el servidor debe aparecer como `Kestrel`.

## 6. Regenerar los archivos PEM de documentacion

Los archivos PEM de esta carpeta se extraen del PFX para la practica. Para repetirlo:

```powershell
$documentation = ".\Documentacion_Generada"
Copy-Item ".\certs\localhost.crt" "$documentation\cert.pem" -Force
openssl pkcs12 -in ".\certs\localhost.pfx" -nocerts -nodes `
  -passin pass:ssl-local-dev -out "$documentation\key.pem"
Copy-Item ".\scripts\localhost.cnf" "$documentation\localhost.cnf" -Force
Copy-Item ".\certs\localhost.pfx" "$documentation\localhost.pfx" -Force
```

## 7. Detener el servidor

En la terminal donde se ejecuta la aplicacion, pulsar `Ctrl+C`.

Si el puerto esta ocupado, comprobar el proceso antes de detenerlo:

```powershell
Get-NetTCPConnection -LocalPort 7189 -State Listen
Get-NetTCPConnection -LocalPort 5251 -State Listen
```

## 8. Limpieza recomendada

Al finalizar la practica, elimina `Documentacion_Generada/key.pem` y `Documentacion_Generada/localhost.pfx` si la carpeta va a compartirse. Conserva unicamente la guia, las capturas y el certificado publico si es necesario.
