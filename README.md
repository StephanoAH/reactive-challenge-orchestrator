# On-Class — Reactive Challenge Orchestrator

Repositorio orquestador del ecosistema de microservicios reactivos **On-Class** (Java 17, Gradle, Spring WebFlux, R2DBC MySQL, Reactive MongoDB, Arquitectura Hexagonal).

## Arquitectura y Repositorios

Cada microservicio vive en su propio repositorio independiente enlazado como **Git Submodule**:

| Microservicio | Paquete Base | Puerto | Base de Datos | Usuario Runtime |
| :--- | :--- | :---: | :--- | :--- |
| `ms-challenge-technology` | `com.pragma.technology` | `8081` | `db_technology` (MySQL) | `svc_technology` |
| `ms-challenge-capability` | `com.pragma.capability` | `8082` | `db_capability` (MySQL) | `svc_capability` |
| `ms-challenge-bootcamp` | `com.pragma.bootcamp` | `8083` | `db_bootcamp` (MySQL) | `svc_bootcamp` |
| `ms-challenge-person` | `com.pragma.person` | `8084` | `db_person` (MySQL) | `svc_person` |
| `ms-challenge-report` | `com.pragma.report` | `8085` | `db_report` (MongoDB) | `svc_report` |

- **Contenedor único MySQL 8**: aloja las 4 BDs aisladas con usuario `dba_admin` (administración y migraciones Flyway en perfil `dev`) y usuarios `svc_*` con permisos estrictamente DML (`SELECT, INSERT, UPDATE, DELETE`) solo en su propia BD.
- **Contratos OpenAPI 3.0.3**: disponibles en [`contracts/`](contracts/).
- **Bootstrap de BDs y permisos**: disponible en [`database/`](database/).

## Clonado e Inicio Rápido

```bash
# 1. Clonar el orquestador junto con los 5 microservicios
git clone --recurse-submodules https://github.com/StephanoAH/reactive-challenge-orchestrator.git
cd reactive-challenge-orchestrator

# 2. Configurar variables de entorno locales
cp .env.example .env

# 3. Levantar bases de datos y microservicios activos (HU 1, HU 2, HU 3)
docker compose up -d --build

# (Opcional) Activar todos los microservicios para generar todas las BDs en perfil dev
docker compose --profile all up -d --build
```

## Documentación OpenAPI (Swagger UI)
- Tecnologías: http://localhost:8081/swagger-ui.html
- Capacidades: http://localhost:8082/swagger-ui.html
- Bootcamps: http://localhost:8083/swagger-ui.html
- Personas: http://localhost:8084/swagger-ui.html
- Reportes: http://localhost:8085/swagger-ui.html

## Flujo de Trabajo (Gitflow)
Cada repositorio mantiene las ramas `main`, `develop` y ramas `feature/hu-*` por historia de usuario. Al integrar una nueva HU en un microservicio, actualizar el puntero del submódulo desde este repositorio:

```bash
git submodule update --remote
git add <microservicio>
git commit -m "chore: actualizar submodulo <microservicio>"
```
