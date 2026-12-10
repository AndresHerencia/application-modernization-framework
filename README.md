# Application Modernization Framework (AMF)

AMF proporciona activos reutilizables para apoyar la modernización de aplicaciones mediante IA: agentes, skills, contexto e instrucciones para GitHub Copilot.

## Instalación en Windows

Abre **CMD** y ejecuta este único comando:

```bat
curl.exe -fsSL https://raw.githubusercontent.com/AndresHerencia/application-modernization-framework/main/installer/bootstrap.cmd -o "%TEMP%\amf-install.cmd" && call "%TEMP%\amf-install.cmd"
```

El script de bootstrap descarga por HTTPS los activos de la última GitHub Release estable, sin requerir Git, GitHub CLI ni autenticación en GitHub. Verifica el paquete contra el checksum SHA-256 publicado, lo extrae y ejecuta `installer\install.cmd`.

**Requisitos:** Windows 10/11 con `curl.exe`, `tar.exe`, `powershell.exe`, `robocopy.exe` y `reg.exe` disponibles. La instalación es por usuario y no requiere privilegios de administrador.

## Ubicación de instalación

Los activos se instalan en:

- `%USERPROFILE%\.copilot\agents`
- `%USERPROFILE%\.copilot\context`
- `%USERPROFILE%\.agents\skills`
- `%USERPROFILE%\.copilot\copilot-instructions.md`
- `%USERPROFILE%\.amf` (versión, manifiesto y comandos de administración)

El instalador no sobrescribe archivos existentes de agentes o contexto, carpetas de skills ni un archivo global `copilot-instructions.md`. También se detiene si ya existe `%USERPROFILE%\.amf`, para evitar mezclar archivos de administración de distintas instalaciones. Revisa cualquier conflicto informado antes de continuar; no elimines las carpetas completas `.agents` o `.copilot`.

## Comandos disponibles

- `amf version`
- `amf validate`
- `amf uninstall`

Si el comando `amf` no se reconoce, abre una nueva ventana de CMD después de la instalación. El comando `amf update` está deshabilitado intencionalmente en esta versión; para actualizar, instala una nueva release después de gestionar de forma segura la instalación existente.

Consulta los [detalles de distribución e instalación](distribution/README-DISTRIBUTION.md).