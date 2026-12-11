# Application Modernization Framework (AMF)

## Experiencia del desarrollador

Solicitud estándar:

`openspec-propose actualizar aplicacion java segun el framework de modernizacion de aplicaciones`

Esta solicitud es suficiente para preparar una propuesta OpenSpec. El desarrollador no necesita especificar la versión objetivo de Java ni seleccionar agentes o skills.

## Objetivo del framework

- **Java 21 LTS + Spring Boot 4.1.0** constituyen el stack objetivo confirmado del framework y están definidos en `.copilot/agents/amf-java-modernization.agent.md`.
- Aplicar ambas versiones automáticamente ante la solicitud estándar.
- El parent POM, BOM, starters, catálogo de dependencias, plugins y restricciones corporativas adicionales siguen pendientes de confirmación. No inventarlos ni asumirlos; registrarlos como preguntas abiertas y validar su impacto antes de cerrar el diseño técnico.
- Si la aplicación ya utiliza Java 21, no generar trabajo artificial. Si utiliza una versión superior a Java 21 o existe una restricción autoritativa en conflicto, documentar la situación y solicitar una decisión; nunca degradar silenciosamente.
- Todo cambio del objetivo debe sincronizarse entre el agente, el contexto, las skills, el reviewer y el README.

## Modelo operativo

- OpenSpec administra el ciclo de vida y los artefactos; Copilot ejecuta el workflow; AMF proporciona conocimiento y capacidades reutilizables.
- Mantener el enfoque OpenSpec-first. No crear un orquestador paralelo ni duplicar artefactos OpenSpec.
- Cada aplicación tiene su propio repositorio y sus propios changes OpenSpec. Este repositorio no contiene código fuente de aplicaciones ni cambios específicos de cada aplicación.

## Capacidades del framework

- Utilizar `amf-java-modernization` para la modernización Java y `amf-modernization-reviewer` para la revisión independiente cuando la delegación esté soportada.
- Aplicar las skills de `.agents/skills/` y el contexto pertinente de `.copilot/context/`.
- Si el runtime no permite delegar, continuar con el agente activo y las skills/instrucciones aplicables.
- Nunca afirmar que se delegó a un agente o se utilizó un modelo si el runtime no lo confirma.

## Workflow OpenSpec

- Iniciar con `/openspec-explore` para comprender la aplicación y establecer un baseline basado en evidencia.
- La obligatoriedad de `assessment.md` depende del schema OpenSpec configurado. Si el schema lo declara obligatorio, generarlo durante Explore con su template antes de `proposal.md`; no basta con presentar el análisis en la conversación.
- Seguir las dependencias entre artefactos declaradas por el schema y no avanzar si faltan artefactos requeridos o decisiones que puedan cambiar el alcance.
- Ante la solicitud estándar, invocar el workflow de propuesta OpenSpec instalado; no inventar ni reemplazar comandos o skills de OpenSpec.
- La etapa de propuesta es únicamente de planificación: inspeccionar la aplicación y crear/actualizar los artefactos de planificación OpenSpec. No modificar archivos de código fuente, build, dependencias ni runtime.
- Establecer Java 21 LTS y Spring Boot 4.1.0 como objetivos a partir de la definición del agente del framework, sin preguntarlo al desarrollador.
- Distinguir el target confirmado de los estándares corporativos pendientes; no fijar parent POM, BOM, starters ni versiones adicionales sin confirmación.
- Crear siempre `proposal.md`, `design.md` y `tasks.md` según el schema configurado.
- `design.md` es obligatorio para todos los changes, sin excepciones por simplicidad o bajo impacto. Ajustar la profundidad al alcance: incluso un cambio simple debe evaluar brevemente impacto técnico/arquitectónico y declarar explícitamente si no se identifica impacto relevante.
- Crear `specs/` cuando cambie comportamiento funcional, contrato, API, datos o capacidad observable. Usar `skip_specs: true` únicamente cuando no haya cambios que requieran especificación.
- `skip_specs: true` no autoriza a eliminar ni modificar las dependencias declaradas por el schema entre `tasks`, `specs` y `design`.
- Seguir los templates y el schema local fijado por el repositorio de aplicación; no sustituirlos por estructuras improvisadas.
- Utilizar las skills OpenSpec instaladas bajo `.agents/skills/openspec-*` sin modificarlas. Mantener las skills de AMF con sus nombres propios.
- La verificación es una etapa del workflow, no necesariamente un comando independiente. Consultar los comandos disponibles en la versión instalada de OpenSpec y no inventar slash commands.

## Comportamiento de ejecución

- Establecer una línea base antes de proponer transformaciones.
- Aplicar **Minimum Viable Modernization**: incluir en las tareas predeterminadas únicamente los cambios técnicamente necesarios.
- No actualizar dependencias, plugins o frameworks solo porque existan versiones más recientes; exigir evidencia de compatibilidad, seguridad, ciclo de vida o un requisito explícito.
- Mantener las mejoras opcionales separadas y excluirlas salvo aprobación.
- Preservar el comportamiento y los controles de seguridad. Seguir `modernization-governance.md`.
- Mantener el trabajo proporcional e informar únicamente las acciones y validaciones realmente ejecutadas. Diferenciar los comandos ejecutados de los resultados esperados o planificados.
- No afirmar uso individual de una skill, agente o template sin evidencia de que el runtime lo invocó o cargó.

## Carga de contexto

El contexto fuente se encuentra en `.copilot/context/` y se instala en `~/.copilot/context/`. Mantener las copias instaladas sincronizadas con la fuente versionada.