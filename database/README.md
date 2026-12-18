# Gestión de Bases de Datos y Migraciones Versionadas

Este proyecto implementa el principio **Database-per-Service** sobre un único contenedor MySQL 8 (para los 4 microservicios relacionales) y un contenedor MongoDB (para el microservicio de reportes).

## 1. Matriz de Seguridad y Permisos

### MySQL (`reactive-challenge-mysql`)
| Usuario | Base de Datos | Permisos | Uso |
| :--- | :--- | :--- | :--- |
| `dba_admin` | `db_technology`, `db_capability`, `db_bootcamp`, `db_person` | `ALL PRIVILEGES ... WITH GRANT OPTION` | Administración DBA y ejecución de migraciones Flyway (`dev`) |
| `svc_technology` | `db_technology` | `SELECT, INSERT, UPDATE, DELETE` | Runtime R2DBC de `ms-challenge-technology` |
| `svc_capability` | `db_capability` | `SELECT, INSERT, UPDATE, DELETE` | Runtime R2DBC de `ms-challenge-capability` |
| `svc_bootcamp` | `db_bootcamp` | `SELECT, INSERT, UPDATE, DELETE` | Runtime R2DBC de `ms-challenge-bootcamp` |
| `svc_person` | `db_person` | `SELECT, INSERT, UPDATE, DELETE` | Runtime R2DBC de `ms-challenge-person` |

### MongoDB (`reactive-challenge-mongodb`)
| Usuario | Base de Datos | Roles | Uso |
| :--- | :--- | :--- | :--- |
| `mongo_dba` | `admin` (cluster) | `root` | Administración DBA |
| `svc_report` | `db_report` | `readWrite`, `dbAdmin` (solo `db_report`) | Runtime Reactive MongoDB de `ms-challenge-report` |

## 2. Estrategia de Migraciones Versionadas por HU (Automáticas en `dev`)

Cada microservicio es dueño de sus scripts incrementales (`V1`, `V2`, `V3`...) para mantener trazabilidad de cada tabla, columna e índice agregado por historia de usuario:

- **Runtime (`spring.r2dbc.*`)**: usa exclusivamente el usuario limitado `svc_*` sin permisos DDL.
- **Migraciones (`spring.flyway.*`)**: deshabilitadas por defecto en `application.yaml` y habilitadas automáticamente en perfil `dev` (`application-dev.yaml`) usando `dba_admin`.

## 3. Índice de Migraciones por Microservicio y HU

### `ms-challenge-technology` (`db_technology`)
- `V1__hu1_create_technologies_table.sql` — HU 1: Catálogo de tecnologías (`name` máx. 50 único, `description` máx. 90).
- `V2__hu2_create_capability_technologies_table.sql` — HU 2: Relación capacidad-tecnología sin duplicados.
- `V3__hu3_hu6_add_capability_technologies_indexes.sql` — HU 3, HU 5 y HU 6: Índices para listados y limpieza de referencias huérfanas.

### `ms-challenge-capability` (`db_capability`)
- `V1__hu2_create_capabilities_table.sql` — HU 2: Catálogo de capacidades.
- `V2__hu4_create_capability_bootcamps_table.sql` — HU 4: Relación bootcamp-capacidad sin duplicados.
- `V3__hu5_hu6_add_capability_bootcamps_indexes.sql` — HU 5 y HU 6: Índices para listados y limpieza de referencias huérfanas.

### `ms-challenge-bootcamp` (`db_bootcamp`)
- `V1__create_bootcamps_table.sql` — Estructura base de bootcamps.
- `V2__hu4_add_launch_date_and_duration.sql` — HU 4: `ALTER TABLE` para agregar fecha de lanzamiento y duración positiva.
- `V3__hu7_add_launch_date_index.sql` — HU 7: Índice sobre fecha de lanzamiento para validar cruces de calendario.

### `ms-challenge-person` (`db_person`)
- `V1__create_persons_table.sql` — Estructura base de personas.
- `V2__hu7_create_bootcamp_persons_table.sql` — HU 7: Tabla de inscripciones con límite de duplicados e índice por persona.
- `V3__hu9_add_person_email_and_bootcamp_index.sql` — HU 9: `ALTER TABLE` para agregar correo electrónico único e índice por bootcamp.

### `ms-challenge-report` (`db_report` — MongoDB)
- `V1__hu8_create_bootcamp_reports_collection` — HU 8: Colección `bootcamp_reports` con validador de esquema e índice único por `bootcampId`.
- `V2__hu9_add_most_popular_bootcamp_index` — HU 9: Índice descendente por cantidad de inscritos (`enrolledPersonsCount`).
