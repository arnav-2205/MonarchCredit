-- ============================================================
-- 01_create_databases.sql
-- Creates the three logical databases used by MonarchCredit:
--   - auditdb            : ML pipeline / manager-review tables
--   - RAW_SHAP_VALUES    : per-feature SHAP impacts per application
--   - credit_auth_db     : SQLAlchemy auth (users)
-- ============================================================

CREATE DATABASE IF NOT EXISTS `auditdb`
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

CREATE DATABASE IF NOT EXISTS `RAW_SHAP_VALUES`
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

CREATE DATABASE IF NOT EXISTS `credit_auth_db`
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

-- Make sure root@% can use them all
GRANT ALL PRIVILEGES ON `auditdb`.*         TO 'root'@'%';
GRANT ALL PRIVILEGES ON `RAW_SHAP_VALUES`.* TO 'root'@'%';
GRANT ALL PRIVILEGES ON `credit_auth_db`.*  TO 'root'@'%';
FLUSH PRIVILEGES;
