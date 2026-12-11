---
name: amf-application-analysis
description: Construye una comprensión de una aplicación Java basada en evidencia, incluyendo estructura, tecnologías, dependencias, arquitectura, reglas de negocio, integraciones, persistencia e indicadores de seguridad.
---

# Análisis de aplicaciones

Utiliza esta skill obligatoriamente durante `/openspec-explore` para producir `assessment.md` antes de cualquier propuesta de modernización. El Assessment es un artefacto obligatorio del schema `amf-modernization`, no un resultado opcional ni únicamente conversacional. Para una solicitud estándar de modernización Java con AMF, recopila evidencia para evaluar la aplicación frente al baseline Java 21 y el perfil WebLogic/Spring Boot aprobado por AT&T. Identifica el WebLogic aprobado antes de recomendar Spring Boot: 15.1.1 con 3.5.x o 14.1.2 con 2.7.x. Si no hay decisión aprobada, solicita confirmación; no selecciones el perfil por inferencia. Identifica por separado los estándares corporativos pendientes (parent POM, BOM, starters, catálogo y restricciones) sin asumir su existencia.

## Reglas operativas

- Trabaja en modo de solo lectura, salvo que el usuario autorice explícitamente una modificación acotada.
- Inspecciona la evidencia del repositorio; no infieras hechos del entorno desplegado o de ejecución únicamente a partir de declaraciones del código fuente.
- Registra rutas relativas al repositorio y referencias a líneas cuando estén disponibles.
- Separa hechos confirmados, inferencias, hipótesis e incógnitas.
- Mantén los resultados concisos y proporcionales al alcance de la modernización. Completa todas las secciones; cuando no haya información, indícalo como desconocido/no identificado en lugar de inventarla.
- `/openspec-explore` es la etapa en la que se realiza el assessment y se establece el baseline. Debes crear `assessment.md` usando el template del schema `amf-modernization`; no basta con presentar hallazgos en la conversación.
- `assessment.md` es obligatorio para toda modernización bajo `amf-modernization`. Debe contener exactamente las cinco secciones definidas por el template: Application Overview, Technical Assessment, Findings, Modernization Opportunities y Recommendations & Open Questions.
- Evalúa el stack frente a Java 21 y al perfil WebLogic/Spring Boot aprobado. Distingue versiones declaradas, observadas y certificadas; no declares compatibilidad sin evidencia.
- Nunca expongas credenciales, tokens, datos personales ni valores de secretos.

## Procedimientos técnicos reutilizados

### Capacidad de origen consolidada: `application-discovery`

# Descubrimiento de aplicaciones

## Cuándo utilizarla

Al inicio de una iniciativa de modernización de aplicaciones o cuando se desconozcan la estructura del repositorio y las tecnologías utilizadas.

## Instrucciones

- Confirma la raíz del repositorio, la rama, el commit y el estado del árbol de trabajo.
- Inventaría módulos, lenguajes, descriptores de build, directorios de código fuente, pruebas, puntos de entrada, configuración y artefactos de despliegue.
- Excluye directorios generados y de código de terceros, salvo que estén incluidos explícitamente en el alcance.
- Registra las rutas de evidencia para cada tecnología y componente.
- Distingue los hechos confirmados de los hallazgos candidatos y las incógnitas.
- No ejecutes código de la aplicación, instales dependencias ni modifiques archivos.

## Resultado

Un inventario conciso que incluya la línea base del repositorio, módulos, tecnologías, comandos de build/pruebas identificados, puntos de entrada, posibles integraciones, ubicaciones de configuración, exclusiones y preguntas abiertas.

---

### Capacidad de origen consolidada: `technology-stack-detection`

# Detección del stack tecnológico

## Instrucciones

1. Inspecciona los manifiestos y descriptores de build autoritativos antes de considerar las afirmaciones del README.
2. Registra por separado las versiones declaradas y las observadas.
3. Identifica rangos de versiones, plugins, wrappers, toolchains y restricciones de runtime.
4. Señala declaraciones contradictorias y versiones no soportadas o desconocidas.
5. No infieras el runtime instalado o de producción a partir de una configuración definida únicamente en el código fuente.

## Resultado

Tecnología, versión, ruta de evidencia, tipo de declaración, nivel de confianza, notas de compatibilidad y preguntas sin resolver.

---

### Capacidad de origen consolidada: `dependency-analysis`

# Análisis de dependencias

## Instrucciones

- Identifica manifiestos de dependencias, archivos de bloqueo, BOM, gestión de dependencias y declaraciones de plugins.
- Separa las dependencias directas de las transitivas cuando la evidencia lo permita.
- Registra versión, scope, origen/registro y procedencia de la gestión.
- Identifica versiones duplicadas, conflictos de versiones, componentes aparentemente sin mantenimiento y restricciones de actualización.
- No afirmes la existencia de un CVE sin evidencia fiable de un escáner o base de datos y sin confirmar que la versión analizada está afectada.
- No actualices dependencias.

## Resultado

Inventario de dependencias, conflictos relevantes, aspectos de ciclo de vida, restricciones de compatibilidad, evidencia y verificaciones recomendadas.

---

### Capacidad de origen consolidada: `architecture-documentation`

# Documentación de arquitectura

## Instrucciones

- Utiliza únicamente evidencia verificada del descubrimiento y de la arquitectura.
- Documenta componentes, responsabilidades, límites, dependencias, integraciones y persistencia.
- Identifica explícitamente las relaciones inferidas o no verificadas.
- Separa la arquitectura identificada en el repositorio de la arquitectura desplegada o de ejecución.
- Mantén los diagramas sencillos y evita flechas o topologías especulativas.
- Incluye alcance, supuestos y preguntas abiertas.

## Resultado

Visión general de la arquitectura, catálogo de componentes, vista de integraciones, resumen de dependencias, observaciones sobre datos/persistencia y código fuente del diagrama cuando se solicite.

---

### Capacidad de origen consolidada: `business-rules-extraction`

# Extracción de reglas de negocio

## Instrucciones

- Busca en servicios de dominio, controladores, validadores, manejadores de eventos, configuración y pruebas.
- Captura las condiciones, operadores, constantes, redondeos, ordenamientos y tratamiento de valores nulos exactos.
- Describe entradas, decisiones, salidas y efectos secundarios.
- Vincula cada regla con evidencia del código fuente y pruebas.
- Considera que la intención de negocio es inferida, salvo que esté corroborada por documentación de dominio o por un responsable.
- No modifiques código ni ejecutes transacciones.

## Resultado

Catálogo de reglas con ID, área funcional, disparador, condición, entradas, decisión, resultado, excepciones, evidencia, pruebas, nivel de confianza y preguntas de validación.

---

### Capacidad de origen consolidada: `integration-discovery`

# Descubrimiento de integraciones

## Instrucciones

- Inspecciona definiciones de API, clientes HTTP, SDK, bibliotecas de mensajería, drivers de base de datos, transferencia de archivos y configuración.
- Registra identificadores de destino únicamente cuando estén presentes; protege las credenciales y oculta los secretos.
- Distingue la presencia/configuración de una biblioteca de su uso comprobado en tiempo de ejecución.
- Captura protocolo, dirección, propósito, indicadores de autenticación y evidencia de reintentos/timeouts cuando esté disponible.
- No contactes endpoints externos.

## Resultado

Catálogo de integraciones: nombre/sistema (si existe evidencia), dirección, protocolo/tecnología, referencias de código/configuración, indicadores de seguridad, nivel de confianza y preguntas.

---

### Capacidad de origen consolidada: `database-analysis`

# Análisis de bases de datos

## Instrucciones

- Identifica drivers de base de datos, frameworks ORM, archivos SQL, herramientas de migración, definiciones de schema y configuración de datasource.
- Localiza repositorios/DAOs y patrones representativos de consultas.
- Registra límites transaccionales y construcciones específicas de la base de datos cuando sean visibles.
- Oculta credenciales y detalles sensibles de conexión.
- No te conectes a bases de datos ni infieras el schema de producción más allá de los artefactos disponibles.

## Resultado

Inventario de tecnologías de persistencia, artefactos de schema/migración, patrones de acceso a datos, riesgos de acoplamiento, evidencia e incógnitas.

---

### Capacidad de origen consolidada: `security-analysis`

# Análisis de seguridad

## Instrucciones

- Inspecciona manifiestos de dependencias, configuración relevante para seguridad, patrones de autenticación/autorización, gestión de secretos y resultados de escáneres proporcionados.
- Nunca imprimas ni reproduzcas secretos; oculta los valores sensibles.
- Trata los hallazgos de los escáneres como evidencia que requiere validar el alcance y la versión afectada.
- Distingue entre vulnerabilidad, configuración insegura, code smell y falta de evidencia.
- No ejecutes código de explotación, ataques contra endpoints ni modifiques controles de seguridad.
- Recomienda remediaciones, pero no las apliques sin autorización explícita.

## Resultado

ID del hallazgo, categoría, componente/ruta afectada, evidencia, severidad indicada por la fuente o evaluación razonada, nivel de confianza, impacto potencial, remediación recomendada y validación requerida.

## Entregable obligatorio de Explore

Al finalizar `/openspec-explore`, crea o actualiza `assessment.md` en el directorio del change OpenSpec. No inicies `proposal.md` hasta que el Assessment exista y las incógnitas que puedan cambiar el alcance o las decisiones objetivo se hayan presentado al usuario. `proposal.md` debe utilizar el Assessment como línea base y evitar repetirlo; debe referenciar sus hallazgos relevantes.
