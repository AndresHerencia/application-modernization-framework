# Procedimiento de distribución y publicación de AMF

## Requisitos del entorno de ejecución

El destino de instalación para usuarios finales es Windows 10/11. Las siguientes utilidades integradas deben estar disponibles en `PATH`:

- `curl.exe`: descarga los activos de la release pública mediante HTTPS.
- `tar.exe`: extrae el paquete ZIP.
- `powershell.exe`: calcula hashes SHA-256 mediante `Get-FileHash`.
- `robocopy.exe`: copia los directorios de skills.
- `reg.exe`: agrega el directorio de comandos de AMF al `PATH` del usuario.

La instalación para usuarios finales no requiere Git, GitHub CLI, instalación de Git, privilegios de administrador ni autenticación en GitHub.

## Flujo de bootstrap

El comando de una sola línea documentado descarga `installer/bootstrap.cmd` desde la rama pública `main`. A continuación, bootstrap:

1. Descarga `application-modernization-framework.zip` y `application-modernization-framework.zip.sha256` desde la última GitHub Release.
2. Verifica el checksum SHA-256 del ZIP antes de extraerlo.
3. Extrae el paquete mediante `tar.exe` de Windows.
4. Comprueba que estén presentes los puntos de entrada requeridos y ejecuta `installer/install.cmd`.
5. Elimina su directorio temporal de trabajo y devuelve el código de salida del instalador.

La última GitHub Release debe contener exactamente estos nombres de activos:

- `application-modernization-framework.zip`
- `application-modernization-framework.zip.sha256`

El archivo de checksum contiene el valor SHA-256 de 64 caracteres como primer elemento.

## Generar los activos de una release

Desde una sesión CMD de Windows ubicada en la raíz del repositorio, ejecuta:

```bat
distribution\package.cmd
```

El script prepara `.agents`, `.copilot`, `.github`, `installer` y `VERSION`; después genera tres archivos en `distribution\artifacts`:

- `application-modernization-framework-v{VERSION}.zip`: archivo versionado para trazabilidad.
- `application-modernization-framework.zip`: activo estable consumido por bootstrap.
- `application-modernization-framework.zip.sha256`: checksum consumido por bootstrap.

Para cada GitHub Release, carga el ZIP estable y su archivo de checksum. También se puede cargar el ZIP versionado como activo de release para trazabilidad. Publica la release únicamente después de verificar el ZIP y el checksum generados y completar una prueba de instalación de extremo a extremo.

## Alcance y seguridad de la instalación

La instalación es por usuario de Windows y no requiere privilegios de administrador. Los activos se instalan bajo `%USERPROFILE%\.copilot`, `%USERPROFILE%\.agents` y `%USERPROFILE%\.amf`.

- Si existen archivos de agentes o contexto, directorios de skills o instrucciones globales de Copilot, se informa un conflicto; no se sobrescriben ni combinan.
- Si ya existe el directorio de administración `%USERPROFILE%\.amf`, el instalador se detiene en lugar de mezclar metadatos de instalaciones distintas.
- El manifiesto registra la ruta y el hash SHA-256 de cada archivo administrado.
- La validación comprueba todos los archivos registrados contra los hashes almacenados.
- La desinstalación elimina únicamente los archivos registrados que no hayan cambiado y conserva los modificados.
- `amf update` permanece deshabilitado intencionalmente; no se anuncia ninguna capacidad de actualización o sobrescritura en el sitio.

## Evidencia de aceptación

La prueba de aceptación de Windows para el paquete 9.0.3 finalizó satisfactoriamente: checksum del paquete, extracción, instalación aislada, consulta de versión, validación de los nueve archivos administrados (incluidas las tres skills), protección contra instalaciones duplicadas y desinstalación segura. La prueba conservó los archivos modificados y no alteró el perfil real ni el `PATH` del usuario.