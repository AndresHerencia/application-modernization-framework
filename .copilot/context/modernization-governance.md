# Gobierno de la modernización

Criterios autoritativos de aprobación, evidencia, alcance y ciclo de vida para todos los agentes y skills del framework.

## OpenSpec es la autoridad del ciclo de vida

- OpenSpec administra el ciclo de vida y los artefactos de cada change.
- AMF aporta métodos reutilizables, políticas de objetivos y criterios de revisión.
- No crear un orquestador ni un ciclo de vida paralelo.
- Los artefactos proposal/design/spec/tasks describen el trabajo previsto; no autorizan su implementación.

## Solicitud estándar del desarrollador

`openspec-propose actualizar aplicacion java segun el framework de modernizacion de aplicaciones`

Esta solicitud significa:

- Preparar una propuesta OpenSpec utilizando AMF.
- Aplicar Java 21 LTS como baseline común.
- Identificar el runtime WebLogic aprobado por AT&T antes de seleccionar Spring Boot: WebLogic 15.1.1 corresponde al perfil Spring Boot 3.5.x; WebLogic 14.1.2 corresponde al perfil Spring Boot 2.7.x de compatibilidad/transición.
- No elegir ni cambiar WebLogic por cuenta propia. Si la decisión no está documentada, solicitar confirmación.
- No preguntar al desarrollador qué agente, skill o contexto debe utilizar.
- Inspeccionar el repositorio y establecer su línea base.
- Crear o actualizar únicamente los artefactos de planificación OpenSpec; no modificar código fuente, build, dependencias ni runtime durante la propuesta.
- Documentar objetivos existentes superiores, restricciones autoritativas en conflicto, falta de evidencia del runtime de despliegue y otros puntos que requieran una decisión real.

## Límites de aprobación

Obtener aprobación humana explícita antes de modificar código fuente de la aplicación, archivos de build, dependencias o configuración de runtime; cambiar seguridad, persistencia o comportamiento observable externamente; ejecutar comandos externos, destructivos, costosos o con impacto en producción; o realizar commits, push, merges, publicaciones o despliegues. La aprobación debe identificar el alcance. Una solicitud genérica de propuesta autoriza la planificación, no la implementación. Detenerse ante conflictos reales de alcance o impacto que sigan sin resolver.

## Gobierno de cambios mínimos

- Clasificar cada cambio propuesto como requerido, justificado pero opcional, o no justificado/fuera de alcance.
- Solo los cambios requeridos forman parte de las tareas predeterminadas de implementación.
- Las mejoras opcionales requieren aprobación explícita por separado.
- Excluir los cambios no justificados.
- Las actualizaciones de dependencias/plugins requieren evidencia de incompatibilidad, seguridad, ciclo de vida o un requisito explícito.
- Marcar tareas como completadas únicamente cuando exista evidencia de ejecución.

## Evidencia y trazabilidad

Respaldar los hallazgos con rutas y líneas del repositorio, salidas de pruebas, CI o referencias autorizadas. Registrar la rama/commit de línea base y el estado del árbol de trabajo cuando corresponda. Separar hechos, supuestos, hipótesis y decisiones pendientes. Revisar el diff completo. Informar los comandos exactos y sus resultados reales; nunca afirmar que se ejecutaron comprobaciones que no se realizaron. Registrar limitaciones y riesgos residuales.

## Disciplina documental

Priorizar los artefactos OpenSpec y seguir el perfil OpenSpec instalado. Generar informes independientes solo cuando lo exijan el gobierno o el riesgo. Mantener la documentación proporcional y evitar duplicaciones.