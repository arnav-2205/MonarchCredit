-- ============================================================
-- 04_credit_auth_schema.sql
-- Tables for the SQLAlchemy auth system used by /auth/* routes.
-- The User model in app/models/user_models.py also calls
-- Base.metadata.create_all() at startup, but we materialize the
-- schema here so the DB is ready before the backend boots.
-- ============================================================

USE `credit_auth_db`;

CREATE TABLE IF NOT EXISTS `users` (
    `id`              BIGINT AUTO_INCREMENT PRIMARY KEY,
    `public_user_id`  VARCHAR(64)  NOT NULL UNIQUE,
    `name`            VARCHAR(150) NOT NULL,
    `email`           VARCHAR(255) NOT NULL UNIQUE,
    `phone`           VARCHAR(32),
    `password_hash`   VARCHAR(255) NOT NULL,
    `role`            VARCHAR(32)  NOT NULL DEFAULT 'customer',
    `created_at`      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                          ON UPDATE CURRENT_TIMESTAMP,

    INDEX `idx_users_role` (`role`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
