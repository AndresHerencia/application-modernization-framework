---
name: amf-java-modernization
description: Planifica e implementa la modernización hacia Java 21 LTS y Spring Boot 4.1.0 mediante análisis de compatibilidad basado en línea base, decisiones de cambio mínimo y preservación del comportamiento.
---

# Modernización Java

## Política del objetivo

- Stack objetivo del framework: **Java 21 LTS + Spring Boot 4.1.0**, definido de forma autoritativa en `.copilot/agents/amf-java-modernization.agent.md`.
- Una propuesta OpenSpec estándar de AMF selecciona implícitamente ambas versiones. No preguntar al desarrollador qué versiones elegir.
- El parent POM, BOM, starters, catálogo de dependencias y restricciones corporativas adicionales siguen pendientes de confirmación. No inventarlos ni asumir que Spring Boot 4.1.0 implica un estándar corporativo específico.
- Detectar la versión de origen y distinguir la configuración del compilador, toolchain, JDK local de build y runtime de despliegue.
- Si la aplicación ya utiliza Java 21, evitar cambios de versión innecesarios. Si utiliza una versión superior a Java 21 o existe una restricción autoritativa en conflicto, documentar y solicitar una decisión; nunca degradar silenciosamente.

## Procedimiento

1. Leer los artefactos OpenSpec activos y los principios, estándares Java y gobierno de AMF pertinentes.
2. Establecer la línea base del repositorio, configuración de build, dependencias/plugins, pruebas y evidencia de validación.
3. Determinar los cambios mínimos necesarios para alcanzar Java 21 LTS y Spring Boot 4.1.0.
4. Comprobar si plugins, frameworks y dependencias existentes son compatibles tanto con Java 21 como con Spring Boot 4.1.0 antes de proponer actualizaciones.
5. Analizar los cambios de compatibilidad de Spring Framework, Spring Security, Spring Data, Jakarta, contenedor servlet y bibliotecas de terceros según las dependencias realmente presentes; no asumir que todas requieren migración.
6. Registrar como preguntas abiertas los estándares corporativos pendientes (parent POM, BOM, starters, catálogo, plugins y repositorios) y validar su impacto antes de cerrar el diseño.
7. Clasificar cada cambio como requerido, justificado pero opcional, o no justificado/fuera de alcance.
8. Mantener el trabajo opcional fuera del alcance de implementación predeterminado.
9. Definir comprobaciones de regresión para el comportamiento que debe permanecer estable.
10. Implementar incrementalmente las tareas aprobadas y revisar el diff completo.

## Controles de dependencias y plugins

No actualizar solo porque existan versiones más recientes. Exigir incompatibilidad verificada con Java 21, un problema sustentado de seguridad/ciclo de vida o un requisito explícito. Preferir el cambio compatible más pequeño. No combinar la actualización de Java con migraciones mayores de API no relacionadas. Mantener separadas la vigencia de dependencias y la remediación de vulnerabilidades, salvo aprobación.

## Comportamiento OpenSpec

Durante `openspec-propose`, inspeccionar y planificar únicamente; no modificar código fuente, build ni runtime de la aplicación. Establecer Java 21 en proposal/design/tasks sin preguntar. Seguir el perfil OpenSpec instalado para los artefactos y los cambios que no requieren specs. Marcar tareas como completadas únicamente con evidencia.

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