# Workflow de modernización con OpenSpec y AMF

## Propósito

Establecer el flujo de trabajo estándar para modernizar aplicaciones utilizando **OpenSpec** como autoridad del ciclo de vida del cambio y **Application Modernization Framework (AMF)** como conjunto de capacidades reutilizables de apoyo. La interacción y ejecución del desarrollador se realiza mediante **GitHub Copilot**.

AMF no reemplaza OpenSpec ni introduce un ciclo de vida paralelo. En cada etapa se debe indicar a GitHub Copilot que utilice los agentes, skills, contexto e instrucciones de AMF que correspondan.

## Flujo de trabajo

### 1. `/openspec-explore`

Explorar el problema y comprender el código base.

- Analizar la aplicación y su contexto técnico.
- Establecer un baseline basado en evidencia.
- Identificar hechos verificados, supuestos, incógnitas y riesgos.
- Apoyarse en la skill `amf-application-analysis`.

### 2. `/openspec-propose`

Preparar los artefactos del cambio:

- `proposal.md`
- `design.md` (**obligatorio en todos los cambios**, con profundidad proporcional).
- `tasks.md`
- `specs/` cuando exista un cambio de comportamiento, contrato o capacidad observable. Si no hay cambios a nivel de especificación (por ejemplo, tooling, documentación o refactor sin cambio funcional), se permite declarar `skip_specs: true` en el change; esto no elimina las dependencias de `tasks` respecto de `specs` y `design`.

Utilizar el contexto y los estándares de AMF para mantener consistencia con las políticas de modernización. La propuesta debe definir el alcance, las decisiones, los impactos y las tareas necesarias. No inventar especificaciones para satisfacer una validación estructural.

### 3. Aprobación

Revisar la propuesta, especificaciones, diseño y tareas.

La exploración y la propuesta autorizan la planificación, pero **no autorizan la implementación**. Antes de modificar código fuente, configuración de build, dependencias o runtime se requiere aprobación explícita del alcance y de las tareas correspondientes.

### 4. `/openspec-apply-change`

Implementar las tareas aprobadas de la especificación.

- Limitar los cambios al alcance aprobado.
- Apoyarse en `amf-java-modernization` y las skills pertinentes cuando aplique.
- Preservar comportamiento, contratos e interfaces existentes salvo que el cambio haya sido aprobado explícitamente.
- No introducir actualizaciones o refactorizaciones adicionales sin justificación y aprobación.

### 5. `/openspec-verify-change`

Comprobar que la implementación cumple la especificación.

- Ejecutar las verificaciones, builds y pruebas aplicables.
- Registrar evidencia real de ejecución.
- Apoyarse en `amf-modernization-validation`.
- Solicitar revisión independiente mediante `amf-modernization-reviewer`, que opera en modo de solo lectura.
- Documentar defectos, limitaciones, supuestos y verificaciones no ejecutadas.

### 6. `/openspec-archive-change`

Archivar el cambio una vez completado, verificado y aceptado. El archivo cierra el ciclo de vida del cambio en OpenSpec y conserva la trazabilidad de lo especificado e implementado.

## Responsabilidades

| Elemento | Responsabilidad |
|---|---|
| OpenSpec | Ciclo de vida del cambio y artefactos de especificación |
| AMF | Agentes, skills, contexto y estándares reutilizables |
| GitHub Copilot | Interacción del desarrollador y ejecución del workflow |
| Desarrollador/equipo | Análisis crítico, aprobación de alcance, ejecución y aceptación |

## Controles obligatorios

- OpenSpec es la fuente de verdad del cambio.
- AMF complementa el flujo; no lo duplica.
- Solo se implementan tareas aprobadas.
- La revisión independiente debe mantenerse separada de la implementación.
- Las conclusiones deben distinguir resultados verificados, supuestos, incógnitas y pruebas no ejecutadas.
- Las evidencias de build y pruebas deben corresponder a ejecuciones reales.

## Aplicación sobre repositorios del cliente

La modernización se realiza sobre el repositorio original de cada aplicación. Se crea una rama de trabajo dedicada y el ciclo OpenSpec se ejecuta sobre esa rama. El repositorio del portfolio se utiliza para registrar y dar seguimiento a las aplicaciones y sus iniciativas; no es una copia del código fuente del cliente.

La integración de la rama de trabajo se realiza posteriormente conforme al proceso de revisión y aceptación acordado con el cliente.

## SDD y GitHub Spec Kit

GitHub Spec Kit se considera una referencia y práctica complementaria dentro de Specification-Driven Development (SDD). No sustituye ni crea un ciclo de vida paralelo al workflow OpenSpec adoptado para estas modernizaciones.
