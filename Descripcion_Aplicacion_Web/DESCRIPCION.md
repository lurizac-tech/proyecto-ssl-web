# Descripcion de la aplicacion web

## 1. Nombre del sistema

**CipherGate**

CipherGate es una aplicacion web local orientada a demostrar el acceso de usuarios mediante un canal protegido con HTTPS y un certificado digital autofirmado generado con OpenSSL.

El nombre combina:

- **Cipher**: referencia al cifrado y la proteccion de la informacion.
- **Gate**: referencia al punto de entrada o puerta de acceso al sistema.

## 2. Lenguaje y framework utilizado

### Lenguaje principal

- **C#** para la logica del servidor y el modelo de la pagina.

### Framework y plataforma

- **ASP.NET Core Razor Pages** para construir la aplicacion web.
- **.NET 10** como plataforma de ejecucion.
- **Kestrel** como servidor web local integrado en ASP.NET Core.
- **Bootstrap** como base inicial para algunos componentes visuales.
- **CSS personalizado** para la identidad visual de CipherGate y el diseño responsive.
- **OpenSSL** para generar el certificado digital autofirmado del entorno local.

### Estructura principal

- `Pages/Index.cshtml`: interfaz del inicio de sesion.
- `Pages/Index.cshtml.cs`: validacion y procesamiento del formulario.
- `Pages/Shared/_Layout.cshtml`: estructura comun, navegacion y nombre de la aplicacion.
- `wwwroot/css/site.css`: estilos visuales personalizados.
- `Program.cs`: configuracion y arranque de ASP.NET Core.
- `Properties/launchSettings.json`: perfiles HTTP y HTTPS de desarrollo.
- `certs/localhost.pfx`: certificado utilizado por Kestrel.
- `scripts/generate-dev-certificate.ps1`: automatizacion de la generacion del certificado.

## 3. Funcionalidades minimas

### Inicio de sesion

La pantalla principal permite introducir:

- Nombre de usuario.
- Contraseña.
- Boton de ingreso.

### Validacion del formulario

El sistema comprueba que:

- El usuario no este vacio.
- La contraseña no este vacia.
- Los errores se muestren junto al campo correspondiente.
- Los datos se envien mediante una solicitud HTTP POST.

### Respuesta de acceso

Cuando los campos son validos, la aplicacion muestra un mensaje de bienvenida para confirmar que el formulario fue procesado.

> En esta version el acceso es demostrativo. Todavia no existe una base de datos ni un sistema real de autenticacion de usuarios.

### Comunicacion HTTPS

La aplicacion puede ejecutarse mediante:

```text
https://localhost:7189
```

Kestrel carga un certificado autofirmado en formato PKCS#12 (`.pfx`) para cifrar la comunicacion local mediante TLS.

### Redireccion HTTPS

ASP.NET Core tiene habilitada la redireccion HTTPS mediante `UseHttpsRedirection()`, de forma que las solicitudes HTTP pueden dirigirse al canal seguro cuando el perfil de ejecucion lo permite.

### Proteccion antifalsificacion

Razor Pages incorpora automaticamente un token antiforgery en los formularios POST para ayudar a proteger el envio frente a solicitudes falsificadas.

### Interfaz responsive

La interfaz se adapta a pantallas de escritorio y dispositivos moviles mediante reglas CSS responsive.

### Identidad visual

CipherGate incluye:

- Marca visual propia.
- Paleta de colores asociada con confianza y seguridad.
- Indicadores de canal cifrado y estado de sesion.
- Navegacion en español.
- Mensajes y etiquetas de formulario en español.

## 4. Alcance actual

La aplicacion esta enfocada en demostrar:

1. La creacion de un formulario de inicio de sesion.
2. La ejecucion de una aplicacion ASP.NET Core en un servidor local.
3. La generacion de un certificado autofirmado mediante OpenSSL.
4. La integracion del certificado con Kestrel.
5. La validacion del acceso utilizando HTTPS.

## 5. Mejoras futuras

Como siguientes etapas se pueden incorporar:

- Registro de usuarios.
- Base de datos para credenciales.
- Hash seguro de contraseñas con un algoritmo apropiado.
- Autenticacion real mediante cookies o ASP.NET Core Identity.
- Control de sesiones y cierre de sesion.
- Gestion de roles y permisos.
- Renovacion automatica de certificados.
- Sustitucion del certificado autofirmado por uno emitido por una autoridad certificadora en produccion.

## 6. Consideraciones de seguridad

El certificado autofirmado y las claves generadas son exclusivamente para desarrollo local. No deben utilizarse como certificados de produccion.

La contraseña del certificado configurada en el perfil de desarrollo tampoco debe mantenerse como secreto fijo en un entorno real. En produccion debe gestionarse mediante un sistema seguro de secretos o variables protegidas.
