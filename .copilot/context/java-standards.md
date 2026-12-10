# Estándares de modernización Java

## Objetivo del framework

- **Stack objetivo predeterminado y autoritativo del framework: Java 21 LTS + Spring Boot 4.1.0.** Ambos valores están confirmados como target de modernización.
- El objetivo está definido en `.copilot/agents/amf-java-modernization.agent.md`. Una propuesta estándar de modernización AMF selecciona implícitamente Java 21 y Spring Boot 4.1.0; no preguntar al desarrollador qué versiones elegir.
- El parent POM, BOM, starters, catálogo de dependencias, plugins y demás restricciones corporativas están pendientes de confirmación. No inventarlos ni tratarlos como parte del target confirmado.
- Si la aplicación ya utiliza Java 21, no generar un cambio de versión artificial.
- Si ya utiliza una versión superior a Java 21 o existe una restricción autoritativa en conflicto, documentar el conflicto y solicitar una decisión; nunca degradar silenciosamente.
- Todo cambio deliberado del objetivo debe sincronizarse entre el agente, el contexto, las skills, el reviewer y el README.

## Evidencia de versiones

Distinguir source/target/release del compilador, JDK de toolchain del build, JDK local de build, JDK de pruebas/runtime y JDK de despliegue. Nunca inferir el runtime de producción únicamente a partir de declaraciones del código fuente.

## Análisis requerido

Inspeccionar declaraciones Java, toolchains, wrappers y plugins de Maven/Gradle, parent POM, BOM, dependencias directas/transitivas, starters, frameworks, servidores de aplicaciones, descriptores de despliegue, APIs JDBC/JMS/de proveedores y pruebas. Comparar el stack observado con Java 21 LTS + Spring Boot 4.1.0. Identificar las convenciones corporativas confirmadas y mantener explícitas las que sigan pendientes.

Para Spring Boot 4.1.0, evaluar según evidencia del repositorio la compatibilidad de Spring Framework, Spring Security, Spring Data, APIs Jakarta, contenedor servlet, bibliotecas de terceros y plugins. No convertir una posible incompatibilidad en un hecho sin verificarla.

## Política de compatibilidad y dependencias

- Determinar primero si los plugins, frameworks y dependencias existentes soportan Java 21.
- No actualizar únicamente porque exista una release más reciente.
- Actualizar solo ante incompatibilidad demostrada con Java 21 o por un requisito sustentado de seguridad, ciclo de vida o negocio.
- Seleccionar el cambio de versión compatible más pequeño; evitar migraciones mayores no relacionadas.
- Verificar versiones, releases de Java soportadas, notas de versión y avisos de fuentes autorizadas cuando estén disponibles; declarar las brechas de evidencia.
- Mantener la remediación de vulnerabilidades separada de la actualización por vigencia de dependencias, salvo aprobación.

## Preservación del comportamiento

Preservar interfaces públicas, serialización, transacciones, seguridad, manejo de errores, contratos API y lógica de negocio, salvo que se apruebe explícitamente su modificación. Un punto de extensión para facilitar pruebas es una decisión de diseño independiente y no justifica migrar una biblioteca. Agregar pruebas de regresión para el comportamiento afectado; la cantidad de pruebas no equivale a calidad de cobertura.

## Registro de decisiones

Para cada migración propuesta de plugin, dependencia, framework o código fuente, registrar versiones actual/propuesta, necesidad, evidencia, alternativas (incluida conservar la versión actual), riesgos de API/comportamiento, validación de regresión y clasificación como requerido/opcional/fuera de alcance.

## Compatibilidad de build y runtime Java

El objetivo del compilador Java y el JDK que ejecuta el build son aspectos diferentes y deben validarse por separado.

Para una modernización a Java 21:

- Configurar Maven con `maven.compiler.release=21`.
- Utilizar JDK 21 como runtime estándar de build y pruebas.
- Verificar el JDK efectivo mediante `mvn -version`.
- No inferir el JDK de ejecución de Maven a partir de `java -version`.
- Un JDK más reciente puede compilar código con objetivo Java 21 mediante `--release 21`, pero esto no sustituye la validación sobre el JDK objetivo.

La validación del build debe distinguir:

1. Objetivo del compilador: Java 21.
2. JDK de ejecución de Maven: JDK 21.
3. JDK de ejecución de pruebas: JDK 21.
4. Runtime de despliegue: Java 21, confirmado de forma independiente.