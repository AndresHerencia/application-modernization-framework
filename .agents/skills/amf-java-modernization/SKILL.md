---
name: amf-java-modernization
description: Planifica e implementa modernizaciones Java 21 y Spring Boot según el perfil WebLogic aprobado por AT&T, con análisis de compatibilidad, cambios mínimos y preservación del comportamiento.
---

# Modernización Java

## Política del objetivo

- Java 21 LTS es el baseline común.
- Identificar el runtime WebLogic aprobado por AT&T antes de seleccionar Spring Boot: WebLogic 15.1.1 utiliza el perfil objetivo Spring Boot 3.5.x; WebLogic 14.1.2 utiliza el perfil legacy/transicional Spring Boot 2.7.x.
- No cambiar ni inferir el runtime WebLogic. Si no está aprobado/documentado, solicitar confirmación antes de definir Spring Boot.
- No bajar a Java 17 por utilizar WebLogic 14.1.2.
- La matriz expresa perfiles objetivo del portfolio, no certificación de compatibilidad. Validar versiones/parches exactos, JDK, APIs Servlet/Jakarta/Java EE, empaquetado y dependencias.
- El parent POM, BOM, starters, catálogo de dependencias y restricciones corporativas adicionales siguen pendientes de confirmación.
- Detectar la versión de origen y distinguir la configuración del compilador, toolchain, JDK local de build y runtime de despliegue.
- Si la aplicación ya utiliza Java 21, evitar cambios de versión innecesarios. Si utiliza una versión superior a Java 21 o existe una restricción autoritativa en conflicto, documentar y solicitar una decisión; nunca degradar silenciosamente.

## Procedimiento

1. Leer los artefactos OpenSpec activos y los principios, estándares Java y gobierno de AMF pertinentes.
2. Establecer la línea base del repositorio, configuración de build, dependencias/plugins, pruebas y evidencia de validación.
3. Determinar los cambios mínimos necesarios para alcanzar Java 21 y la versión Spring Boot del perfil WebLogic aprobado.
4. Comprobar si plugins, frameworks y dependencias existentes son compatibles tanto con Java 21 como con la versión Spring Boot del perfil aprobado antes de proponer actualizaciones.
5. Analizar los cambios de compatibilidad de Spring Framework, Spring Security, Spring Data, Jakarta, contenedor servlet y bibliotecas de terceros según las dependencias realmente presentes; no asumir que todas requieren migración.
6. Registrar como preguntas abiertas los estándares corporativos pendientes (parent POM, BOM, starters, catálogo, plugins y repositorios) y validar su impacto antes de cerrar el diseño.
7. Clasificar cada cambio como requerido, justificado pero opcional, o no justificado/fuera de alcance.
8. Mantener el trabajo opcional fuera del alcance de implementación predeterminado.
9. Definir comprobaciones de regresión para el comportamiento que debe permanecer estable.
10. Implementar incrementalmente las tareas aprobadas y revisar el diff completo.

## Controles de dependencias y plugins

No actualizar solo porque existan versiones más recientes. Exigir incompatibilidad verificada con Java 21, un problema sustentado de seguridad/ciclo de vida o un requisito explícito. Preferir el cambio compatible más pequeño. No combinar la actualización de Java con migraciones mayores de API no relacionadas. Mantener separadas la vigencia de dependencias y la remediación de vulnerabilidades, salvo aprobación.

## Comportamiento OpenSpec

Durante `openspec-propose`, inspeccionar y planificar únicamente; no modificar código fuente, build ni runtime de la aplicación. Establecer Java 21 en proposal/design/tasks. Seleccionar Spring Boot solo después de confirmar el perfil WebLogic aprobado. Seguir el perfil OpenSpec instalado para los artefactos y los cambios que no requieren specs. Marcar tareas como completadas únicamente con evidencia.

## Salvaguardas

Preservar comportamiento, contratos públicos y controles de seguridad. No cambiar autenticación, schemas, infraestructura ni arquitectura de despliegue salvo que estén dentro del alcance. Ejecutar únicamente comandos de validación autorizados. No realizar commit/push/merge/despliegue sin autorización explícita.

### Verificación del entorno de build

Antes de ejecutar Maven:

1. Ejecutar `java -version`.
2. Ejecutar `mvn -version`.
3. Verificar que el JDK informado por Maven coincide con el JDK objetivo.
4. Si son diferentes, detener el workflow estándar de validación e informar la discrepancia.
5. No afirmar que se validó el runtime objetivo basándose únicamente en una compilación Maven satisfactoria con otro JDK.

Para Java 21, el runtime esperado de Maven es JDK 21.

No modificar dependencias de la aplicación, plugins Maven ni código fuente para compensar una discrepancia local de JAVA_HOME o PATH.