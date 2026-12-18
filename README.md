# On-Class — Ecosistema de Microservicios Reactivos (Reto Pragma)

Repositorio orquestador de la plataforma **On-Class**, implementada con **Java 17**, **Spring Boot 3 (WebFlux)**, **R2DBC (MySQL 8)**, **Reactive MongoDB**, **Flyway**, **OpenAPI 3 / Swagger UI** y **Arquitectura Hexagonal (Puertos y Adaptadores)**.

---

## Arquitectura General

Cada microservicio vive en su propio repositorio independiente enlazado como **Git Submodule** y se comunica de forma reactiva mediante `WebClient` (incluyendo sincronización asíncrona hacia MongoDB para reportes):

```mermaid
flowchart LR
    Client["Cliente / Swagger UI\n(Header: X-User-Name)"] --> Tech["ms-challenge-technology\n:8081 (MySQL)"]
    Client --> Cap["ms-challenge-capability\n:8082 (MySQL)"]
    Client --> Boot["ms-challenge-bootcamp\n:8083 (MySQL)"]
    Client --> Per["ms-challenge-person\n:8084 (MySQL)"]
    Client --> Rep["ms-challenge-report\n:8085 (MongoDB)"]

    Cap -->|WebClient| Tech
    Boot -->|WebClient| Cap
    Boot -.->|Asíncrono| Rep
    Per -->|WebClient| Boot
    Per -.->|Asíncrono| Rep
    Tech & Cap & Boot & Rep -.->|Validación de rol| Per
```

### Microservicios y Puertos

| Microservicio | Responsabilidad (HUs) | Puerto | Base de Datos | Swagger UI |
| :--- | :--- | :---: | :--- | :--- |
| `ms-challenge-technology` | Gestión de tecnologías y asociación a capacidades (HU 1) | `8081` | `db_technology` (MySQL) | http://localhost:8081/swagger-ui.html |
| `ms-challenge-capability` | Gestión y listado paginado de capacidades (HU 2, HU 3) | `8082` | `db_capability` (MySQL) | http://localhost:8082/swagger-ui.html |
| `ms-challenge-bootcamp` | Gestión, listado paginado y eliminación en cascada de bootcamps (HU 4, HU 5, HU 6) | `8083` | `db_bootcamp` (MySQL) | http://localhost:8083/swagger-ui.html |
| `ms-challenge-person` | Gestión de personas, roles (`ADMIN`/`USER`) e inscripciones a bootcamps (HU 7) | `8084` | `db_person` (MySQL) | http://localhost:8084/swagger-ui.html |
| `ms-challenge-report` | Reportes analíticos y bootcamp más popular (HU 8, HU 9) | `8085` | `db_report` (MongoDB) | http://localhost:8085/swagger-ui.html |

### Estructura Interna (Arquitectura Hexagonal)

Todos los microservicios siguen la misma separación de capas:
* `domain/model`: modelos de negocio puros (sin dependencias de framework).
* `domain/api`: puertos de entrada (*Driving Ports*, implementados por `domain/usecase`).
* `domain/spi`: puertos de salida (*Driven Ports*, implementados por `infrastructure/adapters`).
* `domain/usecase`: lógica y reglas de negocio reactivas.
* `infrastructure/entrypoints`: `RouterRest`, `Handler`, `DTO`, `Mapper` y `RoleAuthWebFilter`.
* `infrastructure/adapters`: adaptadores de persistencia (R2DBC / Reactive Mongo) y clientes externos (`WebClient`).
* `application/config`: configuración de beans (`UseCasesConfig`, `OpenApiConfig`, `FlywayConfig`, `WebClientConfig`).

---

## Autenticación y Control de Roles (`X-User-Name`)

Cada microservicio incluye un `RoleAuthWebFilter` reactivo que valida el header HTTP **`X-User-Name`** contra `ms-challenge-person`:

* **Usuario administrador inicial (seed en migración `V4`):**
  * `name`: **`admin`** (`email`: `admin@pragma.com`, rol: `ADMIN`).
* **Registro de nuevos usuarios:** `POST /api/v1/persons` es público y asigna automáticamente el rol **`USER`**.
* **Uso en Swagger UI:** todos los microservicios cuentan con esquema de seguridad global. Haz clic en el botón **Authorize** en Swagger UI, ingresa `admin` (o el `name` de un usuario registrado) y todas las peticiones enviarán automáticamente el header `X-User-Name`.

### Matriz de Permisos

| Acción / Endpoint | `ADMIN` | `USER` | Público |
| :--- | :---: | :---: | :---: |
| `POST /api/v1/persons` (registrar persona) | Sí | Sí | Sí |
| `GET /api/v1/bootcamps` y `GET /api/v1/bootcamps/{id}` | Sí | Sí | No |
| `POST /api/v1/persons/{personId}/enrollments` (inscribirse) | Sí | Solo propio | No |
| `GET /api/v1/persons/{personId}/enrollments` (ver inscripciones) | Cualquiera | Solo propio | No |
| `GET /api/v1/persons` (listar personas) | Sí | No (`403`) | No |
| `GET/POST/DELETE` en tecnologías, capacidades, bootcamps y reportes | Sí | No (`403`) | No |

---

## Inicio Rápido con Docker Compose

### Prerrequisitos
* Docker y Docker Compose
* Git (con soporte de submódulos)
* Java 17 (opcional, solo para ejecutar tests localmente con Gradle)

### Pasos

```bash
# 1. Clonar el repositorio orquestador junto con los 5 microservicios
git clone --recurse-submodules https://github.com/StephanoAH/reactive-challenge-orchestrator.git
cd reactive-challenge-orchestrator

# 2. Copiar variables de entorno
cp .env.example .env

# 3. Levantar bases de datos (MySQL 8 + MongoDB 7) y los 5 microservicios
docker compose up -d --build
```

> **Nota sobre Bases de Datos:**
> * **MySQL 8** aloja las 4 bases de datos aisladas (`db_technology`, `db_capability`, `db_bootcamp`, `db_person`) con `dba_admin` para migraciones Flyway (perfil `dev`) y usuarios `svc_*` con permisos estrictamente DML en su propia BD.
> * **MongoDB 7** aloja `db_report` con migraciones automáticas de índices al iniciar `ms-challenge-report`.
> * Cada microservicio también cuenta con su propio archivo `.env.example` para ejecución independiente.

---

## Principales Endpoints

* **Tecnologías (`:8081`)**
  * `POST /api/v1/technologies` — Registrar tecnología (nombre máx. 50, descripción máx. 90, único).
  * `GET /api/v1/technologies` — Listar todas las tecnologías (opcionalmente filtradas por `?ids=1,2`).
* **Capacidades (`:8082`)**
  * `POST /api/v1/capabilities` — Registrar capacidad (entre 3 y 20 tecnologías sin repetir).
  * `GET /api/v1/capabilities?page=0&size=10&sortBy=name&sortDirection=asc` — Listar capacidades paginadas y ordenadas (`name` o `technologyCount`).
* **Bootcamps (`:8083`)**
  * `POST /api/v1/bootcamps` — Registrar bootcamp (1 a 4 capacidades) y disparar reporte asíncrono.
  * `GET /api/v1/bootcamps?page=0&size=10&sortBy=name&sortDirection=asc` — Listar bootcamps paginados (`name` o `capabilityCount`).
  * `DELETE /api/v1/bootcamps/{id}` — Eliminar bootcamp y limpiar capacidades/tecnologías huérfanas + reporte.
* **Personas (`:8084`)**
  * `POST /api/v1/persons` — Registrar persona (público, rol `USER` por defecto).
  * `GET /api/v1/persons` — Listar todas las personas registradas (`ADMIN`).
  * `POST /api/v1/persons/{personId}/enrollments` — Inscribir persona en bootcamps (máx. 5 simultáneos, sin cruce de fechas).
  * `GET /api/v1/persons/{personId}/enrollments` — Consultar bootcamps en los que está inscrita la persona.
* **Reportes (`:8085`)**
  * `GET /api/v1/reports/bootcamps/most-popular` — Consultar el bootcamp con mayor cantidad de personas inscritas.

Los contratos OpenAPI completos se encuentran en [`contracts/`](contracts/).

---

## Ejecución de Pruebas

Para ejecutar la suite de pruebas unitarias y E2E en cualquier microservicio:

```bash
cd ms-challenge-person
./gradlew test
```

*(En Windows PowerShell: `.\gradlew.bat test`)*

---

## Flujo de Trabajo (Gitflow)

Cada repositorio mantiene las ramas `main`, `develop` y ramas por historia de usuario o refactorización (`feature/hu-*`, `refactor`). Para sincronizar los submódulos desde el repositorio orquestador:

```bash
git submodule update --remote
git add <microservicio>
git commit -m "chore: actualizar submodulo <microservicio>"
```
