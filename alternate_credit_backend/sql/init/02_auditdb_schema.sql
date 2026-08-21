-- ============================================================
-- 02_auditdb_schema.sql
-- Tables consumed/written by the FastAPI backend + Kafka services
--   - msme_manager_review_data       (MSME pipeline review row)
--   - individual_manager_review_data (Individual pipeline review row)
--   - msme_final_decision            (Shared final decision table for both
--                                     MSME + Individual via application_type)
-- ============================================================

USE `auditdb`;

-- ------------------------------------------------------------
-- MSME pipeline manager review row
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `msme_manager_review_data` (
    `id`                       BIGINT AUTO_INCREMENT PRIMARY KEY,
    `application_id`           VARCHAR(64)  NOT NULL UNIQUE,

    `company_name`             VARCHAR(255),
    `applicant_name`           VARCHAR(255),
    `entity_type`              VARCHAR(100),
    `registration_number`      VARCHAR(100),
    `sector_id`                INT,
    `loan_ask`                 DECIMAL(18, 2),

    `risk_score`               DECIMAL(10, 6),
    `risk_band`                VARCHAR(32),
    `decision`                 VARCHAR(32),
    `suggested_principal`      DECIMAL(18, 2),
    `suggested_interest_rate`  DECIMAL(8, 4),

    `shap_plot_base64`         LONGTEXT,
    `manager_pdf_blob`         LONGBLOB,
    `manager_pdf_filename`     VARCHAR(255),

    `status`                   VARCHAR(32) NOT NULL DEFAULT 'pending',

    `created_at`               TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`               TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                   ON UPDATE CURRENT_TIMESTAMP,

    INDEX `idx_msme_status`     (`status`),
    INDEX `idx_msme_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ------------------------------------------------------------
-- Individual pipeline manager review row
-- (Wide table: stores ingestion + scoring + explainability + manager PDF)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `individual_manager_review_data` (
    `id`                              BIGINT AUTO_INCREMENT PRIMARY KEY,
    `application_id`                  VARCHAR(64) NOT NULL UNIQUE,

    -- Personal
    `full_name`                       VARCHAR(255),
    `first_name`                      VARCHAR(100),
    `middle_name`                     VARCHAR(100),
    `last_name`                       VARCHAR(100),
    `gender`                          VARCHAR(20),
    `date_of_birth`                   VARCHAR(32),
    `age_years`                       INT,
    `marital_status`                  VARCHAR(50),
    `education_qualification`         VARCHAR(100),
    `nationality`                     VARCHAR(100),
    `pan_number`                      VARCHAR(32),
    `aadhaar_last4`                   VARCHAR(8),
    `government_id_type`              VARCHAR(50),
    `government_id_number`            VARCHAR(100),
    `id_document_age_years`           DECIMAL(8, 2),

    -- Family
    `family_members_count`            INT,
    `children_count`                  INT,
    `dependents_count`                INT,
    `spouse_name`                     VARCHAR(255),

    -- Contact
    `email`                           VARCHAR(255),
    `phone`                           VARCHAR(32),
    `alternate_phone`                 VARCHAR(32),

    -- Employment
    `employment_status`               VARCHAR(50),
    `occupation_type`                 VARCHAR(100),
    `employer_name`                   VARCHAR(255),
    `work_experience_years_total`     DECIMAL(6, 2),
    `employment_years_current_job`    DECIMAL(6, 2),
    `monthly_income`                  DECIMAL(18, 2),
    `annual_income_total`             DECIMAL(18, 2),
    `has_employment_phone`            TINYINT(1) DEFAULT 0,

    -- Assets
    `owns_car`                        TINYINT(1) DEFAULT 0,
    `owns_property`                   TINYINT(1) DEFAULT 0,

    -- Phone/contact flags
    `has_personal_phone`              TINYINT(1) DEFAULT 0,
    `has_mobile`                      TINYINT(1) DEFAULT 0,
    `mobile_contactable`              TINYINT(1) DEFAULT 0,
    `has_email`                       TINYINT(1) DEFAULT 0,
    `months_since_last_phone_change`  DECIMAL(8, 2),

    -- Address
    `current_address_line_1`          VARCHAR(255),
    `current_address_line_2`          VARCHAR(255),
    `city`                            VARCHAR(100),
    `state`                           VARCHAR(100),
    `postal_code`                     VARCHAR(20),
    `country`                         VARCHAR(100),
    `years_at_current_address`        DECIMAL(6, 2),
    `region_rating_client`            INT,
    `city_rating_differs_from_region` TINYINT(1) DEFAULT 0,
    `registered_city_not_live_city`   TINYINT(1) DEFAULT 0,
    `registered_city_not_work_city`   TINYINT(1) DEFAULT 0,
    `live_city_not_work_city`         TINYINT(1) DEFAULT 0,

    -- Loan
    `loan_purpose`                    VARCHAR(150),
    `loan_ask`                        DECIMAL(18, 2),
    `goods_price`                     DECIMAL(18, 2),
    `loan_tenure_months`              INT,

    -- Documents
    `total_documents_submitted`       INT,

    -- Scoring + explainability output
    `risk_score`                      DECIMAL(10, 6),
    `risk_band`                       VARCHAR(32),
    `decision`                        VARCHAR(32),
    `suggested_principal`             DECIMAL(18, 2),
    `suggested_interest_rate`         DECIMAL(8, 4),
    `shap_plot_base64`                LONGTEXT,
    `manager_pdf_blob`                LONGBLOB,
    `manager_pdf_filename`            VARCHAR(255),

    `status`                          VARCHAR(32) NOT NULL DEFAULT 'pending',

    `created_at`                      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`                      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                          ON UPDATE CURRENT_TIMESTAMP,

    INDEX `idx_individual_status`     (`status`),
    INDEX `idx_individual_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ------------------------------------------------------------
-- Shared final-decision table (used by BOTH MSME and Individual)
-- The application_type column distinguishes the two pipelines.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `msme_final_decision` (
    `id`                            BIGINT AUTO_INCREMENT PRIMARY KEY,

    `application_id`                VARCHAR(64) NOT NULL,
    `application_type`              VARCHAR(20) NOT NULL DEFAULT 'msme',

    -- Model side
    `model_decision`                VARCHAR(32),
    `model_risk_score`              DECIMAL(10, 6),
    `model_suggested_principal`     DECIMAL(18, 2),
    `model_suggested_interest_rate` DECIMAL(8, 4),
    `model_approved_tenure`         INT,

    -- Manager side
    `manager_decision`              VARCHAR(32) NOT NULL,
    `final_principal`               DECIMAL(18, 2),
    `final_interest_rate`           DECIMAL(8, 4),
    `final_tenure`                  INT,
    `manager_notes`                 TEXT,
    `override_flag`                 TINYINT(1) NOT NULL DEFAULT 0,
    `manager_id`                    VARCHAR(100),

    -- Customer-facing PDF (generated AFTER manager decision)
    `customer_pdf_blob`             LONGBLOB,
    `customer_pdf_filename`         VARCHAR(255),

    `created_at`                    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`                    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                        ON UPDATE CURRENT_TIMESTAMP,

    UNIQUE KEY `uq_app_type` (`application_id`, `application_type`),
    INDEX `idx_final_app_id`   (`application_id`),
    INDEX `idx_final_app_type` (`application_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
