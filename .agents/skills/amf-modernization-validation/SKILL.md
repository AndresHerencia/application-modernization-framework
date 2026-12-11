---
name: amf-modernization-validation
description: Establece evidencia de build, pruebas, regresión y seguridad para modernizaciones Java 21 y Spring Boot según el perfil WebLogic aprobado.
---

# Validación de modernización

## Reglas operativas

- Derivar los criterios de aceptación del change OpenSpec aprobado y del perfil WebLogic/Java/Spring Boot aprobado por AT&T.
- Validar la compatibilidad efectiva de la combinación exacta WebLogic/JDK/Spring Boot y sus componentes a partir de la configuración y pruebas del proyecto; no inferirla solo por la versión declarada.
- Establecer commit de línea base, estado del árbol de trabajo, estado de build/pruebas y entorno antes de comparar.
- Distinguir release del compilador, JDK de toolchain, JDK local de build y runtime de despliegue.
- Validar el conjunto mínimo de cambios requeridos; no ampliar el alcance para hacer pasar comprobaciones no relacionadas.
- Distinguir las comprobaciones planificadas de los comandos realmente ejecutados.
- Ejecutar únicamente comandos autorizados y seguros para el entorno objetivo.
- Clasificar fallos como código, pruebas, dependencia, entorno o infraestructura solo cuando exista evidencia.
- Nunca afirmar que una comprobación pasó si no se ejecutó y finalizó satisfactoriamente.
- Comparar el comportamiento observable cuando puedan verse afectados APIs, serialización, errores, transacciones, seguridad o salida CLI.
- Registrar en OpenSpec riesgos residuales, comprobaciones no disponibles y limitaciones.
- No tratar una etapa conceptual de verificación como un comando OpenSpec disponible: consultar la CLI instalada y utilizar sus comandos reales.
- No equiparar validación estructural de OpenSpec con validación de build, pruebas o runtime de la aplicación.

## Estrategia de regresión

- Preferir pruebas repetibles e independientes de servicios externos activos.
- Comparar línea base y candidato con toolchains equivalentes cuando sea viable.
- Probar el comportamiento modificado y el comportamiento crítico que debe permanecer sin cambios; la cantidad de pruebas no equivale a calidad de cobertura.
- Un punto de extensión HTTP/cliente simulado valida la lógica de la aplicación, no la integración real de la biblioteca cliente.
- Validar de forma independiente los cambios de dependencias/plugins e inspeccionar su impacto en APIs y comportamiento.

### Criterios de validación de toolchain Java

Para una modernización con baseline Java 21, evaluar y reportar por separado los siguientes criterios:

- [ ] `java -version` identifica el JDK resuelto por el shell; confirmar que es JDK 21 cuando ese sea el entorno esperado.
- [ ] `mvn -version` identifica el JDK que ejecuta Maven; para la validación estándar Java 21 debe ser JDK 21.
- [ ] La configuración y el log del compilador demuestran `release 21`.
- [ ] Las pruebas Maven finalizan satisfactoriamente bajo el JDK identificado.
- [ ] Ejecutar `mvn clean verify` cuando el alcance y el proyecto lo requieran; no inferir este resultado a partir de `mvn clean test`.
- [ ] El runtime de despliegue se confirma de forma independiente como Java 21 cuando esté dentro del alcance o sea un gate de release.

Si Maven se ejecuta con otro JDK, el build puede aportar evidencia de compatibilidad del compilador, pero no debe reportarse como validación completa del runtime Java 21.

Un resultado satisfactorio de `mvn clean test` acredita ese ciclo de build y pruebas, no la ejecución de las fases adicionales de `verify`. Informar siempre el comando exacto ejecutado. No marcar `mvn clean verify` como satisfactorio si no se ejecutó.

El informe de validación debe identificar explícitamente:

- Objetivo del compilador.
- JDK de ejecución de Maven.
- JDK de ejecución de pruebas, si puede determinarse.
- Comandos exactos de build y pruebas, resultados y exit codes disponibles.
- Estado de verificación del runtime de despliegue.
- Comprobaciones planificadas que no se ejecutaron y sus motivos.