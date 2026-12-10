# Application Modernization Framework (AMF)

## Experiencia del desarrollador

Solicitud estándar:

`openspec-propose actualizar aplicacion java segun el framework de modernizacion de aplicaciones`

Esta solicitud es suficiente para preparar una propuesta OpenSpec. El desarrollador no necesita especificar la versión objetivo de Java ni seleccionar agentes o skills.

## Objetivo del framework

- **Java 21 LTS** es el objetivo del framework y está definido en `.copilot/agents/amf-java-modernization.agent.md`.
- Aplicar Java 21 automáticamente ante la solicitud estándar.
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

- Ante la solicitud estándar, invocar el workflow de propuesta OpenSpec instalado; no inventar ni reemplazar comandos o skills de OpenSpec.
- La etapa de propuesta es únicamente de planificación: inspeccionar la aplicación y crear/actualizar los artefactos de planificación OpenSpec. No modificar archivos de código fuente, build, dependencias ni runtime.
- Establecer Java 21 como objetivo a partir de la definición del agente del framework, sin preguntarlo al desarrollador.
- Seguir el perfil OpenSpec instalado para los artefactos de diseño/especificación y los cambios que no requieren specs.
- Utilizar las skills OpenSpec instaladas bajo `.agents/skills/openspec-*` sin modificarlas. Mantener las skills de AMF con sus nombres propios.

## Comportamiento de ejecución

- Establecer una línea base antes de proponer transformaciones.
- Aplicar **Minimum Viable Modernization**: incluir en las tareas predeterminadas únicamente los cambios técnicamente necesarios.
- No actualizar dependencias, plugins o frameworks solo porque existan versiones más recientes; exigir evidencia de compatibilidad, seguridad, ciclo de vida o un requisito explícito.
- Mantener las mejoras opcionales separadas y excluirlas salvo aprobación.
- Preservar el comportamiento y los controles de seguridad. Seguir `modernization-governance.md`.
- Mantener el trabajo proporcional e informar únicamente las acciones y validaciones realmente ejecutadas.

## Carga de contexto

El contexto fuente se encuentra en `.copilot/context/` y se instala en `~/.copilot/context/`. Mantener las copias instaladas sincronizadas con la fuente versionada.