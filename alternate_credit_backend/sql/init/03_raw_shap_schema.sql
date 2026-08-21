-- ============================================================
-- 03_raw_shap_schema.sql
-- Tables in the RAW_SHAP_VALUES database for storing per-feature
-- SHAP impacts emitted by the explainability service.
-- ============================================================

USE `RAW_SHAP_VALUES`;

CREATE TABLE IF NOT EXISTS `individual_raw_shap_values` (
    `id`             BIGINT AUTO_INCREMENT PRIMARY KEY,
    `application_id` VARCHAR(64) NOT NULL,
    `feature_name`   VARCHAR(255) NOT NULL,
    `impact`         DOUBLE NOT NULL,
    `created_at`     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    INDEX `idx_individual_shap_app` (`application_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `msme_raw_shap_values` (
    `id`             BIGINT AUTO_INCREMENT PRIMARY KEY,
    `application_id` VARCHAR(64) NOT NULL,
    `feature_name`   VARCHAR(255) NOT NULL,
    `impact`         DOUBLE NOT NULL,
    `created_at`     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    INDEX `idx_msme_shap_app` (`application_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
