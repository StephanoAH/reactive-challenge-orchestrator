-- ============================================================================
-- Reactive Challenge — MySQL Bootstrap Script
-- Executed once on initial container startup via /docker-entrypoint-initdb.d/
--
-- Architecture rules enforced here:
--   1. Single MySQL container hosting 4 strictly isolated databases (1 per MS).
--   2. One DBA user (`dba_admin`) with full privileges over all 4 databases
--      (also used by Flyway migrations in `dev` profile for DDL operations).
--   3. Four least-privilege service users (`svc_*`) granted ONLY DML
--      (SELECT, INSERT, UPDATE, DELETE) exclusively on their own database.
--      No DDL (CREATE/ALTER/DROP), no GRANT, no cross-database access.
-- ============================================================================

-- 1. Create isolated databases per microservice
CREATE DATABASE IF NOT EXISTS db_technology
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

CREATE DATABASE IF NOT EXISTS db_capability
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

CREATE DATABASE IF NOT EXISTS db_bootcamp
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

CREATE DATABASE IF NOT EXISTS db_person
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

-- 2. Create DBA user with full management access to all project databases
CREATE USER IF NOT EXISTS 'dba_admin'@'%' IDENTIFIED BY 'EkGc!ZW00593VRyo4Sf2G5!8zY58oIYLkgzu6SSDZNdvR53S36%YW';

GRANT ALL PRIVILEGES ON db_technology.* TO 'dba_admin'@'%' WITH GRANT OPTION;
GRANT ALL PRIVILEGES ON db_capability.* TO 'dba_admin'@'%' WITH GRANT OPTION;
GRANT ALL PRIVILEGES ON db_bootcamp.*   TO 'dba_admin'@'%' WITH GRANT OPTION;
GRANT ALL PRIVILEGES ON db_person.*     TO 'dba_admin'@'%' WITH GRANT OPTION;

-- 3. Create least-privilege runtime users (DML only on their own database)
CREATE USER IF NOT EXISTS 'svc_technology'@'%' IDENTIFIED BY 'C3Z1gIgT7WLwJFDg0D4KpjEZoHp844102uKyy04oInUs97VlT9';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_technology.* TO 'svc_technology'@'%';

CREATE USER IF NOT EXISTS 'svc_capability'@'%' IDENTIFIED BY 'W1m73J7a3cZmJgNfBq64Gb5HDcv8hOaT4K3mMSr2Jhc9Aq6w04';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_capability.* TO 'svc_capability'@'%';

CREATE USER IF NOT EXISTS 'svc_bootcamp'@'%' IDENTIFIED BY 'qH9yBPhxuRgkn1m1zX1f3QAcR54B1g60PD15OGn0xiw4iFJkmD';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_bootcamp.* TO 'svc_bootcamp'@'%';

CREATE USER IF NOT EXISTS 'svc_person'@'%' IDENTIFIED BY 'sB40SL4BTr7D2zd51dXIbUveTC9Ed0Y1QlM8c0zCBEz301qFlH';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_person.* TO 'svc_person'@'%';

FLUSH PRIVILEGES;
