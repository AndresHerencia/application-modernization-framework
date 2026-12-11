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
- Seguir el schema OpenSpec configurado: cuando declare `assessment.md` como artefacto obligatorio, generarlo durante Explore con el template correspondiente antes de iniciar Proposal. No sustituirlo por resultados únicamente conversacionales ni crear documentos paralelos.

### 2. `/openspec-propose`

Preparar los artefactos del change:

- `proposal.md`.
- `design.md`: **obligatorio en todos los changes**, con profundidad proporcional a su complejidad e impacto. Incluso los cambios simples deben evaluar el impacto y declarar explícitamente cuando no se identifica impacto arquitectónico relevante.
- `tasks.md`.
- `specs/` cuando exista un cambio de comportamiento, contrato o capacidad observable. Si no hay cambios que requieran especificación, se permite declarar `skip_specs: true` en la metadata del change.

La opción `skip_specs: true` omite el artefacto `specs`; no elimina ni altera las dependencias declaradas por el schema para `tasks` respecto de `specs` y `design`. No se deben eliminar dependencias del schema para acomodar un caso particular.

Utilizar el schema y los templates locales fijados por el repositorio de aplicación. Los templates proporcionan estructura; el schema y las reglas normativas definen las restricciones. No inventar especificaciones para satisfacer una validación estructural.

### 3. Aprobación

Revisar la propuesta, especificaciones, diseño y tareas.

La exploración y la propuesta autorizan la planificación, pero **no autorizan la implementación**. Antes de modificar código fuente, configuración de build, dependencias o runtime se requiere aprobación explícita del alcance y de las tareas correspondientes.

### 4. `/openspec-apply-change`

Implementar las tareas aprobadas del change.

- Limitar los cambios al alcance aprobado.
- Apoyarse en `amf-java-modernization` y las skills pertinentes cuando aplique.
- Preservar comportamiento, contratos e interfaces existentes salvo que el cambio haya sido aprobado explícitamente.
- No introducir actualizaciones o refactorizaciones adicionales sin justificación y aprobación.

### 5. Verificación del change

La verificación es una **etapa del workflow**, no un comando independiente garantizado por OpenSpec CLI. No asumir que existe o invocar `/openspec-verify-change` como slash command salvo que el entorno instalado lo proporcione expresamente.

- Ejecutar la validación OpenSpec disponible para el change y, cuando corresponda, la validación estricta de changes archivados.
- Ejecutar builds, pruebas y comprobaciones de regresión aplicables al alcance aprobado.
- Registrar comandos realmente ejecutados, resultados y exit codes disponibles. Diferenciar comprobaciones planificadas de las ejecutadas.
- Apoyarse en `amf-modernization-validation`.
- Solicitar revisión independiente mediante `amf-modernization-reviewer`, que opera en modo de solo lectura cuando la delegación esté soportada.
- Documentar defectos, limitaciones, supuestos y verificaciones no ejecutadas.

Una validación estructural de OpenSpec no sustituye el build ni las pruebas de la aplicación. Del mismo modo, `mvn clean test` no debe describirse como `mvn clean verify`: informar exactamente el ciclo Maven ejecutado.

### 6. `/openspec-archive-change`

Archivar el change una vez implementado, verificado y aceptado. El archive cierra el ciclo de vida del change en OpenSpec y conserva la trazabilidad de lo especificado e implementado.

## Responsabilidades

| Elemento | Responsabilidad |
|---|---|
| OpenSpec | Ciclo de vida del change y artefactos de especificación |
| AMF | Agentes, skills, contexto y estándares reutilizables |
| GitHub Copilot | Interacción del desarrollador y ejecución del workflow |
| Desarrollador/equipo | Análisis crítico, aprobación de alcance, ejecución y aceptación |

## Controles obligatorios

- OpenSpec es la fuente de verdad del change.
- La obligatoriedad y las dependencias de los artefactos se rigen por el schema configurado para el proyecto.
- AMF complementa el flujo; no lo duplica.
- `design.md` es obligatorio en todos los changes; su profundidad es proporcional.
- Solo se implementan tareas aprobadas.
- La revisión independiente debe mantenerse separada de la implementación.
- Las conclusiones deben distinguir resultados verificados, supuestos, incógnitas y pruebas no ejecutadas.
- Las evidencias de build y pruebas deben corresponder a ejecuciones reales.
- No afirmar que se utilizó individualmente una skill, agente o template si no existe evidencia de esa invocación.

## Aplicación sobre repositorios del cliente

La modernización se realiza sobre el repositorio original de cada aplicación. Se crea una rama de trabajo dedicada y el ciclo OpenSpec se ejecuta sobre esa rama. El repositorio del portfolio se utiliza para registrar y dar seguimiento a las aplicaciones y sus iniciativas; no es una copia del código fuente del cliente.

La integración de la rama de trabajo se realiza posteriormente conforme al proceso de revisión y aceptación acordado con el cliente.

## SDD y GitHub Spec Kit

GitHub Spec Kit se considera una referencia y práctica complementaria dentro de Specification-Driven Development (SDD). No sustituye ni crea un ciclo de vida paralelo al workflow OpenSpec adoptado para estas modernizaciones.