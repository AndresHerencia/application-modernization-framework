# Estándares de modernización Java

## Baseline y perfiles tecnológicos AT&T

- Java 21 LTS es el baseline común.
- WebLogic 15.1.1 + Java 21 + Spring Boot 3.5.x es el perfil objetivo principal cuando AT&T apruebe ese runtime.
- WebLogic 14.1.2 + Java 21 + Spring Boot 2.7.x es el perfil de compatibilidad/transición cuando AT&T mantenga ese runtime. Spring Boot 2.7.x debe tratarse como línea legacy/transicional.
- AMF no selecciona ni cambia la versión de WebLogic. Si el runtime aprobado no está documentado o hay conflicto entre fuentes, solicitar confirmación antes de elegir Spring Boot.
- No inferir que WebLogic 14.1.2 requiere Java 17: el baseline acordado es Java 21 para ambos perfiles.
- La matriz define perfiles objetivo del portfolio, no certificación del proveedor. Verificar las versiones y parches exactos, JDK, APIs Servlet/Jakarta/Java EE, empaquetado y dependencias antes de declarar compatibilidad.
- El parent POM, BOM, starters, catálogo de dependencias, plugins y demás restricciones corporativas siguen pendientes de confirmación.
- Si la aplicación ya utiliza Java 21, no generar un cambio de versión artificial. Si utiliza una versión superior o existe una restricción autoritativa en conflicto, documentar y solicitar decisión; nunca degradar silenciosamente.
- Sincronizar cualquier cambio deliberado del perfil entre agente, contexto, skills, reviewer e instrucciones.

## Evidencia de versiones

Distinguir source/target/release del compilador, JDK de toolchain del build, JDK local de build, JDK de pruebas/runtime y JDK de despliegue. Nunca inferir el runtime de producción únicamente a partir de declaraciones del código fuente.

## Análisis requerido

Inspeccionar declaraciones Java, toolchains, wrappers y plugins de Maven/Gradle, parent POM, BOM, dependencias directas/transitivas, starters, frameworks, servidores de aplicaciones, descriptores de despliegue, APIs JDBC/JMS/de proveedores y pruebas. Comparar el stack observado con el perfil WebLogic/Java/Spring Boot aprobado. Identificar las convenciones corporativas confirmadas y mantener explícitas las que sigan pendientes.

Para la versión Spring Boot del perfil aprobado, evaluar según evidencia del repositorio la compatibilidad de Spring Framework, Spring Security, Spring Data, APIs Jakarta, contenedor servlet, bibliotecas de terceros y plugins. No convertir una posible incompatibilidad en un hecho sin verificarla.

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