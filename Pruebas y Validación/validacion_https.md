# Validación HTTPS

## Resumen

Este documento resume la verificación del proyecto bajo HTTPS.

## Comando de ejecución

```powershell
dotnet run --launch-profile https
```

## Salida esperada

```text
Now listening on: https://localhost:7189
Application started. Press Ctrl+C to shut down.
```

## Verificación del navegador

Abrir la URL:

```text
https://localhost:7189
```

Confirmar desde el navegador:

- Presencia del candado.
- Certificado válido en el sitio local.
- La página se carga sin errores de seguridad.

## Verificación con curl

```powershell
curl -v https://localhost:7189
```

Se debe observar la negociación TLS y la respuesta del servidor.

## Evidencia recomendada

- Captura de pantalla con el candado del navegador.
- Captura del detalle del certificado.
- Resultado del comando `curl -v`.
