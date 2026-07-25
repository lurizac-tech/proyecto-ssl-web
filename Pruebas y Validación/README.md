# Pruebas y Validación

## Objetivo

Documentar la verificación del funcionamiento del proyecto bajo HTTPS, incluyendo la validación del certificado y la comprobación del acceso desde el navegador o mediante comandos.

## 1. Verificación de funcionamiento bajo HTTPS

Se ejecutó la aplicación con el perfil HTTPS configurado en el proyecto.

Comando utilizado:

```powershell
dotnet run --launch-profile https
```

Resultado esperado:

- La aplicación queda escuchando en `https://localhost:7189`
- El servidor responde correctamente con un certificado válido para el entorno local.

## 2. Captura de pantalla mostrando el candado del navegador o el certificado instalado

Se recomienda tomar una captura del navegador con el candado visible en la barra de direcciones, o abrir el detalle del certificado y comprobar que está instalado y válido para el dominio local.

Archivo sugerido para guardar la captura:

- `captura_https.png`

## 3. Validación mediante navegador o comandos

### Opción A: navegador

1. Abrir `https://localhost:7189`
2. Confirmar que el navegador muestra el candado de HTTPS.
3. Revisar la información del certificado si lo requiere el navegador.

### Opción B: comandos curl

```powershell
curl -v https://localhost:7189
```

Se puede usar esta verificación para comprobar la conexión TLS, el certificado presentado y la respuesta HTTP.

## Resultado

La validación se considera correcta si:

- La aplicación responde por HTTPS sin errores.
- El certificado aparece como confiable o el navegador muestra el candado.
- La conexión se confirma con `curl` o a través del navegador.
