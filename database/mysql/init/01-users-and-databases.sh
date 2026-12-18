#!/bin/bash
set -euo pipefail

# Inicialización automática de bases de datos aisladas y usuarios MySQL
# leyendo credenciales dinámicamente desde las variables de entorno (.env).

mysql -u root -p"${MYSQL_ROOT_PASSWORD}" <<-EOSQL
    CREATE DATABASE IF NOT EXISTS \`${TECH_DB_NAME}\`
        CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
    CREATE DATABASE IF NOT EXISTS \`${CAP_DB_NAME}\`
        CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
    CREATE DATABASE IF NOT EXISTS \`${BOOT_DB_NAME}\`
        CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
    CREATE DATABASE IF NOT EXISTS \`${PERSON_DB_NAME}\`
        CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

    -- Usuario DBA con privilegios completos sobre las bases de datos del proyecto
    CREATE USER IF NOT EXISTS '${DBA_USER}'@'%' IDENTIFIED BY '${DBA_PASSWORD}';
    GRANT ALL PRIVILEGES ON \`${TECH_DB_NAME}\`.* TO '${DBA_USER}'@'%' WITH GRANT OPTION;
    GRANT ALL PRIVILEGES ON \`${CAP_DB_NAME}\`.* TO '${DBA_USER}'@'%' WITH GRANT OPTION;
    GRANT ALL PRIVILEGES ON \`${BOOT_DB_NAME}\`.* TO '${DBA_USER}'@'%' WITH GRANT OPTION;
    GRANT ALL PRIVILEGES ON \`${PERSON_DB_NAME}\`.* TO '${DBA_USER}'@'%' WITH GRANT OPTION;

    -- Usuarios de aplicación con permisos estrictamente limitados a DML en su propia BD
    CREATE USER IF NOT EXISTS '${TECH_DB_USER}'@'%' IDENTIFIED BY '${TECH_DB_PASSWORD}';
    GRANT SELECT, INSERT, UPDATE, DELETE ON \`${TECH_DB_NAME}\`.* TO '${TECH_DB_USER}'@'%';

    CREATE USER IF NOT EXISTS '${CAP_DB_USER}'@'%' IDENTIFIED BY '${CAP_DB_PASSWORD}';
    GRANT SELECT, INSERT, UPDATE, DELETE ON \`${CAP_DB_NAME}\`.* TO '${CAP_DB_USER}'@'%';

    CREATE USER IF NOT EXISTS '${BOOT_DB_USER}'@'%' IDENTIFIED BY '${BOOT_DB_PASSWORD}';
    GRANT SELECT, INSERT, UPDATE, DELETE ON \`${BOOT_DB_NAME}\`.* TO '${BOOT_DB_USER}'@'%';

    CREATE USER IF NOT EXISTS '${PERSON_DB_USER}'@'%' IDENTIFIED BY '${PERSON_DB_PASSWORD}';
    GRANT SELECT, INSERT, UPDATE, DELETE ON \`${PERSON_DB_NAME}\`.* TO '${PERSON_DB_USER}'@'%';

    FLUSH PRIVILEGES;
EOSQL
