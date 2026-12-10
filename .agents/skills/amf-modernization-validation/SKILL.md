---
name: amf-modernization-validation
description: Establece evidencia de build, pruebas, regresión y seguridad antes y después de cambios de modernización Java 21 de alcance mínimo.
---

# Validación de modernización

## Reglas operativas

- Derivar los criterios de aceptación del change OpenSpec aprobado y del objetivo Java 21 del framework.
- Establecer commit de línea base, estado del árbol de trabajo, estado de build/pruebas y entorno antes de comparar.
- Distinguir release del compilador, JDK de toolchain, JDK local de build y runtime de despliegue.
- Validar el conjunto mínimo de cambios requeridos; no ampliar el alcance para hacer pasar comprobaciones no relacionadas.
- Distinguir las comprobaciones planificadas de los comandos realmente ejecutados.
- Ejecutar únicamente comandos autorizados y seguros para el entorno objetivo.
- Clasificar fallos como código, pruebas, dependencia, entorno o infraestructura solo cuando exista evidencia.
- Nunca afirmar que una comprobación pasó si no se ejecutó y finalizó satisfactoriamente.
- Comparar el comportamiento observable cuando puedan verse afectados APIs, serialización, errores, transacciones, seguridad o salida CLI.
- Registrar en OpenSpec riesgos residuales, comprobaciones no disponibles y limitaciones.

## Estrategia de regresión

- Preferir pruebas repetibles e independientes de servicios externos activos.
- Comparar línea base y candidato con toolchains equivalentes cuando sea viable.
- Probar el comportamiento modificado y el comportamiento crítico que debe permanecer sin cambios; la cantidad de pruebas no equivale a calidad de cobertura.
- Un punto de extensión HTTP/cliente simulado valida la lógica de la aplicación, no la integración real de la biblioteca cliente.
- Validar de forma independiente los cambios de dependencias/plugins e inspeccionar su impacto en APIs y comportamiento.

### Criterios de validación de toolchain Java

Para una modernización Java 21, la validación debe demostrar:

- [ ] `java -version` informa JDK 21.
- [ ] `mvn -version` informa JDK 21.
- [ ] La compilación Maven utiliza `release 21`.
- [ ] Las pruebas Maven se ejecutan satisfactoriamente bajo JDK 21.
- [ ] `mvn clean verify` finaliza satisfactoriamente.
- [ ] El runtime de despliegue se confirma de forma independiente como Java 21.

Si Maven se ejecuta con otro JDK, el build puede aportar evidencia de compatibilidad del compilador, pero no debe reportarse como validación completa del runtime Java 21.

El informe de validación debe identificar explícitamente:

- Objetivo del compilador.
- JDK de ejecución de Maven.
- JDK de ejecución de pruebas.
- Resultados de build y pruebas.
- Estado de verificación del runtime de despliegue.