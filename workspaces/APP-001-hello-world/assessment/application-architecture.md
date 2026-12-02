# As-Is Application Architecture

## Scope and Baseline

This document describes the repository architecture of **APP-001-java-hello-world-with-maven** from the available source and assessment evidence.

- Repository branch: `master`
- Baseline commit: `a41746f4c11cea2ed787e21e64876e579d2ae877`
- Repository location: `workspaces/APP-001-java-hello-world-with-maven/source`
- Evidence date: 2026-12-01
- Scope: Maven descriptor, README, main and test source, discovery inventory, and just-produced application assessment.
- Analysis mode: read-only repository inspection; no source execution, build, test, dependency resolution, network access, database access, or server access.
- Generated `source/target/` content was excluded.

## As-Is Architecture Summary

The repository is a **single Maven project that produces a JAR** and contains a Java console entrypoint.

Confirmed repository components:

1. Maven build and packaging configuration.
2. `App`: console-oriented Java component that reads GitHub user names, calls the GitHub Users API, parses JSON, and writes formatted JSON to standard output.
3. `AppTest`: JUnit 4-style test that verifies construction of a GitHub user URL.
4. Direct compile dependencies: Unirest Java and org.json.
5. Direct test dependency: JUnit.
6. Build plugin: Exec Maven Plugin with `App` as the main class and fixed default arguments.

No source-evidenced application framework, application server, database, persistence layer, messaging subsystem, authentication implementation, or deployment descriptor was found.

## Component Catalogue

| Component | Responsibility | Boundary and relationship | Evidence |
|---|---|---|---|
| Maven project `maigolab_hello` | Builds the Java project and declares JAR packaging. | Repository/build boundary. The POM is the only application configuration found. | `source/pom.xml` lines 1-58 |
| `info.maigo.lab.hello.App` | Console entrypoint. Iterates command-line arguments, constructs a GitHub URL, performs an HTTP GET, parses the response as JSON, and prints it. | Application component. Calls Unirest and org.json; sends outbound HTTP to GitHub. | `source/src/main/java/info/maigo/lab/hello/App.java` lines 8-31 |
| `info.maigo.lab.hello.AppTest` | JUnit test for URL construction. | Test boundary. Instantiates `App` and asserts the expected URL. | `source/src/test/java/info/maigo/lab/hello/AppTest.java` lines 1-23 |
| Unirest Java 1.4.9 | Provides the HTTP client used to issue a JSON GET. | External library dependency at the HTTP boundary. Version is declared, not resolved. | `source/pom.xml` lines 31-36; `source/src/main/java/.../App.java` line 28 |
| org.json 20170516 | Provides `JSONObject` construction and formatted JSON output. | External library dependency at the JSON-processing boundary. Version is declared, not resolved. | `source/pom.xml` lines 38-43; `App.java` lines 3, 12, 29 |
| JUnit 4.13.1 | Supplies test APIs for the URL test. | Test-only dependency. | `source/pom.xml` lines 46-50; `source/src/test/java/.../AppTest.java` |
| Exec Maven Plugin 1.6.0 | Configures the Maven run entrypoint to invoke `App` with `niwasawa` and `maigolab`. | Build-tool relationship. Version is declared, not resolved. | `source/pom.xml` lines 14-27 |

## Source-Supported Relationships

The following relationships are directly supported by source:

```text
Command line arguments
        |
        v
App.main(String[])
        |
        +--> App(name)
        |       |
        |       +--> getUserInfoURL() --> https://api.github.com/users/{name}
        |
        +--> getUserInfoJSON()
                |
                +--> Unirest GET --> GitHub Users API
                +--> HttpResponse<JsonNode>
                +--> response body text

Response text --> JSONObject --> pretty-printed text --> standard output

AppTest --> constructs App and verifies getUserInfoURL()
```

The diagram is limited to repository-code relationships and does not represent deployed process topology.

## Execution Flow

1. Maven Exec Plugin invokes `info.maigo.lab.hello.App` as the configured main class. It supplies `niwasawa` and `maigolab` as default plugin arguments.
2. `App.main` iterates each command-line argument.
3. For each name, it prints `name: {name}`.
4. It creates an `App` instance and calls `getUserInfoJSON()`.
5. `getUserInfoURL()` combines the hard-coded HTTPS API root with the supplied name.
6. `Unirest.get(url).asJson()` issues a JSON HTTP GET.
7. The response body is converted to text, parsed by `org.json.JSONObject`, formatted with indentation, and printed to standard output.

This flow is source-supported. Whether the Maven execution or HTTP request succeeds at runtime is not established because application execution and network access were not performed.

## Integration and Dependency View

### Outbound HTTP integration

| Attribute | Finding | Status |
|---|---|---|
| Remote system | GitHub Users API | Confirmed by hard-coded source URL |
| Direction | Outbound | Confirmed |
| Protocol | HTTPS | Confirmed |
| Technology | Unirest Java HTTP GET plus org.json/JsonNode processing | Confirmed |
| Target | `https://api.github.com/users/{name}` | Confirmed |
| Authentication | No source-evidenced credentials or token handling | Confirmed absence from inspected source |
| Timeout/retry policy | None source-evidenced | Not found |
| Runtime reachability and API behavior | Unknown | No network call performed |
| Proxy/TLS/firewall requirements | Unknown | No runtime or deployment configuration supplied |
| API rate-limit or policy behavior | Unknown | No external documentation or runtime evidence supplied |

### Direct build dependencies

| Dependency | Declared version | Scope | Source relationship |
|---|---|---|---|
| `com.mashape.unirest:unirest-java` | 1.4.9 | Compile/default | Used directly in `App.java` |
| `org.json:json` | 20170516 | Compile/default | Used directly in `App.java` |
| `junit:junit` | 4.13.1 | Test | Used by `AppTest.java` |
| `org.codehaus.mojo:exec-maven-plugin` | 1.6.0 | Build | Configures main class and arguments |

Resolved artifact versions, effective POM values, and the transitive dependency graph are unknown. No Maven wrapper or dependency lockfile was found.

## Persistence and Database View

No persistence boundary is evidenced:

- No JDBC driver or datasource configuration.
- No JPA, Hibernate, or other ORM framework.
- No SQL or PL/SQL assets.
- No migration tooling or schema definitions.
- No repository/DAO classes.
- No transaction boundary.
- No runtime database configuration.

The lack of database evidence is confirmed by the inspected repository. The existence of an externally managed database that is not represented in this repository is unknown.

## Application Type and Packaging

- Application type: Java console application.
- Build tool: Apache Maven.
- Packaging: JAR, declared in `pom.xml`.
- Compiler target: Java 11 declared by Maven properties.
- Test framework: JUnit 4.13.1 declaration with JUnit 3/4 compatibility-style APIs.
- Framework type: no application framework evidenced.
- Application server: none evidenced.
- Deployment descriptors: none found.

Java 11 is a declared source/target setting, not proof of an installed JDK or deployed runtime. Maven JAR packaging is source-supported, but no packaged JAR or artifact execution was verified.

## Runtime and Deployment Unknowns

The repository does not establish deployed/runtime topology. The following remain unknown:

- Installed, build, and deployed JDK/Maven versions.
- Effective POM and resolved dependencies.
- Whether/how a JAR is launched in local or production environments.
- Host OS or compute model.
- Process supervision, scheduling, or service integration.
- WebLogic applicability or deployment artifacts.
- OCI deployment model or target platform.
- Containers, Kubernetes, or cloud services: none evidenced and no such runtime should be inferred.
- DNS, outbound network, proxy, certificate trust, firewall, or GitHub egress requirements.
- GitHub API authentication, quota, response, and error behavior.
- Logging, metrics, health, monitoring, and alerting.
- Production configuration or environment variables.
- Database availability or external persistence.

## Constraints and Risks

### Source-supported constraints

- The application is single-module and has only one main source class plus one test class.
- Execution is configured through the Exec Maven Plugin.
- The GitHub API URL is hard-coded to HTTPS.
- HTTP and JSON behavior is implemented directly in the console component.
- Test source coverage is limited to URL construction.

### Inferred limitations

- **Medium confidence inference:** absence of timeout/retry handling in source may allow an external call to affect process behavior while waiting or failing. This is not a confirmed runtime fault.
- **Medium confidence inference:** the thin console/JAR shape may operate outside an application server, but the actual host is unknown and must not be assumed.

### Unknown operational risks

- Dependency resolution and runtime compatibility.
- API availability, limits, and authentication requirements.
- Network egress and TLS trust.
- Deployment and launch behavior.

## Repository Evidence

Primary evidence paths:

- `source/pom.xml`
- `source/README.md`
- `source/src/main/java/info/maigo/lab/hello/App.java`
- `source/src/test/java/info/maigo/lab/hello/AppTest.java`
- `assessment/application-inventory.json`
- `assessment/application-assessment.md`

Assessment evidence references include inventory entries EV-001 through EV-013 and assessment references E-001 through E-011. In particular:

- POM, Maven, JAR, Java 11, dependencies, and plugin: `source/pom.xml`
- Maven commands: `source/README.md`
- Main execution and GitHub HTTP/JSON flow: `source/src/main/java/info/maigo/lab/hello/App.java`
- URL test: `source/src/test/java/info/maigo/lab/hello/AppTest.java`
- Baseline and source inventory: `assessment/application-inventory.json`
- Consolidated current-state findings and limitations: `assessment/application-assessment.md`

## Status

This is repository-level as-is architecture documentation. It does not represent a deployed topology and does not propose or authorize a target architecture, runtime replacement, container model, cloud deployment, database change, or application-server change.
