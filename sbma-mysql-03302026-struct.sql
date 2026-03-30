-- ============================================================
-- MySQL 5.7 Migration of sbma (MS SQL Server → MySQL)
-- Generated: 2026-03-30
-- ============================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ============================================================
-- HELPER FUNCTION: split_string (replacement for STRING_SPLIT)
-- ============================================================
DROP FUNCTION IF EXISTS `split_string`;
DELIMITER $$
CREATE FUNCTION `split_string`(
    str LONGTEXT,
    delim VARCHAR(12),
    pos INT
)
RETURNS VARCHAR(255)
DETERMINISTIC
BEGIN
    RETURN REPLACE(
        SUBSTRING(SUBSTRING_INDEX(str, delim, pos),
            CHAR_LENGTH(SUBSTRING_INDEX(str, delim, pos - 1)) + 1),
        delim, '');
END$$
DELIMITER ;

-- ============================================================
-- STUB TABLES
-- ============================================================
-- (for tables referenced in procedures but not in main schema)

CREATE TABLE IF NOT EXISTS `supplier` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `supplier_name` VARCHAR(255) DEFAULT NULL,
  `contact_person` VARCHAR(255) DEFAULT NULL,
  `phone_number` VARCHAR(50) DEFAULT NULL,
  `email` VARCHAR(255) DEFAULT NULL,
  `address` TEXT DEFAULT NULL,
  `tax_identification_number` VARCHAR(50) DEFAULT NULL,
  `vat_status` VARCHAR(30) DEFAULT NULL,
  `duns_number` VARCHAR(50) DEFAULT NULL,
  `bank_account_number` VARCHAR(50) DEFAULT NULL,
  `payment_terms` VARCHAR(30) DEFAULT NULL,
  `contract_reference` VARCHAR(100) DEFAULT NULL,
  `registration_date` VARCHAR(20) DEFAULT NULL,
  `status` VARCHAR(30) DEFAULT NULL,
  `created_at` VARCHAR(20) DEFAULT NULL,
  `modified_at` VARCHAR(20) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `customer` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `customer_name` VARCHAR(255) NOT NULL,
  `contact_person` VARCHAR(255) DEFAULT NULL,
  `phone_number` VARCHAR(50) DEFAULT NULL,
  `email` VARCHAR(255) DEFAULT NULL,
  `address` LONGTEXT DEFAULT NULL,
  `tax_identification_number` VARCHAR(100) DEFAULT NULL,
  `vat_status` VARCHAR(100) DEFAULT NULL,
  `duns_number` VARCHAR(100) DEFAULT NULL,
  `credit_limit` DECIMAL(18,2) DEFAULT NULL,
  `account_manager` VARCHAR(255) DEFAULT NULL,
  `contract_reference` VARCHAR(100) DEFAULT NULL,
  `registration_date` VARCHAR(20) DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `created_at` VARCHAR(20) DEFAULT NULL,
  `modified_at` VARCHAR(20) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `purchase_receving` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `purchase_order_id` INT DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `purchase_receiving_item` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `purchase_receiving_id` INT DEFAULT NULL,
  `item_name` VARCHAR(255) DEFAULT NULL,
  `received_quantity` INT DEFAULT NULL,
  `item_condition` VARCHAR(100) DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  `master_transaction_item_id` INT DEFAULT NULL,
  `received_quantity_unpacked` DECIMAL(18,4) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- TABLES
-- ============================================================

CREATE TABLE IF NOT EXISTS `approvers` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `department_id` INT DEFAULT NULL,
  `program_budget_id` INT DEFAULT NULL,
  `user_account_id` INT DEFAULT NULL,
  `approver_level` INT DEFAULT NULL,
  `approval_type` VARCHAR(50) DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `bank_accounts` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `bank_name` VARCHAR(255) DEFAULT NULL,
  `account_number` VARCHAR(100) DEFAULT NULL,
  `account_name` VARCHAR(255) DEFAULT NULL,
  `account_type` VARCHAR(50) DEFAULT NULL,
  `branch` VARCHAR(255) DEFAULT NULL,
  `swift_code` VARCHAR(50) DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `bid_events` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `reference_number` VARCHAR(100) DEFAULT NULL,
  `title` VARCHAR(500) DEFAULT NULL,
  `description` LONGTEXT DEFAULT NULL,
  `procurement_mode` VARCHAR(100) DEFAULT NULL,
  `category` VARCHAR(100) DEFAULT NULL,
  `approved_budget` DECIMAL(18,2) DEFAULT NULL,
  `bid_date` DATE DEFAULT NULL,
  `award_date` DATE DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `bill_of_materials` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `master_transaction_item_id` INT DEFAULT NULL,
  `component_item_id` INT DEFAULT NULL,
  `quantity` DECIMAL(18,4) DEFAULT NULL,
  `unit_id` INT DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `budget_items` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `program_budget_id` BIGINT NOT NULL,
  `transaction_item_id` BIGINT NOT NULL,
  `item_amount` DECIMAL(18,2) NOT NULL,
  `obligated_amount` DECIMAL(18,2) DEFAULT 0,
  `utilized_amount` DECIMAL(18,2) DEFAULT 0,
  `remarks` LONGTEXT DEFAULT NULL,
  `created_at` VARCHAR(50) DEFAULT NULL,
  `updated_at` VARCHAR(50) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `budget_items_temp` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `program_budget_id` BIGINT NOT NULL,
  `transaction_item_id` BIGINT NOT NULL,
  `item_amount` DECIMAL(18,2) NOT NULL,
  `obligated_amount` DECIMAL(18,2) DEFAULT 0,
  `utilized_amount` DECIMAL(18,2) DEFAULT 0,
  `remarks` LONGTEXT DEFAULT NULL,
  `created_at` VARCHAR(50) DEFAULT NULL,
  `updated_at` VARCHAR(50) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `chartofaccounts` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `account_code` VARCHAR(50) DEFAULT NULL,
  `account_name` VARCHAR(255) DEFAULT NULL,
  `account_type` VARCHAR(100) DEFAULT NULL,
  `account_category` VARCHAR(100) DEFAULT NULL,
  `account_subcategory` VARCHAR(100) DEFAULT NULL,
  `parent_id` INT DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `customer_deleted` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `customer_name` VARCHAR(255) NOT NULL,
  `contact_person` VARCHAR(255) DEFAULT NULL,
  `phone_number` VARCHAR(50) DEFAULT NULL,
  `email` VARCHAR(255) DEFAULT NULL,
  `address` LONGTEXT DEFAULT NULL,
  `tax_identification_number` VARCHAR(100) DEFAULT NULL,
  `vat_status` VARCHAR(100) DEFAULT NULL,
  `duns_number` VARCHAR(100) DEFAULT NULL,
  `credit_limit` DECIMAL(18,2) DEFAULT NULL,
  `account_manager` VARCHAR(255) DEFAULT NULL,
  `contract_reference` VARCHAR(100) DEFAULT NULL,
  `registration_date` VARCHAR(20) DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `created_at` VARCHAR(20) DEFAULT NULL,
  `modified_at` VARCHAR(20) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `customer_purchase_order` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `customer_id` INT DEFAULT NULL,
  `po_number` VARCHAR(100) DEFAULT NULL,
  `po_date` DATE DEFAULT NULL,
  `total_amount` DECIMAL(18,2) DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `customer_purchase_order_item` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `customer_purchase_order_id` INT DEFAULT NULL,
  `master_transaction_item_id` INT DEFAULT NULL,
  `quantity` DECIMAL(18,4) DEFAULT NULL,
  `unit_price` DECIMAL(18,2) DEFAULT NULL,
  `total_price` DECIMAL(18,2) DEFAULT NULL,
  `unit_id` INT DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `department` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `department_name` VARCHAR(255) DEFAULT NULL,
  `department_code` VARCHAR(50) DEFAULT NULL,
  `parent_id` INT DEFAULT NULL,
  `fiscal_year` INT DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `disbursement_voucher` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `dv_number` VARCHAR(100) DEFAULT NULL,
  `dv_date` DATE DEFAULT NULL,
  `payee` VARCHAR(255) DEFAULT NULL,
  `fund_cluster` VARCHAR(50) DEFAULT NULL,
  `particulars` LONGTEXT DEFAULT NULL,
  `total_amount` DECIMAL(18,2) DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `disbursement_voucher_detail` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `disbursement_voucher_id` INT DEFAULT NULL,
  `uacs_code` VARCHAR(50) DEFAULT NULL,
  `amount` DECIMAL(18,2) DEFAULT NULL,
  `budget_item_id` BIGINT DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `documentaccesslogs` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `document_id` INT DEFAULT NULL,
  `user_account_id` INT DEFAULT NULL,
  `action` VARCHAR(100) DEFAULT NULL,
  `accessed_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `documents` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `title` VARCHAR(500) DEFAULT NULL,
  `file_path` LONGTEXT DEFAULT NULL,
  `file_type` VARCHAR(100) DEFAULT NULL,
  `document_type` VARCHAR(100) DEFAULT NULL,
  `reference_id` INT DEFAULT NULL,
  `reference_type` VARCHAR(100) DEFAULT NULL,
  `uploaded_by` INT DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `emp_master` (
  `demployee_master` INT NOT NULL AUTO_INCREMENT,
  `id` VARCHAR(45) DEFAULT NULL,
  `emp_id` VARCHAR(50) DEFAULT NULL,
  `first_name` VARCHAR(100) DEFAULT NULL,
  `middle_name` VARCHAR(100) DEFAULT NULL,
  `last_name` VARCHAR(100) DEFAULT NULL,
  `department_id` INT DEFAULT NULL,
  `position` VARCHAR(255) DEFAULT NULL,
  `employment_status` VARCHAR(50) DEFAULT NULL,
  `date_hired` DATE DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`demployee_master`, `id`, `emp_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `funding_sources` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `source_name` VARCHAR(255) DEFAULT NULL,
  `source_code` VARCHAR(50) DEFAULT NULL,
  `description` LONGTEXT DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `inventory_journal` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `master_transaction_item_id` INT DEFAULT NULL,
  `movement_type` VARCHAR(50) DEFAULT NULL,
  `quantity` DECIMAL(18,4) DEFAULT NULL,
  `unit_id` INT DEFAULT NULL,
  `reference_id` INT DEFAULT NULL,
  `reference_type` VARCHAR(100) DEFAULT NULL,
  `journal_date` DATETIME DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `issuance_request` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `request_number` VARCHAR(100) DEFAULT NULL,
  `request_date` DATE DEFAULT NULL,
  `department_id` INT DEFAULT NULL,
  `requested_by` INT DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `issuance_request_item` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `issuance_request_id` INT DEFAULT NULL,
  `master_transaction_item_id` INT DEFAULT NULL,
  `quantity_requested` DECIMAL(18,4) DEFAULT NULL,
  `quantity_issued` DECIMAL(18,4) DEFAULT NULL,
  `unit_id` INT DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `item_category` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `category_name` VARCHAR(255) DEFAULT NULL,
  `category_code` VARCHAR(50) DEFAULT NULL,
  `parent_id` INT DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `item_variant` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `master_transaction_item_id` INT DEFAULT NULL,
  `variant_name` VARCHAR(255) DEFAULT NULL,
  `variant_value` VARCHAR(255) DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `journal_batch` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `batch_number` VARCHAR(100) DEFAULT NULL,
  `batch_date` DATE DEFAULT NULL,
  `description` LONGTEXT DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `journal_entry` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `journal_batch_id` INT DEFAULT NULL,
  `entry_date` DATE DEFAULT NULL,
  `reference_number` VARCHAR(100) DEFAULT NULL,
  `description` LONGTEXT DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `journal_entry_line` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `journal_entry_id` INT DEFAULT NULL,
  `account_id` INT DEFAULT NULL,
  `debit` DECIMAL(18,2) DEFAULT 0,
  `credit` DECIMAL(18,2) DEFAULT 0,
  `remarks` LONGTEXT DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `lease_contract` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `contract_number` VARCHAR(100) DEFAULT NULL,
  `tenant_id` INT DEFAULT NULL,
  `start_date` DATE DEFAULT NULL,
  `end_date` DATE DEFAULT NULL,
  `monthly_rate` DECIMAL(18,2) DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `lease_contract_item` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `lease_contract_id` INT DEFAULT NULL,
  `item_description` VARCHAR(500) DEFAULT NULL,
  `amount` DECIMAL(18,2) DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `main_budgets` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `fiscal_year` INT DEFAULT NULL,
  `department_id` INT DEFAULT NULL,
  `total_amount` DECIMAL(18,2) DEFAULT 0,
  `obligated_amount` DECIMAL(18,2) DEFAULT 0,
  `utilized_amount` DECIMAL(18,2) DEFAULT 0,
  `status` VARCHAR(50) DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `mastertransactionitem` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `item_code` VARCHAR(100) DEFAULT NULL,
  `item_name` VARCHAR(500) DEFAULT NULL,
  `item_description` LONGTEXT DEFAULT NULL,
  `category_id` INT DEFAULT NULL,
  `unit_id` INT DEFAULT NULL,
  `unit_price` DECIMAL(18,2) DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `has_variants` TINYINT(1) DEFAULT 0,
  `has_bom` TINYINT(1) DEFAULT 0,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `mastertransactionitem_copy1` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `item_code` VARCHAR(100) DEFAULT NULL,
  `item_name` VARCHAR(500) DEFAULT NULL,
  `item_description` LONGTEXT DEFAULT NULL,
  `category_id` INT DEFAULT NULL,
  `unit_id` INT DEFAULT NULL,
  `unit_price` DECIMAL(18,2) DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `has_variants` TINYINT(1) DEFAULT 0,
  `has_bom` TINYINT(1) DEFAULT 0,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `memorandum_receipt` (
  `id` INT NOT NULL,
  `mr_number` VARCHAR(100) DEFAULT NULL,
  `mr_date` DATE DEFAULT NULL,
  `department_id` INT DEFAULT NULL,
  `issued_to` INT DEFAULT NULL,
  `items_description` LONGTEXT DEFAULT NULL,
  `total_value` DECIMAL(18,2) DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `payment` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `payment_number` VARCHAR(100) DEFAULT NULL,
  `payment_date` DATE DEFAULT NULL,
  `disbursement_voucher_id` INT DEFAULT NULL,
  `amount` DECIMAL(18,2) DEFAULT NULL,
  `payment_method` VARCHAR(50) DEFAULT NULL,
  `bank_account_id` INT DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `payment_transaction` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `payment_id` INT DEFAULT NULL,
  `transaction_type` VARCHAR(50) DEFAULT NULL,
  `amount` DECIMAL(18,2) DEFAULT NULL,
  `transaction_date` DATETIME DEFAULT NULL,
  `reference_number` VARCHAR(100) DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `people_master` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `first_name` VARCHAR(100) DEFAULT NULL,
  `middle_name` VARCHAR(100) DEFAULT NULL,
  `last_name` VARCHAR(100) DEFAULT NULL,
  `contact_person` VARCHAR(255) COLLATE utf8mb4_bin DEFAULT NULL,
  `phone_number` VARCHAR(50) DEFAULT NULL,
  `email` VARCHAR(255) DEFAULT NULL,
  `address` LONGTEXT DEFAULT NULL,
  `person_type` VARCHAR(50) DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `permit_application` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `application_number` VARCHAR(100) DEFAULT NULL,
  `applicant_name` VARCHAR(255) DEFAULT NULL,
  `application_date` DATE DEFAULT NULL,
  `permit_type` VARCHAR(100) DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `permit_application_item` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `permit_application_id` INT DEFAULT NULL,
  `item_description` VARCHAR(500) DEFAULT NULL,
  `fee_amount` DECIMAL(18,2) DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `point_of_sale` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `transaction_number` VARCHAR(100) DEFAULT NULL,
  `transaction_date` DATETIME DEFAULT NULL,
  `customer_id` INT DEFAULT NULL,
  `total_amount` DECIMAL(18,2) DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `point_of_sale_item` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `point_of_sale_id` INT DEFAULT NULL,
  `master_transaction_item_id` INT DEFAULT NULL,
  `quantity` DECIMAL(18,4) DEFAULT NULL,
  `unit_price` DECIMAL(18,2) DEFAULT NULL,
  `total_price` DECIMAL(18,2) DEFAULT NULL,
  `unit_id` INT DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `program_budget__department` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `program_budget_id` INT DEFAULT NULL,
  `department_id` INT DEFAULT NULL,
  `allocated_amount` DECIMAL(18,2) DEFAULT NULL,
  `fiscal_year` INT DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `program_budgets` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `program_id` INT DEFAULT NULL,
  `fiscal_year` INT DEFAULT NULL,
  `department_id` INT DEFAULT NULL,
  `total_amount` DECIMAL(18,2) DEFAULT 0,
  `obligated_amount` DECIMAL(18,2) DEFAULT 0,
  `utilized_amount` DECIMAL(18,2) DEFAULT 0,
  `funding_source_id` INT DEFAULT NULL,
  `main_budget_id` INT DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `program_budgets_temp` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `program_id` INT DEFAULT NULL,
  `fiscal_year` INT DEFAULT NULL,
  `department_id` INT DEFAULT NULL,
  `total_amount` DECIMAL(18,2) DEFAULT 0,
  `obligated_amount` DECIMAL(18,2) DEFAULT 0,
  `utilized_amount` DECIMAL(18,2) DEFAULT 0,
  `funding_source_id` INT DEFAULT NULL,
  `main_budget_id` INT DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `programs` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `program_name` VARCHAR(255) DEFAULT NULL,
  `program_code` VARCHAR(50) DEFAULT NULL,
  `description` LONGTEXT DEFAULT NULL,
  `department_id` INT DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `project` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `project_name` VARCHAR(500) DEFAULT NULL,
  `project_code` VARCHAR(100) DEFAULT NULL,
  `description` LONGTEXT DEFAULT NULL,
  `StartDate` DATE DEFAULT NULL,
  `Duration` INT DEFAULT NULL,
  `EndDate` DATE GENERATED ALWAYS AS (IF(`StartDate` IS NOT NULL, DATE_ADD(`StartDate`, INTERVAL `Duration` DAY), NULL)) VIRTUAL,
  `department_id` INT DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `projecttask` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `project_id` INT DEFAULT NULL,
  `task_name` VARCHAR(500) DEFAULT NULL,
  `description` LONGTEXT DEFAULT NULL,
  `StartDate` DATE DEFAULT NULL,
  `Duration` INT DEFAULT NULL,
  `EndDate` DATE GENERATED ALWAYS AS (IF(`StartDate` IS NOT NULL, DATE_ADD(`StartDate`, INTERVAL `Duration` DAY), NULL)) VIRTUAL,
  `IsMilestone` TINYINT(1) GENERATED ALWAYS AS (IF(`Duration` = 0, 1, 0)) VIRTUAL,
  `parent_task_id` INT DEFAULT NULL,
  `assigned_to` INT DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `purchaseorder` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `po_number` VARCHAR(100) DEFAULT NULL,
  `po_date` DATE DEFAULT NULL,
  `supplier_id` INT DEFAULT NULL,
  `total_amount` DECIMAL(18,2) DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `purchase_request_id` INT DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `purchaseorderitem` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `purchase_order_id` INT DEFAULT NULL,
  `master_transaction_item_id` INT DEFAULT NULL,
  `quantity` DECIMAL(18,4) DEFAULT NULL,
  `unit_price` DECIMAL(18,2) DEFAULT NULL,
  `total_price` DECIMAL(18,2) DEFAULT NULL,
  `unit_id` INT DEFAULT NULL,
  `received_quantity` DECIMAL(18,4) DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `purchaserequest` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `pr_number` VARCHAR(100) DEFAULT NULL,
  `pr_date` DATE DEFAULT NULL,
  `department_id` INT DEFAULT NULL,
  `requested_by` INT DEFAULT NULL,
  `purpose` LONGTEXT DEFAULT NULL,
  `total_amount` DECIMAL(18,2) DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `program_budget_id` INT DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `purchaserequestitem` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `purchase_request_id` INT DEFAULT NULL,
  `master_transaction_item_id` INT DEFAULT NULL,
  `quantity` DECIMAL(18,4) DEFAULT NULL,
  `estimated_unit_cost` DECIMAL(18,2) DEFAULT NULL,
  `total_cost` DECIMAL(18,2) DEFAULT NULL,
  `unit_id` INT DEFAULT NULL,
  `budget_item_id` BIGINT DEFAULT NULL,
  `remarks` LONGTEXT DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `supplier_deleted` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `supplier_name` VARCHAR(255) DEFAULT NULL,
  `contact_person` VARCHAR(255) DEFAULT NULL,
  `phone_number` VARCHAR(50) DEFAULT NULL,
  `email` VARCHAR(255) DEFAULT NULL,
  `address` TEXT DEFAULT NULL,
  `tax_identification_number` VARCHAR(50) DEFAULT NULL,
  `vat_status` VARCHAR(30) DEFAULT NULL,
  `duns_number` VARCHAR(50) DEFAULT NULL,
  `bank_account_number` VARCHAR(50) DEFAULT NULL,
  `payment_terms` VARCHAR(30) DEFAULT NULL,
  `contract_reference` VARCHAR(100) DEFAULT NULL,
  `registration_date` VARCHAR(20) DEFAULT NULL,
  `status` VARCHAR(30) DEFAULT NULL,
  `created_at` VARCHAR(20) DEFAULT NULL,
  `modified_at` VARCHAR(20) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `tenant` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `tenant_name` VARCHAR(255) DEFAULT NULL,
  `contact_person` VARCHAR(255) DEFAULT NULL,
  `phone_number` VARCHAR(50) DEFAULT NULL,
  `email` VARCHAR(255) DEFAULT NULL,
  `address` LONGTEXT DEFAULT NULL,
  `status` VARCHAR(50) DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `uacs` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `uacs_code` VARCHAR(50) DEFAULT NULL,
  `uacs_name` VARCHAR(500) DEFAULT NULL,
  `account_type` VARCHAR(100) DEFAULT NULL,
  `parent_id` INT DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `unit_conversion` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `from_unit_id` INT DEFAULT NULL,
  `to_unit_id` INT DEFAULT NULL,
  `master_transaction_item_id` INT DEFAULT NULL,
  `conversion_factor` DECIMAL(18,6) DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `units` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `unit_name` VARCHAR(100) DEFAULT NULL,
  `unit_abbreviation` VARCHAR(20) DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `user_accounts` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `username` VARCHAR(255) DEFAULT NULL,
  `password` VARCHAR(500) DEFAULT NULL,
  `email` VARCHAR(255) DEFAULT NULL,
  `people_master_id` INT DEFAULT NULL,
  `user_level_id` INT DEFAULT NULL,
  `department_id` INT DEFAULT NULL,
  `token` VARCHAR(500) DEFAULT NULL,
  `token_expiry` DATETIME DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `addressshape` GEOMETRY DEFAULT NULL,
  `gpslocation` GEOMETRY DEFAULT NULL,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `user_level` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `level_name` VARCHAR(100) DEFAULT NULL,
  `description` LONGTEXT DEFAULT NULL,
  `permissions` LONGTEXT DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `warehouse_users` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `user_account_id` INT DEFAULT NULL,
  `warehouse_id` INT DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- VIEWS
-- ============================================================

CREATE OR REPLACE VIEW `vw_activedepartments_by_fiscalyear` AS
SELECT d.id, d.department_name, d.department_code, d.parent_id, d.fiscal_year, d.is_active
FROM `department` d
WHERE d.is_active = 1;

CREATE OR REPLACE VIEW `vw_approvers` AS
SELECT a.id, a.department_id, a.program_budget_id, a.user_account_id,
       a.approver_level, a.approval_type, a.is_active,
       ua.username, ua.email,
       pm.first_name, pm.last_name,
       d.department_name
FROM `approvers` a
LEFT JOIN `user_accounts` ua ON a.user_account_id = ua.id
LEFT JOIN `people_master` pm ON ua.people_master_id = pm.id
LEFT JOIN `department` d ON a.department_id = d.id;

CREATE OR REPLACE VIEW `vw_budget_item_aggregates` AS
SELECT bi.program_budget_id,
       SUM(bi.item_amount)      AS total_item_amount,
       SUM(bi.obligated_amount) AS total_obligated_amount,
       SUM(bi.utilized_amount)  AS total_utilized_amount,
       COUNT(bi.id)             AS item_count
FROM `budget_items` bi
GROUP BY bi.program_budget_id;

CREATE OR REPLACE VIEW `vw_budget_tree` AS
SELECT mb.id AS main_budget_id, mb.fiscal_year, mb.total_amount AS main_total,
       pb.id AS program_budget_id, pb.program_id, pb.total_amount AS program_total,
       p.program_name, p.program_code,
       d.id AS department_id, d.department_name
FROM `main_budgets` mb
LEFT JOIN `program_budgets` pb ON pb.main_budget_id = mb.id
LEFT JOIN `programs` p ON pb.program_id = p.id
LEFT JOIN `department` d ON mb.department_id = d.id;

CREATE OR REPLACE VIEW `vw_customer_purchase_order_list` AS
SELECT cpo.id, cpo.po_number, cpo.po_date, cpo.total_amount, cpo.status,
       c.customer_name, c.contact_person, c.email, c.phone_number
FROM `customer_purchase_order` cpo
LEFT JOIN `customer` c ON cpo.customer_id = c.id;

CREATE OR REPLACE VIEW `vw_department_budget_allocations` AS
SELECT pbd.id, pbd.program_budget_id, pbd.department_id, pbd.allocated_amount, pbd.fiscal_year,
       d.department_name, d.department_code,
       pb.total_amount AS program_budget_total
FROM `program_budget__department` pbd
LEFT JOIN `department` d ON pbd.department_id = d.id
LEFT JOIN `program_budgets` pb ON pbd.program_budget_id = pb.id;

CREATE OR REPLACE VIEW `vw_departments` AS
SELECT d.id, d.department_name, d.department_code, d.fiscal_year, d.is_active,
       d.parent_id, p.department_name AS parent_department_name
FROM `department` d
LEFT JOIN `department` p ON d.parent_id = p.id;

CREATE OR REPLACE VIEW `vw_departments_with_budget_item_aggregates` AS
SELECT d.id AS department_id, d.department_name, d.department_code,
       mb.fiscal_year,
       IFNULL(SUM(bi.item_amount), 0)      AS total_budget_amount,
       IFNULL(SUM(bi.obligated_amount), 0) AS total_obligated,
       IFNULL(SUM(bi.utilized_amount), 0)  AS total_utilized
FROM `department` d
LEFT JOIN `main_budgets` mb ON mb.department_id = d.id
LEFT JOIN `program_budgets` pb ON pb.main_budget_id = mb.id
LEFT JOIN `budget_items` bi ON bi.program_budget_id = pb.id
GROUP BY d.id, d.department_name, d.department_code, mb.fiscal_year;

CREATE OR REPLACE VIEW `vw_disbursement_voucher_budget_link` AS
SELECT dvd.id AS detail_id, dvd.disbursement_voucher_id, dvd.uacs_code,
       dvd.amount, dvd.budget_item_id,
       dv.dv_number, dv.dv_date, dv.payee, dv.status AS dv_status,
       bi.program_budget_id, bi.item_amount, bi.obligated_amount
FROM `disbursement_voucher_detail` dvd
LEFT JOIN `disbursement_voucher` dv ON dvd.disbursement_voucher_id = dv.id
LEFT JOIN `budget_items` bi ON dvd.budget_item_id = bi.id;

CREATE OR REPLACE VIEW `vw_disbursement_voucher_list` AS
SELECT dv.id, dv.dv_number, dv.dv_date, dv.payee, dv.fund_cluster,
       dv.total_amount, dv.status,
       IFNULL(SUM(dvd.amount), 0) AS computed_total
FROM `disbursement_voucher` dv
LEFT JOIN `disbursement_voucher_detail` dvd ON dvd.disbursement_voucher_id = dv.id
GROUP BY dv.id, dv.dv_number, dv.dv_date, dv.payee, dv.fund_cluster,
         dv.total_amount, dv.status;

-- NOTE: requires 'payroll' database/schema
CREATE OR REPLACE VIEW `vw_employee_records` AS
SELECT er.*, em.first_name, em.last_name, em.middle_name
FROM `payroll`.`employee_record` er
LEFT JOIN `payroll`.`employee_master` em ON er.employee_id = em.id;

CREATE OR REPLACE VIEW `vw_expense_master_items` AS
SELECT mti.id, mti.item_code, mti.item_name, mti.item_description,
       mti.unit_price, mti.is_active,
       ic.category_name, ic.category_code,
       u.unit_name, u.unit_abbreviation
FROM `mastertransactionitem` mti
LEFT JOIN `item_category` ic ON mti.category_id = ic.id
LEFT JOIN `units` u ON mti.unit_id = u.id
WHERE mti.is_active = 1;

-- NOTE: requires 'inventory' database/schema
CREATE OR REPLACE VIEW `vw_inventory_items_in_physical_warehouse` AS
SELECT ii.id AS inventory_item_id, ii.master_transaction_item_id,
       w.id AS warehouse_id, w.warehouse_name,
       b.id AS bin_id, b.bin_code,
       ii.quantity_on_hand, ii.unit_id,
       mti.item_code, mti.item_name
FROM `inventory`.`inventory_items` ii
LEFT JOIN `inventory`.`bins` b ON ii.bin_id = b.id
LEFT JOIN `inventory`.`warehouses` w ON b.warehouse_id = w.id
LEFT JOIN `mastertransactionitem` mti ON ii.master_transaction_item_id = mti.id;

CREATE OR REPLACE VIEW `vw_issuance_request_list` AS
SELECT ir.id, ir.request_number, ir.request_date, ir.status, ir.remarks,
       d.department_name,
       pm.first_name, pm.last_name,
       ua.username AS requested_by_username
FROM `issuance_request` ir
LEFT JOIN `department` d ON ir.department_id = d.id
LEFT JOIN `user_accounts` ua ON ir.requested_by = ua.id
LEFT JOIN `people_master` pm ON ua.people_master_id = pm.id;

CREATE OR REPLACE VIEW `vw_JournalBatchList` AS
SELECT jb.id, jb.batch_number, jb.batch_date, jb.description, jb.status,
       COUNT(je.id) AS entry_count,
       IFNULL(SUM(jel.debit), 0)  AS total_debit,
       IFNULL(SUM(jel.credit), 0) AS total_credit
FROM `journal_batch` jb
LEFT JOIN `journal_entry` je ON je.journal_batch_id = jb.id
LEFT JOIN `journal_entry_line` jel ON jel.journal_entry_id = je.id
GROUP BY jb.id, jb.batch_number, jb.batch_date, jb.description, jb.status;

CREATE OR REPLACE VIEW `vw_lease_contract_list` AS
SELECT lc.id, lc.contract_number, lc.start_date, lc.end_date,
       lc.monthly_rate, lc.status,
       t.tenant_name, t.contact_person, t.email, t.phone_number
FROM `lease_contract` lc
LEFT JOIN `tenant` t ON lc.tenant_id = t.id;

CREATE OR REPLACE VIEW `vw_main_budgets` AS
SELECT mb.id, mb.fiscal_year, mb.total_amount, mb.obligated_amount,
       mb.utilized_amount, mb.status,
       d.department_name, d.department_code
FROM `main_budgets` mb
LEFT JOIN `department` d ON mb.department_id = d.id;

CREATE OR REPLACE VIEW `vw_master_transaction_item` AS
SELECT mti.id, mti.item_code, mti.item_name, mti.item_description,
       mti.unit_price, mti.is_active, mti.has_variants, mti.has_bom,
       ic.category_name, ic.category_code,
       u.unit_name, u.unit_abbreviation
FROM `mastertransactionitem` mti
LEFT JOIN `item_category` ic ON mti.category_id = ic.id
LEFT JOIN `units` u ON mti.unit_id = u.id;

CREATE OR REPLACE VIEW `vw_payment_transaction_list` AS
SELECT pt.id, pt.payment_id, pt.transaction_type, pt.amount,
       pt.transaction_date, pt.reference_number, pt.remarks,
       p.payment_number, p.payment_date, p.status AS payment_status
FROM `payment_transaction` pt
LEFT JOIN `payment` p ON pt.payment_id = p.id;

CREATE OR REPLACE VIEW `vw_payments` AS
SELECT p.id, p.payment_number, p.payment_date, p.amount,
       p.payment_method, p.status,
       dv.dv_number, dv.dv_date, dv.payee,
       ba.bank_name, ba.account_number, ba.account_name
FROM `payment` p
LEFT JOIN `disbursement_voucher` dv ON p.disbursement_voucher_id = dv.id
LEFT JOIN `bank_accounts` ba ON p.bank_account_id = ba.id;

CREATE OR REPLACE VIEW `vw_permit_item_list` AS
SELECT pai.id, pai.permit_application_id, pai.item_description,
       pai.fee_amount, pai.remarks,
       pa.application_number, pa.applicant_name, pa.permit_type, pa.status
FROM `permit_application_item` pai
LEFT JOIN `permit_application` pa ON pai.permit_application_id = pa.id;

CREATE OR REPLACE VIEW `vw_permit_list` AS
SELECT pa.id, pa.application_number, pa.applicant_name,
       pa.application_date, pa.permit_type, pa.status, pa.remarks,
       IFNULL(SUM(pai.fee_amount), 0) AS total_fees
FROM `permit_application` pa
LEFT JOIN `permit_application_item` pai ON pai.permit_application_id = pa.id
GROUP BY pa.id, pa.application_number, pa.applicant_name,
         pa.application_date, pa.permit_type, pa.status, pa.remarks;

CREATE OR REPLACE VIEW `vw_point_of_sales` AS
SELECT pos.id, pos.transaction_number, pos.transaction_date,
       pos.total_amount, pos.status, pos.remarks,
       c.customer_name, c.contact_person, c.phone_number
FROM `point_of_sale` pos
LEFT JOIN `customer` c ON pos.customer_id = c.id;

CREATE OR REPLACE VIEW `vw_program_budget` AS
SELECT pb.id, pb.fiscal_year, pb.total_amount, pb.obligated_amount,
       pb.utilized_amount, pb.status,
       p.program_name, p.program_code,
       d.department_name, d.department_code,
       fs.source_name AS funding_source_name
FROM `program_budgets` pb
LEFT JOIN `programs` p ON pb.program_id = p.id
LEFT JOIN `department` d ON pb.department_id = d.id
LEFT JOIN `funding_sources` fs ON pb.funding_source_id = fs.id;

CREATE OR REPLACE VIEW `vw_program_budget__department` AS
SELECT pbd.id, pbd.program_budget_id, pbd.department_id,
       pbd.allocated_amount, pbd.fiscal_year,
       pb.total_amount AS program_budget_total, pb.status AS pb_status,
       d.department_name, d.department_code,
       p.program_name
FROM `program_budget__department` pbd
LEFT JOIN `program_budgets` pb ON pbd.program_budget_id = pb.id
LEFT JOIN `department` d ON pbd.department_id = d.id
LEFT JOIN `programs` p ON pb.program_id = p.id;

CREATE OR REPLACE VIEW `vw_program_budget_by_department_summary` AS
SELECT pb.department_id,
       d.department_name,
       pb.fiscal_year,
       COUNT(pb.id)                       AS program_budget_count,
       SUM(pb.total_amount)               AS total_budget,
       SUM(pb.obligated_amount)           AS total_obligated,
       SUM(pb.utilized_amount)            AS total_utilized
FROM `program_budgets` pb
LEFT JOIN `department` d ON pb.department_id = d.id
GROUP BY pb.department_id, d.department_name, pb.fiscal_year;

CREATE OR REPLACE VIEW `vw_program_budget_list` AS
SELECT pb.id, pb.fiscal_year, pb.total_amount, pb.obligated_amount,
       pb.utilized_amount, pb.status,
       p.program_name, p.program_code,
       d.department_name,
       mb.fiscal_year AS main_budget_year
FROM `program_budgets` pb
LEFT JOIN `programs` p ON pb.program_id = p.id
LEFT JOIN `department` d ON pb.department_id = d.id
LEFT JOIN `main_budgets` mb ON pb.main_budget_id = mb.id;

CREATE OR REPLACE VIEW `vw_program_budget_summary` AS
SELECT pb.fiscal_year,
       SUM(pb.total_amount)     AS grand_total,
       SUM(pb.obligated_amount) AS grand_obligated,
       SUM(pb.utilized_amount)  AS grand_utilized,
       COUNT(pb.id)             AS program_count
FROM `program_budgets` pb
GROUP BY pb.fiscal_year;

CREATE OR REPLACE VIEW `vw_program_budget_with_budget_item_aggregates` AS
SELECT pb.id AS program_budget_id, pb.fiscal_year,
       pb.total_amount, pb.obligated_amount, pb.utilized_amount, pb.status,
       p.program_name,
       d.department_name,
       IFNULL(agg.total_item_amount, 0)      AS budget_items_total,
       IFNULL(agg.total_obligated_amount, 0) AS budget_items_obligated,
       IFNULL(agg.item_count, 0)             AS budget_item_count
FROM `program_budgets` pb
LEFT JOIN `programs` p ON pb.program_id = p.id
LEFT JOIN `department` d ON pb.department_id = d.id
LEFT JOIN `vw_budget_item_aggregates` agg ON agg.program_budget_id = pb.id;

CREATE OR REPLACE VIEW `vw_program_budgets_comprehensive` AS
SELECT pb.id, pb.program_id, pb.fiscal_year, pb.department_id,
       pb.total_amount, pb.obligated_amount, pb.utilized_amount,
       pb.funding_source_id, pb.main_budget_id, pb.status,
       p.program_name, p.program_code,
       d.department_name, d.department_code,
       fs.source_name AS funding_source_name,
       mb.fiscal_year AS main_budget_fiscal_year,
       mb.total_amount AS main_budget_total
FROM `program_budgets` pb
LEFT JOIN `programs` p ON pb.program_id = p.id
LEFT JOIN `department` d ON pb.department_id = d.id
LEFT JOIN `funding_sources` fs ON pb.funding_source_id = fs.id
LEFT JOIN `main_budgets` mb ON pb.main_budget_id = mb.id;

CREATE OR REPLACE VIEW `vw_programs` AS
SELECT p.id, p.program_name, p.program_code, p.description,
       p.is_active, d.department_name, d.department_code
FROM `programs` p
LEFT JOIN `department` d ON p.department_id = d.id;

CREATE OR REPLACE VIEW `vw_purchase_order_budget_link` AS
SELECT po.id AS purchase_order_id, po.po_number, po.po_date,
       po.total_amount, po.status AS po_status,
       pr.program_budget_id,
       pb.total_amount AS program_budget_total
FROM `purchaseorder` po
LEFT JOIN `purchaserequest` pr ON po.purchase_request_id = pr.id
LEFT JOIN `program_budgets` pb ON pr.program_budget_id = pb.id;

CREATE OR REPLACE VIEW `vw_purchase_order_list` AS
SELECT po.id, po.po_number, po.po_date, po.total_amount, po.status,
       s.supplier_name, s.contact_person,
       pr.pr_number, pr.pr_date
FROM `purchaseorder` po
LEFT JOIN `supplier` s ON po.supplier_id = s.id
LEFT JOIN `purchaserequest` pr ON po.purchase_request_id = pr.id;

CREATE OR REPLACE VIEW `vw_purchase_order_received` AS
SELECT po.id, po.po_number, po.po_date, po.total_amount, po.status,
       s.supplier_name,
       prec.id AS receiving_id, prec.remarks AS receiving_remarks
FROM `purchaseorder` po
LEFT JOIN `supplier` s ON po.supplier_id = s.id
INNER JOIN `purchase_receving` prec ON prec.purchase_order_id = po.id;

CREATE OR REPLACE VIEW `vw_purchase_request_items` AS
SELECT pri.id, pri.purchase_request_id, pri.quantity,
       pri.estimated_unit_cost, pri.total_cost, pri.remarks,
       mti.item_code, mti.item_name, mti.item_description,
       u.unit_name, u.unit_abbreviation,
       pr.pr_number, pr.pr_date
FROM `purchaserequestitem` pri
LEFT JOIN `mastertransactionitem` mti ON pri.master_transaction_item_id = mti.id
LEFT JOIN `units` u ON pri.unit_id = u.id
LEFT JOIN `purchaserequest` pr ON pri.purchase_request_id = pr.id;

CREATE OR REPLACE VIEW `vw_purchase_request_list` AS
SELECT pr.id, pr.pr_number, pr.pr_date, pr.total_amount, pr.status,
       d.department_name,
       ua.username AS requested_by_username,
       pm.first_name, pm.last_name
FROM `purchaserequest` pr
LEFT JOIN `department` d ON pr.department_id = d.id
LEFT JOIN `user_accounts` ua ON pr.requested_by = ua.id
LEFT JOIN `people_master` pm ON ua.people_master_id = pm.id;

CREATE OR REPLACE VIEW `vw_PurchaseOrderList` AS
SELECT po.id, po.po_number, po.po_date, po.total_amount, po.status, po.remarks,
       s.supplier_name,
       pr.pr_number,
       d.department_name
FROM `purchaseorder` po
LEFT JOIN `supplier` s ON po.supplier_id = s.id
LEFT JOIN `purchaserequest` pr ON po.purchase_request_id = pr.id
LEFT JOIN `department` d ON pr.department_id = d.id;

CREATE OR REPLACE VIEW `vw_uacs` AS
SELECT u.id, u.uacs_code, u.uacs_name, u.account_type, u.is_active,
       u.parent_id, p.uacs_name AS parent_uacs_name
FROM `uacs` u
LEFT JOIN `uacs` p ON u.parent_id = p.id;

CREATE OR REPLACE VIEW `vw_user_account_by_level` AS
SELECT ua.id, ua.username, ua.email, ua.is_active,
       ul.level_name, ul.description AS level_description
FROM `user_accounts` ua
LEFT JOIN `user_level` ul ON ua.user_level_id = ul.id;

CREATE OR REPLACE VIEW `vw_user_accounts` AS
SELECT ua.id, ua.username, ua.email, ua.is_active,
       pm.first_name, pm.last_name, pm.middle_name,
       pm.phone_number, pm.address, pm.person_type
FROM `user_accounts` ua
LEFT JOIN `people_master` pm ON ua.people_master_id = pm.id;

CREATE OR REPLACE VIEW `vw_user_info` AS
SELECT ua.id, ua.username, ua.email, ua.is_active,
       pm.first_name, pm.last_name, pm.middle_name, pm.phone_number,
       d.department_name, d.department_code,
       ul.level_name, ul.permissions
FROM `user_accounts` ua
LEFT JOIN `people_master` pm ON ua.people_master_id = pm.id
LEFT JOIN `department` d ON ua.department_id = d.id
LEFT JOIN `user_level` ul ON ua.user_level_id = ul.id;

-- ============================================================
-- STORED PROCEDURES
-- ============================================================

DELIMITER $$

-- 1. ConsumeInventoryStock
DROP PROCEDURE IF EXISTS `ConsumeInventoryStock`$$
CREATE PROCEDURE `ConsumeInventoryStock`(
    IN p_master_transaction_item_id INT,
    IN p_quantity DECIMAL(18,4),
    IN p_unit_id INT,
    IN p_reference_id INT,
    IN p_reference_type VARCHAR(100),
    IN p_remarks LONGTEXT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error in ConsumeInventoryStock';
    END;
    START TRANSACTION;
    INSERT INTO `inventory_journal` (
        master_transaction_item_id, movement_type, quantity, unit_id,
        reference_id, reference_type, journal_date, remarks, created_at
    ) VALUES (
        p_master_transaction_item_id, 'CONSUME', -ABS(p_quantity), p_unit_id,
        p_reference_id, p_reference_type, NOW(), p_remarks, NOW()
    );
    COMMIT;
    SELECT ROW_COUNT() AS affected_rows;
END$$

-- 2. GetFundingSources
DROP PROCEDURE IF EXISTS `GetFundingSources`$$
CREATE PROCEDURE `GetFundingSources`(IN p_token VARCHAR(500))
BEGIN
    IF p_token IS NOT NULL THEN
        IF NOT EXISTS (SELECT 1 FROM `user_accounts` WHERE token = p_token AND token_expiry > NOW() AND is_active = 1) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid or expired token';
        END IF;
    END IF;
    SELECT id, source_name, source_code, description, is_active, created_at, updated_at
    FROM `funding_sources`
    WHERE is_active = 1
    ORDER BY source_name;
END$$

-- 3. GetProgramBudgets
DROP PROCEDURE IF EXISTS `GetProgramBudgets`$$
CREATE PROCEDURE `GetProgramBudgets`(
    IN p_fiscal_year INT,
    IN p_department_id INT,
    IN p_status VARCHAR(50)
)
BEGIN
    SELECT pb.id, pb.program_id, pb.fiscal_year, pb.department_id,
           pb.total_amount, pb.obligated_amount, pb.utilized_amount,
           pb.funding_source_id, pb.main_budget_id, pb.status,
           p.program_name, p.program_code,
           d.department_name,
           fs.source_name AS funding_source_name
    FROM `program_budgets` pb
    LEFT JOIN `programs` p ON pb.program_id = p.id
    LEFT JOIN `department` d ON pb.department_id = d.id
    LEFT JOIN `funding_sources` fs ON pb.funding_source_id = fs.id
    WHERE (p_fiscal_year IS NULL OR pb.fiscal_year = p_fiscal_year)
      AND (p_department_id IS NULL OR pb.department_id = p_department_id)
      AND (p_status IS NULL OR pb.status = p_status)
    ORDER BY pb.fiscal_year DESC, p.program_name;
END$$

-- 4. CheckCurrentYearMainBudget
DROP PROCEDURE IF EXISTS `CheckCurrentYearMainBudget`$$
CREATE PROCEDURE `CheckCurrentYearMainBudget`(IN p_department_id INT)
BEGIN
    DECLARE v_count INT DEFAULT 0;
    SELECT COUNT(*) INTO v_count
    FROM `main_budgets`
    WHERE department_id = p_department_id
      AND fiscal_year = YEAR(NOW());
    SELECT v_count AS budget_count,
           IF(v_count > 0, 1, 0) AS has_budget;
END$$

-- 5. GetDepartmentProgramBudgetId
DROP PROCEDURE IF EXISTS `GetDepartmentProgramBudgetId`$$
CREATE PROCEDURE `GetDepartmentProgramBudgetId`(
    IN p_department_id INT,
    IN p_fiscal_year INT
)
BEGIN
    SELECT pb.id AS program_budget_id, pb.program_id, pb.total_amount, pb.status
    FROM `program_budgets` pb
    WHERE pb.department_id = p_department_id
      AND pb.fiscal_year = p_fiscal_year
    LIMIT 1;
END$$

-- 6. GetJournalEntriesByBatch
DROP PROCEDURE IF EXISTS `GetJournalEntriesByBatch`$$
CREATE PROCEDURE `GetJournalEntriesByBatch`(IN p_journal_batch_id INT)
BEGIN
    SELECT je.id, je.journal_batch_id, je.entry_date, je.reference_number,
           je.description,
           jel.id AS line_id, jel.account_id, jel.debit, jel.credit, jel.remarks AS line_remarks,
           ca.account_code, ca.account_name, ca.account_type
    FROM `journal_entry` je
    LEFT JOIN `journal_entry_line` jel ON jel.journal_entry_id = je.id
    LEFT JOIN `chartofaccounts` ca ON jel.account_id = ca.id
    WHERE je.journal_batch_id = p_journal_batch_id
    ORDER BY je.entry_date, je.id, jel.id;
END$$

-- 7. AddEditDepartmentBudgetItem
DROP PROCEDURE IF EXISTS `AddEditDepartmentBudgetItem`$$
CREATE PROCEDURE `AddEditDepartmentBudgetItem`(
    IN p_id BIGINT,
    IN p_program_budget_id BIGINT,
    IN p_transaction_item_id BIGINT,
    IN p_item_amount DECIMAL(18,2),
    IN p_remarks LONGTEXT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error in AddEditDepartmentBudgetItem';
    END;
    START TRANSACTION;
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `budget_items` (program_budget_id, transaction_item_id, item_amount, obligated_amount, utilized_amount, remarks, created_at, updated_at)
        VALUES (p_program_budget_id, p_transaction_item_id, p_item_amount, 0, 0, p_remarks, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `budget_items`
        SET program_budget_id = p_program_budget_id,
            transaction_item_id = p_transaction_item_id,
            item_amount = p_item_amount,
            remarks = p_remarks,
            updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
    COMMIT;
END$$

-- 8. AddDepartmentProgramBudget
DROP PROCEDURE IF EXISTS `AddDepartmentProgramBudget`$$
CREATE PROCEDURE `AddDepartmentProgramBudget`(
    IN p_program_id INT,
    IN p_fiscal_year INT,
    IN p_department_id INT,
    IN p_total_amount DECIMAL(18,2),
    IN p_funding_source_id INT,
    IN p_main_budget_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error in AddDepartmentProgramBudget';
    END;
    START TRANSACTION;
    INSERT INTO `program_budgets` (program_id, fiscal_year, department_id, total_amount, obligated_amount, utilized_amount, funding_source_id, main_budget_id, status, created_at, updated_at)
    VALUES (p_program_id, p_fiscal_year, p_department_id, p_total_amount, 0, 0, p_funding_source_id, p_main_budget_id, 'Active', NOW(), NOW());
    SELECT LAST_INSERT_ID() AS new_program_budget_id;
    COMMIT;
END$$

-- 9. AddEditProgramBudgetTemp
DROP PROCEDURE IF EXISTS `AddEditProgramBudgetTemp`$$
CREATE PROCEDURE `AddEditProgramBudgetTemp`(
    IN p_id INT,
    IN p_program_id INT,
    IN p_fiscal_year INT,
    IN p_department_id INT,
    IN p_total_amount DECIMAL(18,2),
    IN p_funding_source_id INT,
    IN p_main_budget_id INT,
    IN p_status VARCHAR(50)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `program_budgets_temp` (program_id, fiscal_year, department_id, total_amount, obligated_amount, utilized_amount, funding_source_id, main_budget_id, status, created_at, updated_at)
        VALUES (p_program_id, p_fiscal_year, p_department_id, p_total_amount, 0, 0, p_funding_source_id, p_main_budget_id, p_status, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `program_budgets_temp`
        SET program_id = p_program_id, fiscal_year = p_fiscal_year, department_id = p_department_id,
            total_amount = p_total_amount, funding_source_id = p_funding_source_id,
            main_budget_id = p_main_budget_id, status = p_status, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 10. InsertOrUpdatePayment
DROP PROCEDURE IF EXISTS `InsertOrUpdatePayment`$$
CREATE PROCEDURE `InsertOrUpdatePayment`(
    IN p_id INT,
    IN p_payment_number VARCHAR(100),
    IN p_payment_date DATE,
    IN p_disbursement_voucher_id INT,
    IN p_amount DECIMAL(18,2),
    IN p_payment_method VARCHAR(50),
    IN p_bank_account_id INT,
    IN p_status VARCHAR(50),
    IN p_remarks LONGTEXT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error in InsertOrUpdatePayment';
    END;
    START TRANSACTION;
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `payment` (payment_number, payment_date, disbursement_voucher_id, amount, payment_method, bank_account_id, status, remarks, created_at, updated_at)
        VALUES (p_payment_number, p_payment_date, p_disbursement_voucher_id, p_amount, p_payment_method, p_bank_account_id, p_status, p_remarks, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `payment`
        SET payment_number = p_payment_number, payment_date = p_payment_date,
            disbursement_voucher_id = p_disbursement_voucher_id, amount = p_amount,
            payment_method = p_payment_method, bank_account_id = p_bank_account_id,
            status = p_status, remarks = p_remarks, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
    COMMIT;
END$$

-- 11. DeleteDepartmentProgramBudgetItem
DROP PROCEDURE IF EXISTS `DeleteDepartmentProgramBudgetItem`$$
CREATE PROCEDURE `DeleteDepartmentProgramBudgetItem`(IN p_id BIGINT)
BEGIN
    DELETE FROM `budget_items` WHERE id = p_id;
    SELECT ROW_COUNT() AS deleted_rows;
END$$

-- 12. SyncDepartmentProgramBudget
DROP PROCEDURE IF EXISTS `SyncDepartmentProgramBudget`$$
CREATE PROCEDURE `SyncDepartmentProgramBudget`(IN p_main_budget_id INT)
BEGIN
    UPDATE `program_budgets` pb
    INNER JOIN (
        SELECT program_budget_id,
               SUM(item_amount) AS total,
               SUM(obligated_amount) AS obligated,
               SUM(utilized_amount) AS utilized
        FROM `budget_items`
        GROUP BY program_budget_id
    ) agg ON agg.program_budget_id = pb.id
    SET pb.total_amount = agg.total,
        pb.obligated_amount = agg.obligated,
        pb.utilized_amount = agg.utilized,
        pb.updated_at = NOW()
    WHERE pb.main_budget_id = p_main_budget_id;
    SELECT ROW_COUNT() AS synced_rows;
END$$

-- 13. GetStockCards
DROP PROCEDURE IF EXISTS `GetStockCards`$$
CREATE PROCEDURE `GetStockCards`(IN p_master_transaction_item_id INT)
BEGIN
    SELECT ij.id, ij.master_transaction_item_id, ij.movement_type,
           ij.quantity, ij.unit_id, ij.reference_id, ij.reference_type,
           ij.journal_date, ij.remarks,
           u.unit_name, u.unit_abbreviation,
           mti.item_code, mti.item_name,
           SUM(ij.quantity) OVER (ORDER BY ij.journal_date, ij.id) AS running_balance
    FROM `inventory_journal` ij
    LEFT JOIN `units` u ON ij.unit_id = u.id
    LEFT JOIN `mastertransactionitem` mti ON ij.master_transaction_item_id = mti.id
    WHERE ij.master_transaction_item_id = p_master_transaction_item_id
    ORDER BY ij.journal_date, ij.id;
END$$

-- 14. GetProgramBudgetIdByDepartmentBudget
DROP PROCEDURE IF EXISTS `GetProgramBudgetIdByDepartmentBudget`$$
CREATE PROCEDURE `GetProgramBudgetIdByDepartmentBudget`(
    IN p_department_id INT,
    IN p_fiscal_year INT
)
BEGIN
    SELECT pb.id AS program_budget_id
    FROM `program_budgets` pb
    WHERE pb.department_id = p_department_id
      AND pb.fiscal_year = p_fiscal_year
    LIMIT 1;
END$$

-- 15. GetPurchaseRequests
DROP PROCEDURE IF EXISTS `GetPurchaseRequests`$$
CREATE PROCEDURE `GetPurchaseRequests`(
    IN p_department_id INT,
    IN p_status VARCHAR(50),
    IN p_fiscal_year INT
)
BEGIN
    SELECT pr.id, pr.pr_number, pr.pr_date, pr.total_amount, pr.status,
           pr.purpose, pr.program_budget_id,
           d.department_name,
           ua.username AS requested_by_username,
           pm.first_name, pm.last_name
    FROM `purchaserequest` pr
    LEFT JOIN `department` d ON pr.department_id = d.id
    LEFT JOIN `user_accounts` ua ON pr.requested_by = ua.id
    LEFT JOIN `people_master` pm ON ua.people_master_id = pm.id
    WHERE (p_department_id IS NULL OR pr.department_id = p_department_id)
      AND (p_status IS NULL OR pr.status = p_status)
      AND (p_fiscal_year IS NULL OR YEAR(pr.pr_date) = p_fiscal_year)
    ORDER BY pr.pr_date DESC, pr.id DESC;
END$$

-- 16. GetDepartmentProgramBudgets
DROP PROCEDURE IF EXISTS `GetDepartmentProgramBudgets`$$
CREATE PROCEDURE `GetDepartmentProgramBudgets`(IN p_department_id INT)
BEGIN
    SELECT pb.id, pb.program_id, pb.fiscal_year, pb.total_amount,
           pb.obligated_amount, pb.utilized_amount, pb.status,
           p.program_name, p.program_code,
           fs.source_name AS funding_source_name
    FROM `program_budgets` pb
    LEFT JOIN `programs` p ON pb.program_id = p.id
    LEFT JOIN `funding_sources` fs ON pb.funding_source_id = fs.id
    WHERE pb.department_id = p_department_id
    ORDER BY pb.fiscal_year DESC;
END$$

-- 17. DeletePurchaseRequestItemById
DROP PROCEDURE IF EXISTS `DeletePurchaseRequestItemById`$$
CREATE PROCEDURE `DeletePurchaseRequestItemById`(IN p_id INT)
BEGIN
    DELETE FROM `purchaserequestitem` WHERE id = p_id;
    SELECT ROW_COUNT() AS deleted_rows;
END$$

-- 18. GetMainBudgetIdByProgramBudget
DROP PROCEDURE IF EXISTS `GetMainBudgetIdByProgramBudget`$$
CREATE PROCEDURE `GetMainBudgetIdByProgramBudget`(IN p_program_budget_id INT)
BEGIN
    SELECT main_budget_id FROM `program_budgets` WHERE id = p_program_budget_id LIMIT 1;
END$$

-- 19. GetPurchaseRequestDetail
DROP PROCEDURE IF EXISTS `GetPurchaseRequestDetail`$$
CREATE PROCEDURE `GetPurchaseRequestDetail`(IN p_id INT)
BEGIN
    SELECT pr.id, pr.pr_number, pr.pr_date, pr.purpose, pr.total_amount, pr.status,
           pr.department_id, pr.requested_by, pr.program_budget_id,
           d.department_name,
           ua.username AS requested_by_username,
           pm.first_name, pm.last_name
    FROM `purchaserequest` pr
    LEFT JOIN `department` d ON pr.department_id = d.id
    LEFT JOIN `user_accounts` ua ON pr.requested_by = ua.id
    LEFT JOIN `people_master` pm ON ua.people_master_id = pm.id
    WHERE pr.id = p_id;

    SELECT pri.id, pri.purchase_request_id, pri.quantity, pri.estimated_unit_cost,
           pri.total_cost, pri.remarks, pri.unit_id, pri.budget_item_id,
           mti.item_code, mti.item_name, mti.item_description,
           u.unit_name, u.unit_abbreviation
    FROM `purchaserequestitem` pri
    LEFT JOIN `mastertransactionitem` mti ON pri.master_transaction_item_id = mti.id
    LEFT JOIN `units` u ON pri.unit_id = u.id
    WHERE pri.purchase_request_id = p_id;
END$$

-- 20. RecalculateMainBudgetTotals
DROP PROCEDURE IF EXISTS `RecalculateMainBudgetTotals`$$
CREATE PROCEDURE `RecalculateMainBudgetTotals`(IN p_main_budget_id INT)
BEGIN
    UPDATE `main_budgets` mb
    SET mb.total_amount = IFNULL((
            SELECT SUM(pb.total_amount) FROM `program_budgets` pb WHERE pb.main_budget_id = mb.id
        ), 0),
        mb.obligated_amount = IFNULL((
            SELECT SUM(pb.obligated_amount) FROM `program_budgets` pb WHERE pb.main_budget_id = mb.id
        ), 0),
        mb.utilized_amount = IFNULL((
            SELECT SUM(pb.utilized_amount) FROM `program_budgets` pb WHERE pb.main_budget_id = mb.id
        ), 0),
        mb.updated_at = NOW()
    WHERE mb.id = p_main_budget_id;
    SELECT ROW_COUNT() AS updated_rows;
END$$

-- 21. DeletePurchaseRequestItemsByRequestId
DROP PROCEDURE IF EXISTS `DeletePurchaseRequestItemsByRequestId`$$
CREATE PROCEDURE `DeletePurchaseRequestItemsByRequestId`(IN p_purchase_request_id INT)
BEGIN
    DELETE FROM `purchaserequestitem` WHERE purchase_request_id = p_purchase_request_id;
    SELECT ROW_COUNT() AS deleted_rows;
END$$

-- 22. RecalculateProgramBudgetTotals
DROP PROCEDURE IF EXISTS `RecalculateProgramBudgetTotals`$$
CREATE PROCEDURE `RecalculateProgramBudgetTotals`(IN p_program_budget_id INT)
BEGIN
    UPDATE `program_budgets` pb
    SET pb.total_amount = IFNULL((
            SELECT SUM(bi.item_amount) FROM `budget_items` bi WHERE bi.program_budget_id = pb.id
        ), 0),
        pb.obligated_amount = IFNULL((
            SELECT SUM(bi.obligated_amount) FROM `budget_items` bi WHERE bi.program_budget_id = pb.id
        ), 0),
        pb.utilized_amount = IFNULL((
            SELECT SUM(bi.utilized_amount) FROM `budget_items` bi WHERE bi.program_budget_id = pb.id
        ), 0),
        pb.updated_at = NOW()
    WHERE pb.id = p_program_budget_id;
    SELECT ROW_COUNT() AS updated_rows;
END$$

-- 23. InsertOrUpdatePurchaseRequest
DROP PROCEDURE IF EXISTS `InsertOrUpdatePurchaseRequest`$$
CREATE PROCEDURE `InsertOrUpdatePurchaseRequest`(
    IN p_id INT,
    IN p_pr_number VARCHAR(100),
    IN p_pr_date DATE,
    IN p_department_id INT,
    IN p_requested_by INT,
    IN p_purpose LONGTEXT,
    IN p_total_amount DECIMAL(18,2),
    IN p_status VARCHAR(50),
    IN p_program_budget_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error in InsertOrUpdatePurchaseRequest';
    END;
    START TRANSACTION;
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `purchaserequest` (pr_number, pr_date, department_id, requested_by, purpose, total_amount, status, program_budget_id, created_at, updated_at)
        VALUES (p_pr_number, p_pr_date, p_department_id, p_requested_by, p_purpose, p_total_amount, p_status, p_program_budget_id, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `purchaserequest`
        SET pr_number = p_pr_number, pr_date = p_pr_date, department_id = p_department_id,
            requested_by = p_requested_by, purpose = p_purpose, total_amount = p_total_amount,
            status = p_status, program_budget_id = p_program_budget_id, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
    COMMIT;
END$$

-- 24. GetDepartmentBudgetSummary
DROP PROCEDURE IF EXISTS `GetDepartmentBudgetSummary`$$
CREATE PROCEDURE `GetDepartmentBudgetSummary`(
    IN p_department_id INT,
    IN p_fiscal_year INT
)
BEGIN
    SELECT d.id AS department_id, d.department_name, d.department_code,
           p_fiscal_year AS fiscal_year,
           IFNULL(SUM(pb.total_amount), 0)     AS total_budget,
           IFNULL(SUM(pb.obligated_amount), 0) AS total_obligated,
           IFNULL(SUM(pb.utilized_amount), 0)  AS total_utilized,
           IFNULL(SUM(pb.total_amount), 0) - IFNULL(SUM(pb.obligated_amount), 0) AS available_budget
    FROM `department` d
    LEFT JOIN `program_budgets` pb ON pb.department_id = d.id AND pb.fiscal_year = p_fiscal_year
    WHERE (p_department_id IS NULL OR d.id = p_department_id)
    GROUP BY d.id, d.department_name, d.department_code;
END$$

-- 25. InsertOrUpdatePurchaseRequestItem
DROP PROCEDURE IF EXISTS `InsertOrUpdatePurchaseRequestItem`$$
CREATE PROCEDURE `InsertOrUpdatePurchaseRequestItem`(
    IN p_id INT,
    IN p_purchase_request_id INT,
    IN p_master_transaction_item_id INT,
    IN p_quantity DECIMAL(18,4),
    IN p_estimated_unit_cost DECIMAL(18,2),
    IN p_total_cost DECIMAL(18,2),
    IN p_unit_id INT,
    IN p_budget_item_id BIGINT,
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `purchaserequestitem` (purchase_request_id, master_transaction_item_id, quantity, estimated_unit_cost, total_cost, unit_id, budget_item_id, remarks)
        VALUES (p_purchase_request_id, p_master_transaction_item_id, p_quantity, p_estimated_unit_cost, p_total_cost, p_unit_id, p_budget_item_id, p_remarks);
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `purchaserequestitem`
        SET purchase_request_id = p_purchase_request_id,
            master_transaction_item_id = p_master_transaction_item_id,
            quantity = p_quantity, estimated_unit_cost = p_estimated_unit_cost,
            total_cost = p_total_cost, unit_id = p_unit_id,
            budget_item_id = p_budget_item_id, remarks = p_remarks
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 26. DeleteDisbursementVoucherDetailById
DROP PROCEDURE IF EXISTS `DeleteDisbursementVoucherDetailById`$$
CREATE PROCEDURE `DeleteDisbursementVoucherDetailById`(IN p_id INT)
BEGIN
    DELETE FROM `disbursement_voucher_detail` WHERE id = p_id;
    SELECT ROW_COUNT() AS deleted_rows;
END$$

-- 27. GetMainBudgetDepartments
DROP PROCEDURE IF EXISTS `GetMainBudgetDepartments`$$
CREATE PROCEDURE `GetMainBudgetDepartments`(IN p_fiscal_year INT)
BEGIN
    SELECT mb.id AS main_budget_id, mb.fiscal_year, mb.total_amount, mb.status,
           d.id AS department_id, d.department_name, d.department_code
    FROM `main_budgets` mb
    LEFT JOIN `department` d ON mb.department_id = d.id
    WHERE (p_fiscal_year IS NULL OR mb.fiscal_year = p_fiscal_year)
    ORDER BY d.department_name;
END$$

-- 28. GetDisbursementVoucherDetail
DROP PROCEDURE IF EXISTS `GetDisbursementVoucherDetail`$$
CREATE PROCEDURE `GetDisbursementVoucherDetail`(IN p_id INT)
BEGIN
    SELECT dv.id, dv.dv_number, dv.dv_date, dv.payee, dv.fund_cluster,
           dv.particulars, dv.total_amount, dv.status
    FROM `disbursement_voucher` dv
    WHERE dv.id = p_id;

    SELECT dvd.id, dvd.disbursement_voucher_id, dvd.uacs_code, dvd.amount,
           dvd.budget_item_id, dvd.remarks,
           u.uacs_name
    FROM `disbursement_voucher_detail` dvd
    LEFT JOIN `uacs` u ON dvd.uacs_code = u.uacs_code
    WHERE dvd.disbursement_voucher_id = p_id;
END$$

-- 29. InsertOrUpdateDisbursementVoucherDetail
DROP PROCEDURE IF EXISTS `InsertOrUpdateDisbursementVoucherDetail`$$
CREATE PROCEDURE `InsertOrUpdateDisbursementVoucherDetail`(
    IN p_id INT,
    IN p_disbursement_voucher_id INT,
    IN p_uacs_code VARCHAR(50),
    IN p_amount DECIMAL(18,2),
    IN p_budget_item_id BIGINT,
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `disbursement_voucher_detail` (disbursement_voucher_id, uacs_code, amount, budget_item_id, remarks)
        VALUES (p_disbursement_voucher_id, p_uacs_code, p_amount, p_budget_item_id, p_remarks);
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `disbursement_voucher_detail`
        SET disbursement_voucher_id = p_disbursement_voucher_id, uacs_code = p_uacs_code,
            amount = p_amount, budget_item_id = p_budget_item_id, remarks = p_remarks
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 30. GetDisbursementVoucherItemIdsByVoucherId
DROP PROCEDURE IF EXISTS `GetDisbursementVoucherItemIdsByVoucherId`$$
CREATE PROCEDURE `GetDisbursementVoucherItemIdsByVoucherId`(IN p_voucher_id INT)
BEGIN
    SELECT id FROM `disbursement_voucher_detail` WHERE disbursement_voucher_id = p_voucher_id;
END$$

-- 31. GetInventoryMovements
DROP PROCEDURE IF EXISTS `GetInventoryMovements`$$
CREATE PROCEDURE `GetInventoryMovements`(
    IN p_master_transaction_item_id INT,
    IN p_date_from DATE,
    IN p_date_to DATE
)
BEGIN
    SELECT ij.id, ij.master_transaction_item_id, ij.movement_type, ij.quantity,
           ij.unit_id, ij.reference_id, ij.reference_type, ij.journal_date, ij.remarks,
           mti.item_code, mti.item_name,
           u.unit_name
    FROM `inventory_journal` ij
    LEFT JOIN `mastertransactionitem` mti ON ij.master_transaction_item_id = mti.id
    LEFT JOIN `units` u ON ij.unit_id = u.id
    WHERE (p_master_transaction_item_id IS NULL OR ij.master_transaction_item_id = p_master_transaction_item_id)
      AND (p_date_from IS NULL OR DATE(ij.journal_date) >= p_date_from)
      AND (p_date_to IS NULL OR DATE(ij.journal_date) <= p_date_to)
    ORDER BY ij.journal_date DESC;
END$$

-- 32. AddEditApprover
DROP PROCEDURE IF EXISTS `AddEditApprover`$$
CREATE PROCEDURE `AddEditApprover`(
    IN p_id INT,
    IN p_department_id INT,
    IN p_program_budget_id INT,
    IN p_user_account_id INT,
    IN p_approver_level INT,
    IN p_approval_type VARCHAR(50),
    IN p_is_active TINYINT(1)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `approvers` (department_id, program_budget_id, user_account_id, approver_level, approval_type, is_active, created_at, updated_at)
        VALUES (p_department_id, p_program_budget_id, p_user_account_id, p_approver_level, p_approval_type, p_is_active, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `approvers`
        SET department_id = p_department_id, program_budget_id = p_program_budget_id,
            user_account_id = p_user_account_id, approver_level = p_approver_level,
            approval_type = p_approval_type, is_active = p_is_active, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 33. InsertOrUpdateDisbursementVoucher
DROP PROCEDURE IF EXISTS `InsertOrUpdateDisbursementVoucher`$$
CREATE PROCEDURE `InsertOrUpdateDisbursementVoucher`(
    IN p_id INT,
    IN p_dv_number VARCHAR(100),
    IN p_dv_date DATE,
    IN p_payee VARCHAR(255),
    IN p_fund_cluster VARCHAR(50),
    IN p_particulars LONGTEXT,
    IN p_total_amount DECIMAL(18,2),
    IN p_status VARCHAR(50)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error in InsertOrUpdateDisbursementVoucher';
    END;
    START TRANSACTION;
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `disbursement_voucher` (dv_number, dv_date, payee, fund_cluster, particulars, total_amount, status, created_at, updated_at)
        VALUES (p_dv_number, p_dv_date, p_payee, p_fund_cluster, p_particulars, p_total_amount, p_status, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `disbursement_voucher`
        SET dv_number = p_dv_number, dv_date = p_dv_date, payee = p_payee,
            fund_cluster = p_fund_cluster, particulars = p_particulars,
            total_amount = p_total_amount, status = p_status, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
    COMMIT;
END$$

-- 34. GetProjects
DROP PROCEDURE IF EXISTS `GetProjects`$$
CREATE PROCEDURE `GetProjects`(IN p_department_id INT, IN p_status VARCHAR(50))
BEGIN
    SELECT p.id, p.project_name, p.project_code, p.description,
           p.StartDate, p.Duration, p.EndDate, p.department_id,
           p.status, p.created_at, p.updated_at,
           d.department_name
    FROM `project` p
    LEFT JOIN `department` d ON p.department_id = d.id
    WHERE (p_department_id IS NULL OR p.department_id = p_department_id)
      AND (p_status IS NULL OR p.status = p_status)
    ORDER BY p.StartDate DESC;
END$$

-- 35. GetProjectTasks
DROP PROCEDURE IF EXISTS `GetProjectTasks`$$
CREATE PROCEDURE `GetProjectTasks`(IN p_project_id INT)
BEGIN
    SELECT pt.id, pt.project_id, pt.task_name, pt.description,
           pt.StartDate, pt.Duration, pt.EndDate, pt.IsMilestone,
           pt.parent_task_id, pt.assigned_to, pt.status,
           ua.username AS assigned_to_username,
           pm.first_name, pm.last_name
    FROM `projecttask` pt
    LEFT JOIN `user_accounts` ua ON pt.assigned_to = ua.id
    LEFT JOIN `people_master` pm ON ua.people_master_id = pm.id
    WHERE pt.project_id = p_project_id
    ORDER BY pt.StartDate, pt.id;
END$$

-- 36. GetMainBudgetItems
DROP PROCEDURE IF EXISTS `GetMainBudgetItems`$$
CREATE PROCEDURE `GetMainBudgetItems`(IN p_main_budget_id INT)
BEGIN
    SELECT bi.id, bi.program_budget_id, bi.transaction_item_id,
           bi.item_amount, bi.obligated_amount, bi.utilized_amount, bi.remarks,
           mti.item_code, mti.item_name, mti.item_description,
           u.unit_name, u.unit_abbreviation,
           pb.fiscal_year, p.program_name
    FROM `budget_items` bi
    LEFT JOIN `mastertransactionitem` mti ON bi.transaction_item_id = mti.id
    LEFT JOIN `units` u ON mti.unit_id = u.id
    LEFT JOIN `program_budgets` pb ON bi.program_budget_id = pb.id
    LEFT JOIN `programs` p ON pb.program_id = p.id
    WHERE pb.main_budget_id = p_main_budget_id
    ORDER BY p.program_name, mti.item_name;
END$$

-- 37. DeleteAllItemUnitConversions
DROP PROCEDURE IF EXISTS `DeleteAllItemUnitConversions`$$
CREATE PROCEDURE `DeleteAllItemUnitConversions`(IN p_master_transaction_item_id INT)
BEGIN
    DELETE FROM `unit_conversion` WHERE master_transaction_item_id = p_master_transaction_item_id;
    SELECT ROW_COUNT() AS deleted_rows;
END$$

-- 38. GetInventoryAgingSummary
DROP PROCEDURE IF EXISTS `GetInventoryAgingSummary`$$
CREATE PROCEDURE `GetInventoryAgingSummary`()
BEGIN
    SELECT mti.id AS master_transaction_item_id, mti.item_code, mti.item_name,
           IFNULL(SUM(CASE WHEN DATEDIFF(NOW(), ij.journal_date) <= 30 THEN ij.quantity ELSE 0 END), 0)  AS qty_0_30,
           IFNULL(SUM(CASE WHEN DATEDIFF(NOW(), ij.journal_date) BETWEEN 31 AND 60 THEN ij.quantity ELSE 0 END), 0) AS qty_31_60,
           IFNULL(SUM(CASE WHEN DATEDIFF(NOW(), ij.journal_date) BETWEEN 61 AND 90 THEN ij.quantity ELSE 0 END), 0) AS qty_61_90,
           IFNULL(SUM(CASE WHEN DATEDIFF(NOW(), ij.journal_date) > 90 THEN ij.quantity ELSE 0 END), 0) AS qty_over_90,
           IFNULL(SUM(ij.quantity), 0) AS total_qty
    FROM `mastertransactionitem` mti
    LEFT JOIN `inventory_journal` ij ON ij.master_transaction_item_id = mti.id
    WHERE mti.is_active = 1
    GROUP BY mti.id, mti.item_code, mti.item_name;
END$$

-- 39. AddEditUserLevel
DROP PROCEDURE IF EXISTS `AddEditUserLevel`$$
CREATE PROCEDURE `AddEditUserLevel`(
    IN p_id INT,
    IN p_level_name VARCHAR(100),
    IN p_description LONGTEXT,
    IN p_permissions LONGTEXT,
    IN p_is_active TINYINT(1)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `user_level` (level_name, description, permissions, is_active, created_at, updated_at)
        VALUES (p_level_name, p_description, p_permissions, p_is_active, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `user_level`
        SET level_name = p_level_name, description = p_description,
            permissions = p_permissions, is_active = p_is_active, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 40. GetItemUnitConversions
DROP PROCEDURE IF EXISTS `GetItemUnitConversions`$$
CREATE PROCEDURE `GetItemUnitConversions`(IN p_master_transaction_item_id INT)
BEGIN
    SELECT uc.id, uc.from_unit_id, uc.to_unit_id, uc.master_transaction_item_id,
           uc.conversion_factor, uc.is_active,
           fu.unit_name AS from_unit_name, fu.unit_abbreviation AS from_unit_abbr,
           tu.unit_name AS to_unit_name, tu.unit_abbreviation AS to_unit_abbr
    FROM `unit_conversion` uc
    LEFT JOIN `units` fu ON uc.from_unit_id = fu.id
    LEFT JOIN `units` tu ON uc.to_unit_id = tu.id
    WHERE uc.master_transaction_item_id = p_master_transaction_item_id
      AND uc.is_active = 1;
END$$

-- 41. GetInventoryAgingTabular
DROP PROCEDURE IF EXISTS `GetInventoryAgingTabular`$$
CREATE PROCEDURE `GetInventoryAgingTabular`()
BEGIN
    SELECT mti.id, mti.item_code, mti.item_name,
           ij.journal_date, ij.movement_type, ij.quantity,
           DATEDIFF(NOW(), ij.journal_date) AS days_old,
           u.unit_name
    FROM `mastertransactionitem` mti
    LEFT JOIN `inventory_journal` ij ON ij.master_transaction_item_id = mti.id
    LEFT JOIN `units` u ON ij.unit_id = u.id
    WHERE mti.is_active = 1
    ORDER BY mti.item_name, ij.journal_date;
END$$

-- 42. GetBudgetItems
DROP PROCEDURE IF EXISTS `GetBudgetItems`$$
CREATE PROCEDURE `GetBudgetItems`(IN p_program_budget_id BIGINT)
BEGIN
    SELECT bi.id, bi.program_budget_id, bi.transaction_item_id,
           bi.item_amount, bi.obligated_amount, bi.utilized_amount, bi.remarks,
           mti.item_code, mti.item_name, mti.item_description,
           u.unit_name, u.unit_abbreviation
    FROM `budget_items` bi
    LEFT JOIN `mastertransactionitem` mti ON bi.transaction_item_id = mti.id
    LEFT JOIN `units` u ON mti.unit_id = u.id
    WHERE bi.program_budget_id = p_program_budget_id
    ORDER BY mti.item_name;
END$$

-- 43. GetMasterItemsForConversion
DROP PROCEDURE IF EXISTS `GetMasterItemsForConversion`$$
CREATE PROCEDURE `GetMasterItemsForConversion`()
BEGIN
    SELECT id, item_code, item_name, item_description, unit_id
    FROM `mastertransactionitem`
    WHERE is_active = 1
    ORDER BY item_name;
END$$

-- 44. AddEditBudgetItem
DROP PROCEDURE IF EXISTS `AddEditBudgetItem`$$
CREATE PROCEDURE `AddEditBudgetItem`(
    IN p_id BIGINT,
    IN p_program_budget_id BIGINT,
    IN p_transaction_item_id BIGINT,
    IN p_item_amount DECIMAL(18,2),
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `budget_items` (program_budget_id, transaction_item_id, item_amount, obligated_amount, utilized_amount, remarks, created_at, updated_at)
        VALUES (p_program_budget_id, p_transaction_item_id, p_item_amount, 0, 0, p_remarks, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `budget_items`
        SET program_budget_id = p_program_budget_id,
            transaction_item_id = p_transaction_item_id,
            item_amount = p_item_amount,
            remarks = p_remarks,
            updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 45. GetUserLevels
DROP PROCEDURE IF EXISTS `GetUserLevels`$$
CREATE PROCEDURE `GetUserLevels`()
BEGIN
    SELECT id, level_name, description, permissions, is_active, created_at, updated_at
    FROM `user_level`
    WHERE is_active = 1
    ORDER BY level_name;
END$$

-- 46. DeleteItemUnitConversionByUnits
DROP PROCEDURE IF EXISTS `DeleteItemUnitConversionByUnits`$$
CREATE PROCEDURE `DeleteItemUnitConversionByUnits`(
    IN p_master_transaction_item_id INT,
    IN p_from_unit_id INT,
    IN p_to_unit_id INT
)
BEGIN
    DELETE FROM `unit_conversion`
    WHERE master_transaction_item_id = p_master_transaction_item_id
      AND from_unit_id = p_from_unit_id
      AND to_unit_id = p_to_unit_id;
    SELECT ROW_COUNT() AS deleted_rows;
END$$

-- 47. GetUnitsForConversion
DROP PROCEDURE IF EXISTS `GetUnitsForConversion`$$
CREATE PROCEDURE `GetUnitsForConversion`()
BEGIN
    SELECT id, unit_name, unit_abbreviation FROM `units` WHERE is_active = 1 ORDER BY unit_name;
END$$

-- 48. GetUserAccountLevels
DROP PROCEDURE IF EXISTS `GetUserAccountLevels`$$
CREATE PROCEDURE `GetUserAccountLevels`()
BEGIN
    SELECT ua.id, ua.username, ua.email, ua.is_active,
           ul.id AS level_id, ul.level_name, ul.permissions
    FROM `user_accounts` ua
    LEFT JOIN `user_level` ul ON ua.user_level_id = ul.id
    WHERE ua.is_active = 1
    ORDER BY ul.level_name, ua.username;
END$$

-- 49. InsertItemUnitConversion
DROP PROCEDURE IF EXISTS `InsertItemUnitConversion`$$
CREATE PROCEDURE `InsertItemUnitConversion`(
    IN p_master_transaction_item_id INT,
    IN p_from_unit_id INT,
    IN p_to_unit_id INT,
    IN p_conversion_factor DECIMAL(18,6)
)
BEGIN
    INSERT INTO `unit_conversion` (from_unit_id, to_unit_id, master_transaction_item_id, conversion_factor, is_active, created_at, updated_at)
    VALUES (p_from_unit_id, p_to_unit_id, p_master_transaction_item_id, p_conversion_factor, 1, NOW(), NOW())
    ON DUPLICATE KEY UPDATE conversion_factor = p_conversion_factor, updated_at = NOW();
    SELECT LAST_INSERT_ID() AS new_id;
END$$

-- 50. GetPeopleData
DROP PROCEDURE IF EXISTS `GetPeopleData`$$
CREATE PROCEDURE `GetPeopleData`(IN p_person_type VARCHAR(50))
BEGIN
    SELECT id, first_name, middle_name, last_name, contact_person,
           phone_number, email, address, person_type, is_active
    FROM `people_master`
    WHERE (p_person_type IS NULL OR person_type = p_person_type)
      AND is_active = 1
    ORDER BY last_name, first_name;
END$$


-- 51. GetBidEvents
DROP PROCEDURE IF EXISTS `GetBidEvents`$$
CREATE PROCEDURE `GetBidEvents`(IN p_status VARCHAR(50))
BEGIN
    SELECT id, reference_number, title, description, procurement_mode,
           category, approved_budget, bid_date, award_date, status, created_at, updated_at
    FROM `bid_events`
    WHERE (p_status IS NULL OR status = p_status)
    ORDER BY bid_date DESC;
END$$

-- 52. AddEditBankAccount
DROP PROCEDURE IF EXISTS `AddEditBankAccount`$$
CREATE PROCEDURE `AddEditBankAccount`(
    IN p_id INT,
    IN p_bank_name VARCHAR(255),
    IN p_account_number VARCHAR(100),
    IN p_account_name VARCHAR(255),
    IN p_account_type VARCHAR(50),
    IN p_branch VARCHAR(255),
    IN p_swift_code VARCHAR(50),
    IN p_is_active TINYINT(1)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `bank_accounts` (bank_name, account_number, account_name, account_type, branch, swift_code, is_active, created_at, updated_at)
        VALUES (p_bank_name, p_account_number, p_account_name, p_account_type, p_branch, p_swift_code, p_is_active, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `bank_accounts`
        SET bank_name = p_bank_name, account_number = p_account_number,
            account_name = p_account_name, account_type = p_account_type,
            branch = p_branch, swift_code = p_swift_code,
            is_active = p_is_active, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 53. AddEditFundingSource
DROP PROCEDURE IF EXISTS `AddEditFundingSource`$$
CREATE PROCEDURE `AddEditFundingSource`(
    IN p_id INT,
    IN p_source_name VARCHAR(255),
    IN p_source_code VARCHAR(50),
    IN p_description LONGTEXT,
    IN p_is_active TINYINT(1)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `funding_sources` (source_name, source_code, description, is_active, created_at, updated_at)
        VALUES (p_source_name, p_source_code, p_description, p_is_active, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `funding_sources`
        SET source_name = p_source_name, source_code = p_source_code,
            description = p_description, is_active = p_is_active, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 54. GetPurchaseRequestList
DROP PROCEDURE IF EXISTS `GetPurchaseRequestList`$$
CREATE PROCEDURE `GetPurchaseRequestList`(
    IN p_department_id INT,
    IN p_status VARCHAR(50),
    IN p_page INT,
    IN p_page_size INT
)
BEGIN
    DECLARE v_offset INT;
    SET v_offset = (IFNULL(p_page, 1) - 1) * IFNULL(p_page_size, 20);

    SELECT SQL_CALC_FOUND_ROWS
           pr.id, pr.pr_number, pr.pr_date, pr.total_amount, pr.status, pr.purpose,
           d.department_name,
           pm.first_name, pm.last_name,
           ua.username AS requested_by_username
    FROM `purchaserequest` pr
    LEFT JOIN `department` d ON pr.department_id = d.id
    LEFT JOIN `user_accounts` ua ON pr.requested_by = ua.id
    LEFT JOIN `people_master` pm ON ua.people_master_id = pm.id
    WHERE (p_department_id IS NULL OR pr.department_id = p_department_id)
      AND (p_status IS NULL OR pr.status = p_status)
    ORDER BY pr.pr_date DESC
    LIMIT IFNULL(p_page_size, 20) OFFSET v_offset;

    SELECT FOUND_ROWS() AS total_count;
END$$

-- 55. AddEditBidEvent
DROP PROCEDURE IF EXISTS `AddEditBidEvent`$$
CREATE PROCEDURE `AddEditBidEvent`(
    IN p_id INT,
    IN p_reference_number VARCHAR(100),
    IN p_title VARCHAR(500),
    IN p_description LONGTEXT,
    IN p_procurement_mode VARCHAR(100),
    IN p_category VARCHAR(100),
    IN p_approved_budget DECIMAL(18,2),
    IN p_bid_date DATE,
    IN p_award_date DATE,
    IN p_status VARCHAR(50)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `bid_events` (reference_number, title, description, procurement_mode, category, approved_budget, bid_date, award_date, status, created_at, updated_at)
        VALUES (p_reference_number, p_title, p_description, p_procurement_mode, p_category, p_approved_budget, p_bid_date, p_award_date, p_status, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `bid_events`
        SET reference_number = p_reference_number, title = p_title, description = p_description,
            procurement_mode = p_procurement_mode, category = p_category,
            approved_budget = p_approved_budget, bid_date = p_bid_date,
            award_date = p_award_date, status = p_status, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 56. InsertPaymentTransaction
DROP PROCEDURE IF EXISTS `InsertPaymentTransaction`$$
CREATE PROCEDURE `InsertPaymentTransaction`(
    IN p_payment_id INT,
    IN p_transaction_type VARCHAR(50),
    IN p_amount DECIMAL(18,2),
    IN p_transaction_date DATETIME,
    IN p_reference_number VARCHAR(100),
    IN p_remarks LONGTEXT
)
BEGIN
    INSERT INTO `payment_transaction` (payment_id, transaction_type, amount, transaction_date, reference_number, remarks)
    VALUES (p_payment_id, p_transaction_type, p_amount, p_transaction_date, p_reference_number, p_remarks);
    SELECT LAST_INSERT_ID() AS new_id;
END$$

-- 57. GetDepartmentProgramBudgetDetail
DROP PROCEDURE IF EXISTS `GetDepartmentProgramBudgetDetail`$$
CREATE PROCEDURE `GetDepartmentProgramBudgetDetail`(IN p_program_budget_id INT)
BEGIN
    SELECT pb.id, pb.program_id, pb.fiscal_year, pb.department_id,
           pb.total_amount, pb.obligated_amount, pb.utilized_amount,
           pb.funding_source_id, pb.main_budget_id, pb.status,
           p.program_name, p.program_code,
           d.department_name, d.department_code,
           fs.source_name AS funding_source_name
    FROM `program_budgets` pb
    LEFT JOIN `programs` p ON pb.program_id = p.id
    LEFT JOIN `department` d ON pb.department_id = d.id
    LEFT JOIN `funding_sources` fs ON pb.funding_source_id = fs.id
    WHERE pb.id = p_program_budget_id;

    SELECT bi.id, bi.transaction_item_id, bi.item_amount, bi.obligated_amount, bi.utilized_amount, bi.remarks,
           mti.item_code, mti.item_name, u.unit_name
    FROM `budget_items` bi
    LEFT JOIN `mastertransactionitem` mti ON bi.transaction_item_id = mti.id
    LEFT JOIN `units` u ON mti.unit_id = u.id
    WHERE bi.program_budget_id = p_program_budget_id;
END$$

-- 58. ProcessProgramBudgetImpact
DROP PROCEDURE IF EXISTS `ProcessProgramBudgetImpact`$$
CREATE PROCEDURE `ProcessProgramBudgetImpact`(
    IN p_program_budget_id INT,
    IN p_amount DECIMAL(18,2),
    IN p_impact_type VARCHAR(50)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error in ProcessProgramBudgetImpact';
    END;
    START TRANSACTION;
    IF p_impact_type = 'OBLIGATE' THEN
        UPDATE `program_budgets` SET obligated_amount = obligated_amount + p_amount, updated_at = NOW() WHERE id = p_program_budget_id;
    ELSEIF p_impact_type = 'UTILIZE' THEN
        UPDATE `program_budgets` SET utilized_amount = utilized_amount + p_amount, updated_at = NOW() WHERE id = p_program_budget_id;
    ELSEIF p_impact_type = 'RELEASE' THEN
        UPDATE `program_budgets` SET obligated_amount = GREATEST(0, obligated_amount - p_amount), updated_at = NOW() WHERE id = p_program_budget_id;
    END IF;
    COMMIT;
    SELECT ROW_COUNT() AS affected_rows;
END$$

-- 59. DeletePurchaseOrderItemById
DROP PROCEDURE IF EXISTS `DeletePurchaseOrderItemById`$$
CREATE PROCEDURE `DeletePurchaseOrderItemById`(IN p_id INT)
BEGIN
    DELETE FROM `purchaseorderitem` WHERE id = p_id;
    SELECT ROW_COUNT() AS deleted_rows;
END$$

-- 60. UpdatePaymentTransaction
DROP PROCEDURE IF EXISTS `UpdatePaymentTransaction`$$
CREATE PROCEDURE `UpdatePaymentTransaction`(
    IN p_id INT,
    IN p_transaction_type VARCHAR(50),
    IN p_amount DECIMAL(18,2),
    IN p_transaction_date DATETIME,
    IN p_reference_number VARCHAR(100),
    IN p_remarks LONGTEXT
)
BEGIN
    UPDATE `payment_transaction`
    SET transaction_type = p_transaction_type, amount = p_amount,
        transaction_date = p_transaction_date, reference_number = p_reference_number,
        remarks = p_remarks
    WHERE id = p_id;
    SELECT ROW_COUNT() AS updated_rows;
END$$

-- 61. DeleteBudgetItems
DROP PROCEDURE IF EXISTS `DeleteBudgetItems`$$
CREATE PROCEDURE `DeleteBudgetItems`(IN p_program_budget_id BIGINT)
BEGIN
    DELETE FROM `budget_items` WHERE program_budget_id = p_program_budget_id;
    SELECT ROW_COUNT() AS deleted_rows;
END$$

-- 62. GetPurchaseOrderList
DROP PROCEDURE IF EXISTS `GetPurchaseOrderList`$$
CREATE PROCEDURE `GetPurchaseOrderList`(
    IN p_supplier_id INT,
    IN p_status VARCHAR(50),
    IN p_page INT,
    IN p_page_size INT
)
BEGIN
    DECLARE v_offset INT;
    SET v_offset = (IFNULL(p_page, 1) - 1) * IFNULL(p_page_size, 20);
    SELECT SQL_CALC_FOUND_ROWS
           po.id, po.po_number, po.po_date, po.total_amount, po.status, po.remarks,
           s.supplier_name, pr.pr_number
    FROM `purchaseorder` po
    LEFT JOIN `supplier` s ON po.supplier_id = s.id
    LEFT JOIN `purchaserequest` pr ON po.purchase_request_id = pr.id
    WHERE (p_supplier_id IS NULL OR po.supplier_id = p_supplier_id)
      AND (p_status IS NULL OR po.status = p_status)
    ORDER BY po.po_date DESC
    LIMIT IFNULL(p_page_size, 20) OFFSET v_offset;
    SELECT FOUND_ROWS() AS total_count;
END$$

-- 63. AddEditUser
DROP PROCEDURE IF EXISTS `AddEditUser`$$
CREATE PROCEDURE `AddEditUser`(
    IN p_id INT,
    IN p_username VARCHAR(255),
    IN p_password VARCHAR(500),
    IN p_email VARCHAR(255),
    IN p_people_master_id INT,
    IN p_user_level_id INT,
    IN p_department_id INT,
    IN p_is_active TINYINT(1)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `user_accounts` (username, password, email, people_master_id, user_level_id, department_id, is_active, created_at, updated_at)
        VALUES (p_username, p_password, p_email, p_people_master_id, p_user_level_id, p_department_id, p_is_active, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `user_accounts`
        SET username = p_username, email = p_email,
            people_master_id = p_people_master_id, user_level_id = p_user_level_id,
            department_id = p_department_id, is_active = p_is_active, updated_at = NOW()
        WHERE id = p_id;
        IF p_password IS NOT NULL AND p_password <> '' THEN
            UPDATE `user_accounts` SET password = p_password WHERE id = p_id;
        END IF;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 64. InsertBudgetItem
DROP PROCEDURE IF EXISTS `InsertBudgetItem`$$
CREATE PROCEDURE `InsertBudgetItem`(
    IN p_program_budget_id BIGINT,
    IN p_transaction_item_id BIGINT,
    IN p_item_amount DECIMAL(18,2),
    IN p_remarks LONGTEXT
)
BEGIN
    INSERT INTO `budget_items` (program_budget_id, transaction_item_id, item_amount, obligated_amount, utilized_amount, remarks, created_at, updated_at)
    VALUES (p_program_budget_id, p_transaction_item_id, p_item_amount, 0, 0, p_remarks, NOW(), NOW());
    SELECT LAST_INSERT_ID() AS new_id;
END$$

-- 65. AddEditProgramBudgetItem
DROP PROCEDURE IF EXISTS `AddEditProgramBudgetItem`$$
CREATE PROCEDURE `AddEditProgramBudgetItem`(
    IN p_id BIGINT,
    IN p_program_budget_id BIGINT,
    IN p_transaction_item_id BIGINT,
    IN p_item_amount DECIMAL(18,2),
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `budget_items` (program_budget_id, transaction_item_id, item_amount, obligated_amount, utilized_amount, remarks, created_at, updated_at)
        VALUES (p_program_budget_id, p_transaction_item_id, p_item_amount, 0, 0, p_remarks, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `budget_items`
        SET program_budget_id = p_program_budget_id, transaction_item_id = p_transaction_item_id,
            item_amount = p_item_amount, remarks = p_remarks, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 66. AddEditPeopleMaster
DROP PROCEDURE IF EXISTS `AddEditPeopleMaster`$$
CREATE PROCEDURE `AddEditPeopleMaster`(
    IN p_id INT,
    IN p_first_name VARCHAR(100),
    IN p_middle_name VARCHAR(100),
    IN p_last_name VARCHAR(100),
    IN p_contact_person VARCHAR(255),
    IN p_phone_number VARCHAR(50),
    IN p_email VARCHAR(255),
    IN p_address LONGTEXT,
    IN p_person_type VARCHAR(50),
    IN p_is_active TINYINT(1)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `people_master` (first_name, middle_name, last_name, contact_person, phone_number, email, address, person_type, is_active, created_at, updated_at)
        VALUES (p_first_name, p_middle_name, p_last_name, p_contact_person, p_phone_number, p_email, p_address, p_person_type, p_is_active, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `people_master`
        SET first_name = p_first_name, middle_name = p_middle_name, last_name = p_last_name,
            contact_person = p_contact_person, phone_number = p_phone_number, email = p_email,
            address = p_address, person_type = p_person_type, is_active = p_is_active, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 67. GetProgramBudgetsWithToken
DROP PROCEDURE IF EXISTS `GetProgramBudgetsWithToken`$$
CREATE PROCEDURE `GetProgramBudgetsWithToken`(
    IN p_token VARCHAR(500),
    IN p_fiscal_year INT,
    IN p_department_id INT
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `user_accounts` WHERE token = p_token AND token_expiry > NOW() AND is_active = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid or expired token';
    END IF;
    CALL GetProgramBudgets(p_fiscal_year, p_department_id, NULL);
END$$

-- 68. GetPurchaseOrderDetail
DROP PROCEDURE IF EXISTS `GetPurchaseOrderDetail`$$
CREATE PROCEDURE `GetPurchaseOrderDetail`(IN p_id INT)
BEGIN
    SELECT po.id, po.po_number, po.po_date, po.total_amount, po.status, po.remarks,
           s.supplier_name, s.contact_person AS supplier_contact,
           pr.pr_number, pr.pr_date
    FROM `purchaseorder` po
    LEFT JOIN `supplier` s ON po.supplier_id = s.id
    LEFT JOIN `purchaserequest` pr ON po.purchase_request_id = pr.id
    WHERE po.id = p_id;

    SELECT poi.id, poi.purchase_order_id, poi.quantity, poi.unit_price, poi.total_price,
           poi.received_quantity, poi.remarks, poi.unit_id,
           mti.item_code, mti.item_name, mti.item_description,
           u.unit_name, u.unit_abbreviation
    FROM `purchaseorderitem` poi
    LEFT JOIN `mastertransactionitem` mti ON poi.master_transaction_item_id = mti.id
    LEFT JOIN `units` u ON poi.unit_id = u.id
    WHERE poi.purchase_order_id = p_id;
END$$

-- 69. GetDepartmentProgramBudgetMasterItems
DROP PROCEDURE IF EXISTS `GetDepartmentProgramBudgetMasterItems`$$
CREATE PROCEDURE `GetDepartmentProgramBudgetMasterItems`(IN p_program_budget_id INT)
BEGIN
    SELECT DISTINCT mti.id, mti.item_code, mti.item_name, mti.item_description,
           mti.unit_price, mti.is_active,
           u.unit_name, u.unit_abbreviation,
           ic.category_name
    FROM `budget_items` bi
    INNER JOIN `mastertransactionitem` mti ON bi.transaction_item_id = mti.id
    LEFT JOIN `units` u ON mti.unit_id = u.id
    LEFT JOIN `item_category` ic ON mti.category_id = ic.id
    WHERE bi.program_budget_id = p_program_budget_id
    ORDER BY mti.item_name;
END$$

-- 70. UpdateProgramBudget
DROP PROCEDURE IF EXISTS `UpdateProgramBudget`$$
CREATE PROCEDURE `UpdateProgramBudget`(
    IN p_id INT,
    IN p_program_id INT,
    IN p_fiscal_year INT,
    IN p_department_id INT,
    IN p_total_amount DECIMAL(18,2),
    IN p_funding_source_id INT,
    IN p_main_budget_id INT,
    IN p_status VARCHAR(50)
)
BEGIN
    UPDATE `program_budgets`
    SET program_id = p_program_id, fiscal_year = p_fiscal_year, department_id = p_department_id,
        total_amount = p_total_amount, funding_source_id = p_funding_source_id,
        main_budget_id = p_main_budget_id, status = p_status, updated_at = NOW()
    WHERE id = p_id;
    SELECT ROW_COUNT() AS updated_rows;
END$$

-- 71. InsertPurchaseOrder
DROP PROCEDURE IF EXISTS `InsertPurchaseOrder`$$
CREATE PROCEDURE `InsertPurchaseOrder`(
    IN p_po_number VARCHAR(100),
    IN p_po_date DATE,
    IN p_supplier_id INT,
    IN p_total_amount DECIMAL(18,2),
    IN p_status VARCHAR(50),
    IN p_purchase_request_id INT,
    IN p_remarks LONGTEXT
)
BEGIN
    INSERT INTO `purchaseorder` (po_number, po_date, supplier_id, total_amount, status, purchase_request_id, remarks, created_at, updated_at)
    VALUES (p_po_number, p_po_date, p_supplier_id, p_total_amount, p_status, p_purchase_request_id, p_remarks, NOW(), NOW());
    SELECT LAST_INSERT_ID() AS new_id;
END$$

-- 72. GetDepartmentWithTotalAllocated
DROP PROCEDURE IF EXISTS `GetDepartmentWithTotalAllocated`$$
CREATE PROCEDURE `GetDepartmentWithTotalAllocated`(IN p_fiscal_year INT)
BEGIN
    SELECT d.id, d.department_name, d.department_code, d.is_active,
           IFNULL(SUM(pb.total_amount), 0)     AS total_allocated,
           IFNULL(SUM(pb.obligated_amount), 0) AS total_obligated,
           IFNULL(SUM(pb.utilized_amount), 0)  AS total_utilized
    FROM `department` d
    LEFT JOIN `program_budgets` pb ON pb.department_id = d.id AND pb.fiscal_year = p_fiscal_year
    WHERE d.is_active = 1
    GROUP BY d.id, d.department_name, d.department_code, d.is_active
    ORDER BY d.department_name;
END$$

-- 73. UpdatePurchaseOrder
DROP PROCEDURE IF EXISTS `UpdatePurchaseOrder`$$
CREATE PROCEDURE `UpdatePurchaseOrder`(
    IN p_id INT,
    IN p_po_number VARCHAR(100),
    IN p_po_date DATE,
    IN p_supplier_id INT,
    IN p_total_amount DECIMAL(18,2),
    IN p_status VARCHAR(50),
    IN p_purchase_request_id INT,
    IN p_remarks LONGTEXT
)
BEGIN
    UPDATE `purchaseorder`
    SET po_number = p_po_number, po_date = p_po_date, supplier_id = p_supplier_id,
        total_amount = p_total_amount, status = p_status,
        purchase_request_id = p_purchase_request_id, remarks = p_remarks, updated_at = NOW()
    WHERE id = p_id;
    SELECT ROW_COUNT() AS updated_rows;
END$$

-- 74. GetUserModulePermissions
DROP PROCEDURE IF EXISTS `GetUserModulePermissions`$$
CREATE PROCEDURE `GetUserModulePermissions`(IN p_user_account_id INT)
BEGIN
    SELECT ua.id, ua.username, ul.level_name, ul.permissions
    FROM `user_accounts` ua
    LEFT JOIN `user_level` ul ON ua.user_level_id = ul.id
    WHERE ua.id = p_user_account_id AND ua.is_active = 1;
END$$

-- 75. InsertOrUpdateCustomerPurchaseOrder
DROP PROCEDURE IF EXISTS `InsertOrUpdateCustomerPurchaseOrder`$$
CREATE PROCEDURE `InsertOrUpdateCustomerPurchaseOrder`(
    IN p_id INT,
    IN p_customer_id INT,
    IN p_po_number VARCHAR(100),
    IN p_po_date DATE,
    IN p_total_amount DECIMAL(18,2),
    IN p_status VARCHAR(50),
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `customer_purchase_order` (customer_id, po_number, po_date, total_amount, status, remarks, created_at, updated_at)
        VALUES (p_customer_id, p_po_number, p_po_date, p_total_amount, p_status, p_remarks, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `customer_purchase_order`
        SET customer_id = p_customer_id, po_number = p_po_number, po_date = p_po_date,
            total_amount = p_total_amount, status = p_status, remarks = p_remarks, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 76. GetMainBudgets
DROP PROCEDURE IF EXISTS `GetMainBudgets`$$
CREATE PROCEDURE `GetMainBudgets`(IN p_fiscal_year INT, IN p_department_id INT)
BEGIN
    SELECT mb.id, mb.fiscal_year, mb.total_amount, mb.obligated_amount,
           mb.utilized_amount, mb.status, mb.department_id,
           d.department_name, d.department_code
    FROM `main_budgets` mb
    LEFT JOIN `department` d ON mb.department_id = d.id
    WHERE (p_fiscal_year IS NULL OR mb.fiscal_year = p_fiscal_year)
      AND (p_department_id IS NULL OR mb.department_id = p_department_id)
    ORDER BY mb.fiscal_year DESC, d.department_name;
END$$

-- 77. GetDisbursementVoucherList
DROP PROCEDURE IF EXISTS `GetDisbursementVoucherList`$$
CREATE PROCEDURE `GetDisbursementVoucherList`(
    IN p_status VARCHAR(50),
    IN p_date_from DATE,
    IN p_date_to DATE
)
BEGIN
    SELECT dv.id, dv.dv_number, dv.dv_date, dv.payee, dv.fund_cluster,
           dv.total_amount, dv.status
    FROM `disbursement_voucher` dv
    WHERE (p_status IS NULL OR dv.status = p_status)
      AND (p_date_from IS NULL OR dv.dv_date >= p_date_from)
      AND (p_date_to IS NULL OR dv.dv_date <= p_date_to)
    ORDER BY dv.dv_date DESC;
END$$

-- 78. InsertOrUpdateCustomerPurchaseOrderItem
DROP PROCEDURE IF EXISTS `InsertOrUpdateCustomerPurchaseOrderItem`$$
CREATE PROCEDURE `InsertOrUpdateCustomerPurchaseOrderItem`(
    IN p_id INT,
    IN p_customer_purchase_order_id INT,
    IN p_master_transaction_item_id INT,
    IN p_quantity DECIMAL(18,4),
    IN p_unit_price DECIMAL(18,2),
    IN p_total_price DECIMAL(18,2),
    IN p_unit_id INT,
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `customer_purchase_order_item` (customer_purchase_order_id, master_transaction_item_id, quantity, unit_price, total_price, unit_id, remarks)
        VALUES (p_customer_purchase_order_id, p_master_transaction_item_id, p_quantity, p_unit_price, p_total_price, p_unit_id, p_remarks);
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `customer_purchase_order_item`
        SET customer_purchase_order_id = p_customer_purchase_order_id,
            master_transaction_item_id = p_master_transaction_item_id,
            quantity = p_quantity, unit_price = p_unit_price,
            total_price = p_total_price, unit_id = p_unit_id, remarks = p_remarks
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 79. UpdateApTransactionTotals
DROP PROCEDURE IF EXISTS `UpdateApTransactionTotals`$$
CREATE PROCEDURE `UpdateApTransactionTotals`(IN p_purchase_order_id INT)
BEGIN
    UPDATE `purchaseorder` po
    SET po.total_amount = IFNULL((
            SELECT SUM(poi.total_price) FROM `purchaseorderitem` poi WHERE poi.purchase_order_id = po.id
        ), 0),
        po.updated_at = NOW()
    WHERE po.id = p_purchase_order_id;
    SELECT ROW_COUNT() AS updated_rows;
END$$

-- 80. GetPayment
DROP PROCEDURE IF EXISTS `GetPayment`$$
CREATE PROCEDURE `GetPayment`(IN p_id INT)
BEGIN
    SELECT p.id, p.payment_number, p.payment_date, p.amount, p.payment_method, p.status, p.remarks,
           dv.dv_number, dv.dv_date, dv.payee,
           ba.bank_name, ba.account_number, ba.account_name
    FROM `payment` p
    LEFT JOIN `disbursement_voucher` dv ON p.disbursement_voucher_id = dv.id
    LEFT JOIN `bank_accounts` ba ON p.bank_account_id = ba.id
    WHERE p.id = p_id;
END$$

-- 81. GetCustomerPurchaseOrder
DROP PROCEDURE IF EXISTS `GetCustomerPurchaseOrder`$$
CREATE PROCEDURE `GetCustomerPurchaseOrder`(IN p_id INT)
BEGIN
    SELECT cpo.id, cpo.po_number, cpo.po_date, cpo.total_amount, cpo.status, cpo.remarks,
           c.customer_name, c.contact_person, c.email
    FROM `customer_purchase_order` cpo
    LEFT JOIN `customer` c ON cpo.customer_id = c.id
    WHERE cpo.id = p_id;

    SELECT cpoi.id, cpoi.quantity, cpoi.unit_price, cpoi.total_price, cpoi.remarks,
           mti.item_code, mti.item_name, u.unit_name
    FROM `customer_purchase_order_item` cpoi
    LEFT JOIN `mastertransactionitem` mti ON cpoi.master_transaction_item_id = mti.id
    LEFT JOIN `units` u ON cpoi.unit_id = u.id
    WHERE cpoi.customer_purchase_order_id = p_id;
END$$

-- 82. DeleteCustomerPurchaseOrderItemById
DROP PROCEDURE IF EXISTS `DeleteCustomerPurchaseOrderItemById`$$
CREATE PROCEDURE `DeleteCustomerPurchaseOrderItemById`(IN p_id INT)
BEGIN
    DELETE FROM `customer_purchase_order_item` WHERE id = p_id;
    SELECT ROW_COUNT() AS deleted_rows;
END$$

-- 83. GetUserByToken
DROP PROCEDURE IF EXISTS `GetUserByToken`$$
CREATE PROCEDURE `GetUserByToken`(IN p_token VARCHAR(500))
BEGIN
    SELECT ua.id, ua.username, ua.email, ua.is_active, ua.user_level_id, ua.department_id,
           pm.first_name, pm.last_name,
           ul.level_name, ul.permissions
    FROM `user_accounts` ua
    LEFT JOIN `people_master` pm ON ua.people_master_id = pm.id
    LEFT JOIN `user_level` ul ON ua.user_level_id = ul.id
    WHERE ua.token = p_token AND ua.token_expiry > NOW() AND ua.is_active = 1
    LIMIT 1;
END$$

-- 84. GetAvailableUnitsForItem
DROP PROCEDURE IF EXISTS `GetAvailableUnitsForItem`$$
CREATE PROCEDURE `GetAvailableUnitsForItem`(IN p_master_transaction_item_id INT)
BEGIN
    SELECT DISTINCT u.id, u.unit_name, u.unit_abbreviation
    FROM `units` u
    WHERE u.is_active = 1
      AND (u.id = (SELECT unit_id FROM `mastertransactionitem` WHERE id = p_master_transaction_item_id)
           OR u.id IN (SELECT from_unit_id FROM `unit_conversion` WHERE master_transaction_item_id = p_master_transaction_item_id AND is_active = 1)
           OR u.id IN (SELECT to_unit_id FROM `unit_conversion` WHERE master_transaction_item_id = p_master_transaction_item_id AND is_active = 1))
    ORDER BY u.unit_name;
END$$

-- 85. SearchReceivables
DROP PROCEDURE IF EXISTS `SearchReceivables`$$
CREATE PROCEDURE `SearchReceivables`(
    IN p_search_term VARCHAR(255),
    IN p_date_from DATE,
    IN p_date_to DATE
)
BEGIN
    SELECT cpo.id, cpo.po_number, cpo.po_date, cpo.total_amount, cpo.status,
           c.customer_name, c.contact_person
    FROM `customer_purchase_order` cpo
    LEFT JOIN `customer` c ON cpo.customer_id = c.id
    WHERE (p_search_term IS NULL
           OR c.customer_name LIKE CONCAT('%', p_search_term, '%')
           OR cpo.po_number LIKE CONCAT('%', p_search_term, '%'))
      AND (p_date_from IS NULL OR cpo.po_date >= p_date_from)
      AND (p_date_to IS NULL OR cpo.po_date <= p_date_to)
    ORDER BY cpo.po_date DESC;
END$$

-- 86. GetMasterTransactionItemAccountTypeCategorySubcategories
DROP PROCEDURE IF EXISTS `GetMasterTransactionItemAccountTypeCategorySubcategories`$$
CREATE PROCEDURE `GetMasterTransactionItemAccountTypeCategorySubcategories`()
BEGIN
    SELECT DISTINCT ca.account_type, ca.account_category, ca.account_subcategory
    FROM `chartofaccounts` ca
    WHERE ca.is_active = 1
    ORDER BY ca.account_type, ca.account_category, ca.account_subcategory;
END$$

-- 87. GetFlattenedJournalEntries
DROP PROCEDURE IF EXISTS `GetFlattenedJournalEntries`$$
CREATE PROCEDURE `GetFlattenedJournalEntries`(
    IN p_date_from DATE,
    IN p_date_to DATE
)
BEGIN
    SELECT je.id AS entry_id, je.entry_date, je.reference_number, je.description AS entry_description,
           jb.batch_number, jb.batch_date,
           jel.id AS line_id, jel.account_id, jel.debit, jel.credit, jel.remarks,
           ca.account_code, ca.account_name, ca.account_type
    FROM `journal_entry` je
    LEFT JOIN `journal_batch` jb ON je.journal_batch_id = jb.id
    LEFT JOIN `journal_entry_line` jel ON jel.journal_entry_id = je.id
    LEFT JOIN `chartofaccounts` ca ON jel.account_id = ca.id
    WHERE (p_date_from IS NULL OR je.entry_date >= p_date_from)
      AND (p_date_to IS NULL OR je.entry_date <= p_date_to)
    ORDER BY je.entry_date, je.id;
END$$

-- 88. GetJournalBatches
DROP PROCEDURE IF EXISTS `GetJournalBatches`$$
CREATE PROCEDURE `GetJournalBatches`(IN p_status VARCHAR(50))
BEGIN
    SELECT jb.id, jb.batch_number, jb.batch_date, jb.description, jb.status,
           COUNT(je.id) AS entry_count
    FROM `journal_batch` jb
    LEFT JOIN `journal_entry` je ON je.journal_batch_id = jb.id
    WHERE (p_status IS NULL OR jb.status = p_status)
    GROUP BY jb.id, jb.batch_number, jb.batch_date, jb.description, jb.status
    ORDER BY jb.batch_date DESC;
END$$

-- 89. GetMainBudget
DROP PROCEDURE IF EXISTS `GetMainBudget`$$
CREATE PROCEDURE `GetMainBudget`(IN p_id INT)
BEGIN
    SELECT mb.id, mb.fiscal_year, mb.department_id, mb.total_amount,
           mb.obligated_amount, mb.utilized_amount, mb.status,
           d.department_name, d.department_code
    FROM `main_budgets` mb
    LEFT JOIN `department` d ON mb.department_id = d.id
    WHERE mb.id = p_id;
END$$

-- 90. GetIssuanceRequestItemIdsByRequestId
DROP PROCEDURE IF EXISTS `GetIssuanceRequestItemIdsByRequestId`$$
CREATE PROCEDURE `GetIssuanceRequestItemIdsByRequestId`(IN p_issuance_request_id INT)
BEGIN
    SELECT id FROM `issuance_request_item` WHERE issuance_request_id = p_issuance_request_id;
END$$

-- 91. GetProgramBudgetMasterItems
DROP PROCEDURE IF EXISTS `GetProgramBudgetMasterItems`$$
CREATE PROCEDURE `GetProgramBudgetMasterItems`(IN p_program_budget_id INT)
BEGIN
    SELECT DISTINCT mti.id, mti.item_code, mti.item_name, mti.unit_price,
           u.unit_name, ic.category_name,
           bi.item_amount, bi.obligated_amount, bi.utilized_amount
    FROM `budget_items` bi
    INNER JOIN `mastertransactionitem` mti ON bi.transaction_item_id = mti.id
    LEFT JOIN `units` u ON mti.unit_id = u.id
    LEFT JOIN `item_category` ic ON mti.category_id = ic.id
    WHERE bi.program_budget_id = p_program_budget_id
    ORDER BY mti.item_name;
END$$

-- 92. DeleteIssuanceRequestItemById
DROP PROCEDURE IF EXISTS `DeleteIssuanceRequestItemById`$$
CREATE PROCEDURE `DeleteIssuanceRequestItemById`(IN p_id INT)
BEGIN
    DELETE FROM `issuance_request_item` WHERE id = p_id;
    SELECT ROW_COUNT() AS deleted_rows;
END$$

-- 93. InsertOrUpdateIssuanceRequestItem
DROP PROCEDURE IF EXISTS `InsertOrUpdateIssuanceRequestItem`$$
CREATE PROCEDURE `InsertOrUpdateIssuanceRequestItem`(
    IN p_id INT,
    IN p_issuance_request_id INT,
    IN p_master_transaction_item_id INT,
    IN p_quantity_requested DECIMAL(18,4),
    IN p_quantity_issued DECIMAL(18,4),
    IN p_unit_id INT,
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `issuance_request_item` (issuance_request_id, master_transaction_item_id, quantity_requested, quantity_issued, unit_id, remarks)
        VALUES (p_issuance_request_id, p_master_transaction_item_id, p_quantity_requested, p_quantity_issued, p_unit_id, p_remarks);
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `issuance_request_item`
        SET issuance_request_id = p_issuance_request_id,
            master_transaction_item_id = p_master_transaction_item_id,
            quantity_requested = p_quantity_requested, quantity_issued = p_quantity_issued,
            unit_id = p_unit_id, remarks = p_remarks
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 94. UpdateBudgetObligationByPurchaseOrder
DROP PROCEDURE IF EXISTS `UpdateBudgetObligationByPurchaseOrder`$$
CREATE PROCEDURE `UpdateBudgetObligationByPurchaseOrder`(IN p_purchase_order_id INT)
BEGIN
    DECLARE v_program_budget_id INT;
    DECLARE v_total_amount DECIMAL(18,2);

    SELECT pr.program_budget_id, po.total_amount
    INTO v_program_budget_id, v_total_amount
    FROM `purchaseorder` po
    LEFT JOIN `purchaserequest` pr ON po.purchase_request_id = pr.id
    WHERE po.id = p_purchase_order_id
    LIMIT 1;

    IF v_program_budget_id IS NOT NULL THEN
        UPDATE `program_budgets`
        SET obligated_amount = obligated_amount + IFNULL(v_total_amount, 0), updated_at = NOW()
        WHERE id = v_program_budget_id;
    END IF;
    SELECT ROW_COUNT() AS updated_rows;
END$$

-- 95. GetItemCategories
DROP PROCEDURE IF EXISTS `GetItemCategories`$$
CREATE PROCEDURE `GetItemCategories`()
BEGIN
    SELECT ic.id, ic.category_name, ic.category_code, ic.parent_id, ic.is_active,
           p.category_name AS parent_category_name
    FROM `item_category` ic
    LEFT JOIN `item_category` p ON ic.parent_id = p.id
    WHERE ic.is_active = 1
    ORDER BY ic.category_name;
END$$

-- 96. InsertOrUpdateIssuanceRequest
DROP PROCEDURE IF EXISTS `InsertOrUpdateIssuanceRequest`$$
CREATE PROCEDURE `InsertOrUpdateIssuanceRequest`(
    IN p_id INT,
    IN p_request_number VARCHAR(100),
    IN p_request_date DATE,
    IN p_department_id INT,
    IN p_requested_by INT,
    IN p_status VARCHAR(50),
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `issuance_request` (request_number, request_date, department_id, requested_by, status, remarks, created_at, updated_at)
        VALUES (p_request_number, p_request_date, p_department_id, p_requested_by, p_status, p_remarks, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `issuance_request`
        SET request_number = p_request_number, request_date = p_request_date,
            department_id = p_department_id, requested_by = p_requested_by,
            status = p_status, remarks = p_remarks, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 97. DeletePointOfSaleItemById
DROP PROCEDURE IF EXISTS `DeletePointOfSaleItemById`$$
CREATE PROCEDURE `DeletePointOfSaleItemById`(IN p_id INT)
BEGIN
    DELETE FROM `point_of_sale_item` WHERE id = p_id;
    SELECT ROW_COUNT() AS deleted_rows;
END$$

-- 98. GetIssuanceRequestList
DROP PROCEDURE IF EXISTS `GetIssuanceRequestList`$$
CREATE PROCEDURE `GetIssuanceRequestList`(
    IN p_department_id INT,
    IN p_status VARCHAR(50)
)
BEGIN
    SELECT ir.id, ir.request_number, ir.request_date, ir.status, ir.remarks,
           d.department_name,
           pm.first_name, pm.last_name,
           ua.username AS requested_by_username
    FROM `issuance_request` ir
    LEFT JOIN `department` d ON ir.department_id = d.id
    LEFT JOIN `user_accounts` ua ON ir.requested_by = ua.id
    LEFT JOIN `people_master` pm ON ua.people_master_id = pm.id
    WHERE (p_department_id IS NULL OR ir.department_id = p_department_id)
      AND (p_status IS NULL OR ir.status = p_status)
    ORDER BY ir.request_date DESC;
END$$

-- 99. GetPermitApplicationItemIdsByApplicationId
DROP PROCEDURE IF EXISTS `GetPermitApplicationItemIdsByApplicationId`$$
CREATE PROCEDURE `GetPermitApplicationItemIdsByApplicationId`(IN p_permit_application_id INT)
BEGIN
    SELECT id FROM `permit_application_item` WHERE permit_application_id = p_permit_application_id;
END$$

-- 100. GetIssuanceRequest
DROP PROCEDURE IF EXISTS `GetIssuanceRequest`$$
CREATE PROCEDURE `GetIssuanceRequest`(IN p_id INT)
BEGIN
    SELECT ir.id, ir.request_number, ir.request_date, ir.status, ir.remarks,
           ir.department_id, ir.requested_by,
           d.department_name,
           ua.username AS requested_by_username
    FROM `issuance_request` ir
    LEFT JOIN `department` d ON ir.department_id = d.id
    LEFT JOIN `user_accounts` ua ON ir.requested_by = ua.id
    WHERE ir.id = p_id;

    SELECT iri.id, iri.issuance_request_id, iri.quantity_requested, iri.quantity_issued,
           iri.unit_id, iri.remarks,
           mti.item_code, mti.item_name,
           u.unit_name
    FROM `issuance_request_item` iri
    LEFT JOIN `mastertransactionitem` mti ON iri.master_transaction_item_id = mti.id
    LEFT JOIN `units` u ON iri.unit_id = u.id
    WHERE iri.issuance_request_id = p_id;
END$$


-- 101. GetPermitApplicationDetail
DROP PROCEDURE IF EXISTS `GetPermitApplicationDetail`$$
CREATE PROCEDURE `GetPermitApplicationDetail`(IN p_id INT)
BEGIN
    SELECT pa.id, pa.application_number, pa.applicant_name, pa.application_date,
           pa.permit_type, pa.status, pa.remarks
    FROM `permit_application` pa WHERE pa.id = p_id;

    SELECT pai.id, pai.permit_application_id, pai.item_description, pai.fee_amount, pai.remarks
    FROM `permit_application_item` pai WHERE pai.permit_application_id = p_id;
END$$

-- 102. GetPointOfSaleItemIdsByPointOfSaleId
DROP PROCEDURE IF EXISTS `GetPointOfSaleItemIdsByPointOfSaleId`$$
CREATE PROCEDURE `GetPointOfSaleItemIdsByPointOfSaleId`(IN p_point_of_sale_id INT)
BEGIN
    SELECT id FROM `point_of_sale_item` WHERE point_of_sale_id = p_point_of_sale_id;
END$$

-- 103. GetSuppliersWithToken
DROP PROCEDURE IF EXISTS `GetSuppliersWithToken`$$
CREATE PROCEDURE `GetSuppliersWithToken`(IN p_token VARCHAR(500))
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `user_accounts` WHERE token = p_token AND token_expiry > NOW() AND is_active = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid or expired token';
    END IF;
    SELECT id, supplier_name, contact_person, phone_number, email, address,
           tax_identification_number, vat_status, payment_terms, status
    FROM `supplier`
    WHERE status != 'Deleted'
    ORDER BY supplier_name;
END$$

-- 104. InsertOrUpdatePurchaseOrderItem
DROP PROCEDURE IF EXISTS `InsertOrUpdatePurchaseOrderItem`$$
CREATE PROCEDURE `InsertOrUpdatePurchaseOrderItem`(
    IN p_id INT,
    IN p_purchase_order_id INT,
    IN p_master_transaction_item_id INT,
    IN p_quantity DECIMAL(18,4),
    IN p_unit_price DECIMAL(18,2),
    IN p_total_price DECIMAL(18,2),
    IN p_unit_id INT,
    IN p_received_quantity DECIMAL(18,4),
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `purchaseorderitem` (purchase_order_id, master_transaction_item_id, quantity, unit_price, total_price, unit_id, received_quantity, remarks)
        VALUES (p_purchase_order_id, p_master_transaction_item_id, p_quantity, p_unit_price, p_total_price, p_unit_id, p_received_quantity, p_remarks);
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `purchaseorderitem`
        SET purchase_order_id = p_purchase_order_id,
            master_transaction_item_id = p_master_transaction_item_id,
            quantity = p_quantity, unit_price = p_unit_price, total_price = p_total_price,
            unit_id = p_unit_id, received_quantity = p_received_quantity, remarks = p_remarks
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 105. DeletePermitApplicationItemById
DROP PROCEDURE IF EXISTS `DeletePermitApplicationItemById`$$
CREATE PROCEDURE `DeletePermitApplicationItemById`(IN p_id INT)
BEGIN
    DELETE FROM `permit_application_item` WHERE id = p_id;
    SELECT ROW_COUNT() AS deleted_rows;
END$$

-- 106. ValidateUserToken
DROP PROCEDURE IF EXISTS `ValidateUserToken`$$
CREATE PROCEDURE `ValidateUserToken`(IN p_token VARCHAR(500))
BEGIN
    SELECT COUNT(*) AS is_valid
    FROM `user_accounts`
    WHERE token = p_token AND token_expiry > NOW() AND is_active = 1;
END$$

-- 107. GetPurchaseOrderItemIds
DROP PROCEDURE IF EXISTS `GetPurchaseOrderItemIds`$$
CREATE PROCEDURE `GetPurchaseOrderItemIds`(IN p_purchase_order_id INT)
BEGIN
    SELECT id FROM `purchaseorderitem` WHERE purchase_order_id = p_purchase_order_id;
END$$

-- 108. InsertOrUpdatePermitApplication
DROP PROCEDURE IF EXISTS `InsertOrUpdatePermitApplication`$$
CREATE PROCEDURE `InsertOrUpdatePermitApplication`(
    IN p_id INT,
    IN p_application_number VARCHAR(100),
    IN p_applicant_name VARCHAR(255),
    IN p_application_date DATE,
    IN p_permit_type VARCHAR(100),
    IN p_status VARCHAR(50),
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `permit_application` (application_number, applicant_name, application_date, permit_type, status, remarks, created_at, updated_at)
        VALUES (p_application_number, p_applicant_name, p_application_date, p_permit_type, p_status, p_remarks, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `permit_application`
        SET application_number = p_application_number, applicant_name = p_applicant_name,
            application_date = p_application_date, permit_type = p_permit_type,
            status = p_status, remarks = p_remarks, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 109. GetGeneralLedgerAccountEntries
DROP PROCEDURE IF EXISTS `GetGeneralLedgerAccountEntries`$$
CREATE PROCEDURE `GetGeneralLedgerAccountEntries`(
    IN p_account_id INT,
    IN p_date_from DATE,
    IN p_date_to DATE
)
BEGIN
    SELECT je.entry_date, je.reference_number, je.description,
           jb.batch_number,
           jel.debit, jel.credit, jel.remarks,
           ca.account_code, ca.account_name,
           SUM(jel.debit - jel.credit) OVER (ORDER BY je.entry_date, je.id) AS running_balance
    FROM `journal_entry_line` jel
    INNER JOIN `journal_entry` je ON jel.journal_entry_id = je.id
    LEFT JOIN `journal_batch` jb ON je.journal_batch_id = jb.id
    LEFT JOIN `chartofaccounts` ca ON jel.account_id = ca.id
    WHERE jel.account_id = p_account_id
      AND (p_date_from IS NULL OR je.entry_date >= p_date_from)
      AND (p_date_to IS NULL OR je.entry_date <= p_date_to)
    ORDER BY je.entry_date, je.id;
END$$

-- 110. InsertOrUpdatePermitApplicationItem
DROP PROCEDURE IF EXISTS `InsertOrUpdatePermitApplicationItem`$$
CREATE PROCEDURE `InsertOrUpdatePermitApplicationItem`(
    IN p_id INT,
    IN p_permit_application_id INT,
    IN p_item_description VARCHAR(500),
    IN p_fee_amount DECIMAL(18,2),
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `permit_application_item` (permit_application_id, item_description, fee_amount, remarks)
        VALUES (p_permit_application_id, p_item_description, p_fee_amount, p_remarks);
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `permit_application_item`
        SET permit_application_id = p_permit_application_id,
            item_description = p_item_description, fee_amount = p_fee_amount, remarks = p_remarks
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 111. DeletePurchaseReceivingItems
DROP PROCEDURE IF EXISTS `DeletePurchaseReceivingItems`$$
CREATE PROCEDURE `DeletePurchaseReceivingItems`(IN p_purchase_receiving_id INT)
BEGIN
    DELETE FROM `purchase_receiving_item` WHERE purchase_receiving_id = p_purchase_receiving_id;
    SELECT ROW_COUNT() AS deleted_rows;
END$$

-- 112. InsertOrUpdatePointOfSaleItem
DROP PROCEDURE IF EXISTS `InsertOrUpdatePointOfSaleItem`$$
CREATE PROCEDURE `InsertOrUpdatePointOfSaleItem`(
    IN p_id INT,
    IN p_point_of_sale_id INT,
    IN p_master_transaction_item_id INT,
    IN p_quantity DECIMAL(18,4),
    IN p_unit_price DECIMAL(18,2),
    IN p_total_price DECIMAL(18,2),
    IN p_unit_id INT,
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `point_of_sale_item` (point_of_sale_id, master_transaction_item_id, quantity, unit_price, total_price, unit_id, remarks)
        VALUES (p_point_of_sale_id, p_master_transaction_item_id, p_quantity, p_unit_price, p_total_price, p_unit_id, p_remarks);
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `point_of_sale_item`
        SET point_of_sale_id = p_point_of_sale_id,
            master_transaction_item_id = p_master_transaction_item_id,
            quantity = p_quantity, unit_price = p_unit_price, total_price = p_total_price,
            unit_id = p_unit_id, remarks = p_remarks
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 113. AddEditItemCategory
DROP PROCEDURE IF EXISTS `AddEditItemCategory`$$
CREATE PROCEDURE `AddEditItemCategory`(
    IN p_id INT,
    IN p_category_name VARCHAR(255),
    IN p_category_code VARCHAR(50),
    IN p_parent_id INT,
    IN p_is_active TINYINT(1)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `item_category` (category_name, category_code, parent_id, is_active, created_at, updated_at)
        VALUES (p_category_name, p_category_code, p_parent_id, p_is_active, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `item_category`
        SET category_name = p_category_name, category_code = p_category_code,
            parent_id = p_parent_id, is_active = p_is_active, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 114. GetTrialBalance
DROP PROCEDURE IF EXISTS `GetTrialBalance`$$
CREATE PROCEDURE `GetTrialBalance`()
BEGIN
    SELECT ca.id, ca.account_code, ca.account_name, ca.account_type,
           IFNULL(SUM(jel.debit), 0)  AS total_debit,
           IFNULL(SUM(jel.credit), 0) AS total_credit,
           IFNULL(SUM(jel.debit), 0) - IFNULL(SUM(jel.credit), 0) AS balance
    FROM `chartofaccounts` ca
    LEFT JOIN `journal_entry_line` jel ON jel.account_id = ca.id
    WHERE ca.is_active = 1
    GROUP BY ca.id, ca.account_code, ca.account_name, ca.account_type
    ORDER BY ca.account_code;
END$$

-- 115. GetPurchaseReceivingList
DROP PROCEDURE IF EXISTS `GetPurchaseReceivingList`$$
CREATE PROCEDURE `GetPurchaseReceivingList`(IN p_purchase_order_id INT)
BEGIN
    SELECT pr.id, pr.purchase_order_id, pr.remarks,
           po.po_number, po.po_date, s.supplier_name
    FROM `purchase_receving` pr
    LEFT JOIN `purchaseorder` po ON pr.purchase_order_id = po.id
    LEFT JOIN `supplier` s ON po.supplier_id = s.id
    WHERE (p_purchase_order_id IS NULL OR pr.purchase_order_id = p_purchase_order_id)
    ORDER BY pr.id DESC;
END$$

-- 116. AddEditPurchaseReceivingItem
DROP PROCEDURE IF EXISTS `AddEditPurchaseReceivingItem`$$
CREATE PROCEDURE `AddEditPurchaseReceivingItem`(
    IN p_id INT,
    IN p_purchase_receiving_id INT,
    IN p_master_transaction_item_id INT,
    IN p_item_name VARCHAR(255),
    IN p_received_quantity INT,
    IN p_received_quantity_unpacked DECIMAL(18,4),
    IN p_item_condition VARCHAR(100),
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `purchase_receiving_item` (purchase_receiving_id, item_name, received_quantity, item_condition, remarks, master_transaction_item_id, received_quantity_unpacked)
        VALUES (p_purchase_receiving_id, p_item_name, p_received_quantity, p_item_condition, p_remarks, p_master_transaction_item_id, p_received_quantity_unpacked);
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `purchase_receiving_item`
        SET purchase_receiving_id = p_purchase_receiving_id,
            item_name = p_item_name, received_quantity = p_received_quantity,
            item_condition = p_item_condition, remarks = p_remarks,
            master_transaction_item_id = p_master_transaction_item_id,
            received_quantity_unpacked = p_received_quantity_unpacked
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 117. GetPurchaseReceivingItemsByReceivingIds
DROP PROCEDURE IF EXISTS `GetPurchaseReceivingItemsByReceivingIds`$$
CREATE PROCEDURE `GetPurchaseReceivingItemsByReceivingIds`(IN p_purchase_receiving_id INT)
BEGIN
    SELECT pri.id, pri.purchase_receiving_id, pri.item_name, pri.received_quantity,
           pri.item_condition, pri.remarks, pri.master_transaction_item_id,
           pri.received_quantity_unpacked,
           mti.item_code
    FROM `purchase_receiving_item` pri
    LEFT JOIN `mastertransactionitem` mti ON pri.master_transaction_item_id = mti.id
    WHERE pri.purchase_receiving_id = p_purchase_receiving_id;
END$$

-- 118. GetSuppliers
DROP PROCEDURE IF EXISTS `GetSuppliers`$$
CREATE PROCEDURE `GetSuppliers`(IN p_search VARCHAR(255))
BEGIN
    SELECT id, supplier_name, contact_person, phone_number, email, address,
           tax_identification_number, vat_status, payment_terms, status
    FROM `supplier`
    WHERE (p_search IS NULL OR supplier_name LIKE CONCAT('%', p_search, '%'))
      AND status != 'Deleted'
    ORDER BY supplier_name;
END$$

-- 119. GetBankAccounts
DROP PROCEDURE IF EXISTS `GetBankAccounts`$$
CREATE PROCEDURE `GetBankAccounts`()
BEGIN
    SELECT id, bank_name, account_number, account_name, account_type, branch, swift_code, is_active
    FROM `bank_accounts`
    WHERE is_active = 1
    ORDER BY bank_name;
END$$

-- 120. CreateTenant
DROP PROCEDURE IF EXISTS `CreateTenant`$$
CREATE PROCEDURE `CreateTenant`(
    IN p_tenant_name VARCHAR(255),
    IN p_contact_person VARCHAR(255),
    IN p_phone_number VARCHAR(50),
    IN p_email VARCHAR(255),
    IN p_address LONGTEXT,
    IN p_status VARCHAR(50)
)
BEGIN
    INSERT INTO `tenant` (tenant_name, contact_person, phone_number, email, address, status, created_at, updated_at)
    VALUES (p_tenant_name, p_contact_person, p_phone_number, p_email, p_address, p_status, NOW(), NOW());
    SELECT LAST_INSERT_ID() AS new_id;
END$$

-- 121. GenerateItemCode
DROP PROCEDURE IF EXISTS `GenerateItemCode`$$
CREATE PROCEDURE `GenerateItemCode`(IN p_prefix VARCHAR(10))
BEGIN
    DECLARE v_max_code INT DEFAULT 0;
    DECLARE v_new_code VARCHAR(100);
    SELECT IFNULL(MAX(CAST(SUBSTRING(item_code, CHAR_LENGTH(p_prefix) + 1) AS SIGNED)), 0)
    INTO v_max_code
    FROM `mastertransactionitem`
    WHERE item_code LIKE CONCAT(p_prefix, '%');
    SET v_new_code = CONCAT(p_prefix, LPAD(v_max_code + 1, 6, '0'));
    SELECT v_new_code AS generated_code;
END$$

-- 122. GetTrialBalanceByPeriod
DROP PROCEDURE IF EXISTS `GetTrialBalanceByPeriod`$$
CREATE PROCEDURE `GetTrialBalanceByPeriod`(IN p_date_from DATE, IN p_date_to DATE)
BEGIN
    SELECT ca.account_code, ca.account_name, ca.account_type,
           IFNULL(SUM(jel.debit), 0)  AS total_debit,
           IFNULL(SUM(jel.credit), 0) AS total_credit,
           IFNULL(SUM(jel.debit), 0) - IFNULL(SUM(jel.credit), 0) AS balance
    FROM `chartofaccounts` ca
    LEFT JOIN `journal_entry_line` jel ON jel.account_id = ca.id
    LEFT JOIN `journal_entry` je ON jel.journal_entry_id = je.id
    WHERE ca.is_active = 1
      AND (p_date_from IS NULL OR je.entry_date >= p_date_from)
      AND (p_date_to IS NULL OR je.entry_date <= p_date_to)
    GROUP BY ca.id, ca.account_code, ca.account_name, ca.account_type
    ORDER BY ca.account_code;
END$$

-- 123. AddEditUacs
DROP PROCEDURE IF EXISTS `AddEditUacs`$$
CREATE PROCEDURE `AddEditUacs`(
    IN p_id INT,
    IN p_uacs_code VARCHAR(50),
    IN p_uacs_name VARCHAR(500),
    IN p_account_type VARCHAR(100),
    IN p_parent_id INT,
    IN p_is_active TINYINT(1)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `uacs` (uacs_code, uacs_name, account_type, parent_id, is_active, created_at, updated_at)
        VALUES (p_uacs_code, p_uacs_name, p_account_type, p_parent_id, p_is_active, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `uacs`
        SET uacs_code = p_uacs_code, uacs_name = p_uacs_name, account_type = p_account_type,
            parent_id = p_parent_id, is_active = p_is_active, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 124. CreateSuperAdminUser
DROP PROCEDURE IF EXISTS `CreateSuperAdminUser`$$
CREATE PROCEDURE `CreateSuperAdminUser`(
    IN p_username VARCHAR(255),
    IN p_password VARCHAR(500),
    IN p_email VARCHAR(255)
)
BEGIN
    DECLARE v_level_id INT;
    DECLARE v_people_id INT;

    SELECT id INTO v_level_id FROM `user_level` WHERE level_name = 'SuperAdmin' LIMIT 1;
    IF v_level_id IS NULL THEN
        INSERT INTO `user_level` (level_name, description, permissions, is_active, created_at, updated_at)
        VALUES ('SuperAdmin', 'Super Administrator', 'ALL', 1, NOW(), NOW());
        SET v_level_id = LAST_INSERT_ID();
    END IF;

    INSERT INTO `people_master` (first_name, last_name, person_type, is_active, created_at, updated_at)
    VALUES ('Super', 'Admin', 'Staff', 1, NOW(), NOW());
    SET v_people_id = LAST_INSERT_ID();

    INSERT INTO `user_accounts` (username, password, email, people_master_id, user_level_id, is_active, created_at, updated_at)
    VALUES (p_username, p_password, p_email, v_people_id, v_level_id, 1, NOW(), NOW());
    SELECT LAST_INSERT_ID() AS new_user_id;
END$$

-- 125. AddEditMasterTransactionItem
DROP PROCEDURE IF EXISTS `AddEditMasterTransactionItem`$$
CREATE PROCEDURE `AddEditMasterTransactionItem`(
    IN p_id INT,
    IN p_item_code VARCHAR(100),
    IN p_item_name VARCHAR(500),
    IN p_item_description LONGTEXT,
    IN p_category_id INT,
    IN p_unit_id INT,
    IN p_unit_price DECIMAL(18,2),
    IN p_is_active TINYINT(1),
    IN p_has_variants TINYINT(1),
    IN p_has_bom TINYINT(1)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `mastertransactionitem` (item_code, item_name, item_description, category_id, unit_id, unit_price, is_active, has_variants, has_bom, created_at, updated_at)
        VALUES (p_item_code, p_item_name, p_item_description, p_category_id, p_unit_id, p_unit_price, p_is_active, p_has_variants, p_has_bom, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `mastertransactionitem`
        SET item_code = p_item_code, item_name = p_item_name, item_description = p_item_description,
            category_id = p_category_id, unit_id = p_unit_id, unit_price = p_unit_price,
            is_active = p_is_active, has_variants = p_has_variants, has_bom = p_has_bom, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 126. GetUsersWithToken
DROP PROCEDURE IF EXISTS `GetUsersWithToken`$$
CREATE PROCEDURE `GetUsersWithToken`(IN p_token VARCHAR(500))
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `user_accounts` WHERE token = p_token AND token_expiry > NOW() AND is_active = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid or expired token';
    END IF;
    SELECT ua.id, ua.username, ua.email, ua.is_active, ua.user_level_id, ua.department_id,
           pm.first_name, pm.last_name, ul.level_name
    FROM `user_accounts` ua
    LEFT JOIN `people_master` pm ON ua.people_master_id = pm.id
    LEFT JOIN `user_level` ul ON ua.user_level_id = ul.id
    WHERE ua.is_active = 1
    ORDER BY ua.username;
END$$

-- 127. UpdateBudgetObligationByDisbursementVoucher
DROP PROCEDURE IF EXISTS `UpdateBudgetObligationByDisbursementVoucher`$$
CREATE PROCEDURE `UpdateBudgetObligationByDisbursementVoucher`(IN p_disbursement_voucher_id INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error in UpdateBudgetObligationByDisbursementVoucher';
    END;
    START TRANSACTION;
    UPDATE `budget_items` bi
    INNER JOIN `disbursement_voucher_detail` dvd ON dvd.budget_item_id = bi.id
    SET bi.obligated_amount = bi.obligated_amount + dvd.amount,
        bi.updated_at = NOW()
    WHERE dvd.disbursement_voucher_id = p_disbursement_voucher_id;
    COMMIT;
    SELECT ROW_COUNT() AS updated_rows;
END$$

-- 128. GetMasterTransactionItems
DROP PROCEDURE IF EXISTS `GetMasterTransactionItems`$$
CREATE PROCEDURE `GetMasterTransactionItems`(
    IN p_category_id INT,
    IN p_search VARCHAR(255)
)
BEGIN
    SELECT mti.id, mti.item_code, mti.item_name, mti.item_description,
           mti.unit_price, mti.is_active, mti.has_variants, mti.has_bom,
           ic.category_name, u.unit_name, u.unit_abbreviation
    FROM `mastertransactionitem` mti
    LEFT JOIN `item_category` ic ON mti.category_id = ic.id
    LEFT JOIN `units` u ON mti.unit_id = u.id
    WHERE mti.is_active = 1
      AND (p_category_id IS NULL OR mti.category_id = p_category_id)
      AND (p_search IS NULL OR mti.item_name LIKE CONCAT('%', p_search, '%') OR mti.item_code LIKE CONCAT('%', p_search, '%'))
    ORDER BY mti.item_name;
END$$

-- 129. AddEditSupplier
DROP PROCEDURE IF EXISTS `AddEditSupplier`$$
CREATE PROCEDURE `AddEditSupplier`(
    IN p_id INT,
    IN p_supplier_name VARCHAR(255),
    IN p_contact_person VARCHAR(255),
    IN p_phone_number VARCHAR(50),
    IN p_email VARCHAR(255),
    IN p_address TEXT,
    IN p_tax_identification_number VARCHAR(50),
    IN p_vat_status VARCHAR(30),
    IN p_payment_terms VARCHAR(30),
    IN p_status VARCHAR(30)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `supplier` (supplier_name, contact_person, phone_number, email, address, tax_identification_number, vat_status, payment_terms, status, created_at)
        VALUES (p_supplier_name, p_contact_person, p_phone_number, p_email, p_address, p_tax_identification_number, p_vat_status, p_payment_terms, p_status, NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `supplier`
        SET supplier_name = p_supplier_name, contact_person = p_contact_person,
            phone_number = p_phone_number, email = p_email, address = p_address,
            tax_identification_number = p_tax_identification_number, vat_status = p_vat_status,
            payment_terms = p_payment_terms, status = p_status, modified_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 130. GetMasterTransactionItemsWithToken
DROP PROCEDURE IF EXISTS `GetMasterTransactionItemsWithToken`$$
CREATE PROCEDURE `GetMasterTransactionItemsWithToken`(
    IN p_token VARCHAR(500),
    IN p_category_id INT,
    IN p_search VARCHAR(255)
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `user_accounts` WHERE token = p_token AND token_expiry > NOW() AND is_active = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid or expired token';
    END IF;
    CALL GetMasterTransactionItems(p_category_id, p_search);
END$$

-- 131. GetCustomersWithToken
DROP PROCEDURE IF EXISTS `GetCustomersWithToken`$$
CREATE PROCEDURE `GetCustomersWithToken`(IN p_token VARCHAR(500))
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `user_accounts` WHERE token = p_token AND token_expiry > NOW() AND is_active = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid or expired token';
    END IF;
    SELECT id, customer_name, contact_person, phone_number, email, address,
           tax_identification_number, vat_status, credit_limit, status
    FROM `customer`
    WHERE status != 'Deleted'
    ORDER BY customer_name;
END$$

-- 132. AddEditCustomer
DROP PROCEDURE IF EXISTS `AddEditCustomer`$$
CREATE PROCEDURE `AddEditCustomer`(
    IN p_id INT,
    IN p_customer_name VARCHAR(255),
    IN p_contact_person VARCHAR(255),
    IN p_phone_number VARCHAR(50),
    IN p_email VARCHAR(255),
    IN p_address LONGTEXT,
    IN p_tax_identification_number VARCHAR(100),
    IN p_vat_status VARCHAR(100),
    IN p_credit_limit DECIMAL(18,2),
    IN p_account_manager VARCHAR(255),
    IN p_status VARCHAR(50)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `customer` (customer_name, contact_person, phone_number, email, address, tax_identification_number, vat_status, credit_limit, account_manager, status, created_at)
        VALUES (p_customer_name, p_contact_person, p_phone_number, p_email, p_address, p_tax_identification_number, p_vat_status, p_credit_limit, p_account_manager, p_status, NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `customer`
        SET customer_name = p_customer_name, contact_person = p_contact_person,
            phone_number = p_phone_number, email = p_email, address = p_address,
            tax_identification_number = p_tax_identification_number, vat_status = p_vat_status,
            credit_limit = p_credit_limit, account_manager = p_account_manager,
            status = p_status, modified_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 133. GetDepartmentsWithToken
DROP PROCEDURE IF EXISTS `GetDepartmentsWithToken`$$
CREATE PROCEDURE `GetDepartmentsWithToken`(IN p_token VARCHAR(500))
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `user_accounts` WHERE token = p_token AND token_expiry > NOW() AND is_active = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid or expired token';
    END IF;
    SELECT d.id, d.department_name, d.department_code, d.fiscal_year, d.is_active,
           p.department_name AS parent_department_name
    FROM `department` d
    LEFT JOIN `department` p ON d.parent_id = p.id
    WHERE d.is_active = 1
    ORDER BY d.department_name;
END$$

-- 134. GetProgramBudgetDepartments
DROP PROCEDURE IF EXISTS `GetProgramBudgetDepartments`$$
CREATE PROCEDURE `GetProgramBudgetDepartments`(IN p_program_budget_id INT)
BEGIN
    SELECT pbd.id, pbd.department_id, pbd.allocated_amount, pbd.fiscal_year,
           d.department_name, d.department_code
    FROM `program_budget__department` pbd
    LEFT JOIN `department` d ON pbd.department_id = d.id
    WHERE pbd.program_budget_id = p_program_budget_id
    ORDER BY d.department_name;
END$$

-- 135. AddEditDepartment
DROP PROCEDURE IF EXISTS `AddEditDepartment`$$
CREATE PROCEDURE `AddEditDepartment`(
    IN p_id INT,
    IN p_department_name VARCHAR(255),
    IN p_department_code VARCHAR(50),
    IN p_parent_id INT,
    IN p_fiscal_year INT,
    IN p_is_active TINYINT(1)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `department` (department_name, department_code, parent_id, fiscal_year, is_active, created_at, updated_at)
        VALUES (p_department_name, p_department_code, p_parent_id, p_fiscal_year, p_is_active, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `department`
        SET department_name = p_department_name, department_code = p_department_code,
            parent_id = p_parent_id, fiscal_year = p_fiscal_year,
            is_active = p_is_active, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 136. AddInventoryJournal
DROP PROCEDURE IF EXISTS `AddInventoryJournal`$$
CREATE PROCEDURE `AddInventoryJournal`(
    IN p_master_transaction_item_id INT,
    IN p_movement_type VARCHAR(50),
    IN p_quantity DECIMAL(18,4),
    IN p_unit_id INT,
    IN p_reference_id INT,
    IN p_reference_type VARCHAR(100),
    IN p_journal_date DATETIME,
    IN p_remarks LONGTEXT
)
BEGIN
    INSERT INTO `inventory_journal` (master_transaction_item_id, movement_type, quantity, unit_id, reference_id, reference_type, journal_date, remarks, created_at)
    VALUES (p_master_transaction_item_id, p_movement_type, p_quantity, p_unit_id, p_reference_id, p_reference_type, IFNULL(p_journal_date, NOW()), p_remarks, NOW());
    SELECT LAST_INSERT_ID() AS new_id;
END$$

-- 137. GetPurchaseRequestProgramBudgetIdByPurchaseOrderNumber
DROP PROCEDURE IF EXISTS `GetPurchaseRequestProgramBudgetIdByPurchaseOrderNumber`$$
CREATE PROCEDURE `GetPurchaseRequestProgramBudgetIdByPurchaseOrderNumber`(IN p_po_number VARCHAR(100))
BEGIN
    SELECT pr.program_budget_id
    FROM `purchaseorder` po
    LEFT JOIN `purchaserequest` pr ON po.purchase_request_id = pr.id
    WHERE po.po_number = p_po_number
    LIMIT 1;
END$$

-- 138. GetOnHandInventoryReport
-- NOTE: requires 'inventory' database/schema
DROP PROCEDURE IF EXISTS `GetOnHandInventoryReport`$$
CREATE PROCEDURE `GetOnHandInventoryReport`(IN p_warehouse_id INT)
BEGIN
    SELECT mti.id AS master_transaction_item_id, mti.item_code, mti.item_name,
           w.id AS warehouse_id, w.warehouse_name,
           b.id AS bin_id, b.bin_code,
           ii.quantity_on_hand,
           u.unit_name, u.unit_abbreviation,
           ic.category_name,
           mti.unit_price,
           mti.unit_price * ii.quantity_on_hand AS total_value
    FROM `inventory`.`inventory_items` ii
    LEFT JOIN `inventory`.`bins` b ON ii.bin_id = b.id
    LEFT JOIN `inventory`.`warehouses` w ON b.warehouse_id = w.id
    LEFT JOIN `mastertransactionitem` mti ON ii.master_transaction_item_id = mti.id
    LEFT JOIN `units` u ON mti.unit_id = u.id
    LEFT JOIN `item_category` ic ON mti.category_id = ic.id
    WHERE (p_warehouse_id IS NULL OR w.id = p_warehouse_id)
    ORDER BY mti.item_name;
END$$

-- 139. InsertOrUpdatePurchaseReceiving
DROP PROCEDURE IF EXISTS `InsertOrUpdatePurchaseReceiving`$$
CREATE PROCEDURE `InsertOrUpdatePurchaseReceiving`(
    IN p_id INT,
    IN p_purchase_order_id INT,
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `purchase_receving` (purchase_order_id, remarks) VALUES (p_purchase_order_id, p_remarks);
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `purchase_receving` SET purchase_order_id = p_purchase_order_id, remarks = p_remarks WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 140. GetMasterItemWithBOM
DROP PROCEDURE IF EXISTS `GetMasterItemWithBOM`$$
CREATE PROCEDURE `GetMasterItemWithBOM`(IN p_master_transaction_item_id INT)
BEGIN
    SELECT mti.id, mti.item_code, mti.item_name, mti.item_description, mti.has_bom,
           u.unit_name
    FROM `mastertransactionitem` mti
    LEFT JOIN `units` u ON mti.unit_id = u.id
    WHERE mti.id = p_master_transaction_item_id;

    SELECT bom.id, bom.component_item_id, bom.quantity, bom.unit_id,
           c.item_code AS component_code, c.item_name AS component_name,
           u.unit_name, u.unit_abbreviation
    FROM `bill_of_materials` bom
    LEFT JOIN `mastertransactionitem` c ON bom.component_item_id = c.id
    LEFT JOIN `units` u ON bom.unit_id = u.id
    WHERE bom.master_transaction_item_id = p_master_transaction_item_id;
END$$

-- 141. GetFundingSourcesWithToken
DROP PROCEDURE IF EXISTS `GetFundingSourcesWithToken`$$
CREATE PROCEDURE `GetFundingSourcesWithToken`(IN p_token VARCHAR(500))
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `user_accounts` WHERE token = p_token AND token_expiry > NOW() AND is_active = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid or expired token';
    END IF;
    SELECT id, source_name, source_code, description, is_active
    FROM `funding_sources` WHERE is_active = 1 ORDER BY source_name;
END$$

-- 142. GetLeaseItemIdsByContractId
DROP PROCEDURE IF EXISTS `GetLeaseItemIdsByContractId`$$
CREATE PROCEDURE `GetLeaseItemIdsByContractId`(IN p_lease_contract_id INT)
BEGIN
    SELECT id FROM `lease_contract_item` WHERE lease_contract_id = p_lease_contract_id;
END$$

-- 143. GetLeaseContractDetail
DROP PROCEDURE IF EXISTS `GetLeaseContractDetail`$$
CREATE PROCEDURE `GetLeaseContractDetail`(IN p_id INT)
BEGIN
    SELECT lc.id, lc.contract_number, lc.start_date, lc.end_date, lc.monthly_rate, lc.status, lc.remarks,
           t.tenant_name, t.contact_person, t.email, t.phone_number
    FROM `lease_contract` lc
    LEFT JOIN `tenant` t ON lc.tenant_id = t.id
    WHERE lc.id = p_id;

    SELECT lci.id, lci.lease_contract_id, lci.item_description, lci.amount, lci.remarks
    FROM `lease_contract_item` lci WHERE lci.lease_contract_id = p_id;
END$$

-- 144. InsertOrUpdateLeaseContract
DROP PROCEDURE IF EXISTS `InsertOrUpdateLeaseContract`$$
CREATE PROCEDURE `InsertOrUpdateLeaseContract`(
    IN p_id INT,
    IN p_contract_number VARCHAR(100),
    IN p_tenant_id INT,
    IN p_start_date DATE,
    IN p_end_date DATE,
    IN p_monthly_rate DECIMAL(18,2),
    IN p_status VARCHAR(50),
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `lease_contract` (contract_number, tenant_id, start_date, end_date, monthly_rate, status, remarks, created_at, updated_at)
        VALUES (p_contract_number, p_tenant_id, p_start_date, p_end_date, p_monthly_rate, p_status, p_remarks, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `lease_contract`
        SET contract_number = p_contract_number, tenant_id = p_tenant_id,
            start_date = p_start_date, end_date = p_end_date, monthly_rate = p_monthly_rate,
            status = p_status, remarks = p_remarks, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 145. DeleteLeaseItemById
DROP PROCEDURE IF EXISTS `DeleteLeaseItemById`$$
CREATE PROCEDURE `DeleteLeaseItemById`(IN p_id INT)
BEGIN
    DELETE FROM `lease_contract_item` WHERE id = p_id;
    SELECT ROW_COUNT() AS deleted_rows;
END$$

-- 146. SaveMasterItemBOM
DROP PROCEDURE IF EXISTS `SaveMasterItemBOM`$$
CREATE PROCEDURE `SaveMasterItemBOM`(IN p_master_transaction_item_id INT)
BEGIN
    DELETE FROM `bill_of_materials` WHERE master_transaction_item_id = p_master_transaction_item_id;
    UPDATE `mastertransactionitem` SET has_bom = 0, updated_at = NOW() WHERE id = p_master_transaction_item_id;
    SELECT ROW_COUNT() AS cleared_rows;
END$$

-- 147. AddEditProgram
DROP PROCEDURE IF EXISTS `AddEditProgram`$$
CREATE PROCEDURE `AddEditProgram`(
    IN p_id INT,
    IN p_program_name VARCHAR(255),
    IN p_program_code VARCHAR(50),
    IN p_description LONGTEXT,
    IN p_department_id INT,
    IN p_is_active TINYINT(1)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `programs` (program_name, program_code, description, department_id, is_active, created_at, updated_at)
        VALUES (p_program_name, p_program_code, p_description, p_department_id, p_is_active, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `programs`
        SET program_name = p_program_name, program_code = p_program_code,
            description = p_description, department_id = p_department_id,
            is_active = p_is_active, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 148. InsertOrUpdateLeaseContractItem
DROP PROCEDURE IF EXISTS `InsertOrUpdateLeaseContractItem`$$
CREATE PROCEDURE `InsertOrUpdateLeaseContractItem`(
    IN p_id INT,
    IN p_lease_contract_id INT,
    IN p_item_description VARCHAR(500),
    IN p_amount DECIMAL(18,2),
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `lease_contract_item` (lease_contract_id, item_description, amount, remarks)
        VALUES (p_lease_contract_id, p_item_description, p_amount, p_remarks);
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `lease_contract_item`
        SET lease_contract_id = p_lease_contract_id, item_description = p_item_description,
            amount = p_amount, remarks = p_remarks
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 149. UpdateItemCodeReferences
DROP PROCEDURE IF EXISTS `UpdateItemCodeReferences`$$
CREATE PROCEDURE `UpdateItemCodeReferences`(
    IN p_old_item_code VARCHAR(100),
    IN p_new_item_code VARCHAR(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error in UpdateItemCodeReferences';
    END;
    START TRANSACTION;
    UPDATE `mastertransactionitem` SET item_code = p_new_item_code, updated_at = NOW() WHERE item_code = p_old_item_code;
    COMMIT;
    SELECT ROW_COUNT() AS updated_rows;
END$$

-- 150. GetProgramsWithToken
DROP PROCEDURE IF EXISTS `GetProgramsWithToken`$$
CREATE PROCEDURE `GetProgramsWithToken`(IN p_token VARCHAR(500))
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `user_accounts` WHERE token = p_token AND token_expiry > NOW() AND is_active = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid or expired token';
    END IF;
    SELECT p.id, p.program_name, p.program_code, p.description, p.is_active,
           d.department_name
    FROM `programs` p
    LEFT JOIN `department` d ON p.department_id = d.id
    WHERE p.is_active = 1 ORDER BY p.program_name;
END$$


-- 151. SaveMasterItemBOMComponents
DROP PROCEDURE IF EXISTS `SaveMasterItemBOMComponents`$$
CREATE PROCEDURE `SaveMasterItemBOMComponents`(
    IN p_master_transaction_item_id INT,
    IN p_component_item_id INT,
    IN p_quantity DECIMAL(18,4),
    IN p_unit_id INT
)
BEGIN
    INSERT INTO `bill_of_materials` (master_transaction_item_id, component_item_id, quantity, unit_id, created_at, updated_at)
    VALUES (p_master_transaction_item_id, p_component_item_id, p_quantity, p_unit_id, NOW(), NOW());
    UPDATE `mastertransactionitem` SET has_bom = 1, updated_at = NOW() WHERE id = p_master_transaction_item_id;
    SELECT LAST_INSERT_ID() AS new_id;
END$$

-- 152. GetDepartmentUserEmployees
DROP PROCEDURE IF EXISTS `GetDepartmentUserEmployees`$$
CREATE PROCEDURE `GetDepartmentUserEmployees`(IN p_department_id INT)
BEGIN
    SELECT ua.id AS user_account_id, ua.username, ua.email,
           pm.first_name, pm.last_name, pm.middle_name,
           d.department_name
    FROM `user_accounts` ua
    LEFT JOIN `people_master` pm ON ua.people_master_id = pm.id
    LEFT JOIN `department` d ON ua.department_id = d.id
    WHERE ua.is_active = 1
      AND (p_department_id IS NULL OR ua.department_id = p_department_id)
    ORDER BY pm.last_name, pm.first_name;
END$$

-- 153. GetIssuanceRequestTemp
DROP PROCEDURE IF EXISTS `GetIssuanceRequestTemp`$$
CREATE PROCEDURE `GetIssuanceRequestTemp`(IN p_requested_by INT)
BEGIN
    SELECT ir.id, ir.request_number, ir.request_date, ir.status, ir.department_id,
           d.department_name,
           iri.id AS item_id, iri.master_transaction_item_id,
           mti.item_code, mti.item_name,
           iri.quantity_requested, iri.quantity_issued, iri.unit_id,
           u.unit_name
    FROM `issuance_request` ir
    LEFT JOIN `department` d ON ir.department_id = d.id
    LEFT JOIN `issuance_request_item` iri ON iri.issuance_request_id = ir.id
    LEFT JOIN `mastertransactionitem` mti ON iri.master_transaction_item_id = mti.id
    LEFT JOIN `units` u ON iri.unit_id = u.id
    WHERE ir.requested_by = p_requested_by AND ir.status = 'Pending'
    ORDER BY ir.id DESC;
END$$

-- 154. GetUacsEntries
DROP PROCEDURE IF EXISTS `GetUacsEntries`$$
CREATE PROCEDURE `GetUacsEntries`(IN p_account_type VARCHAR(100))
BEGIN
    SELECT u.id, u.uacs_code, u.uacs_name, u.account_type, u.is_active, u.parent_id,
           p.uacs_name AS parent_name
    FROM `uacs` u
    LEFT JOIN `uacs` p ON u.parent_id = p.id
    WHERE u.is_active = 1
      AND (p_account_type IS NULL OR u.account_type = p_account_type)
    ORDER BY u.uacs_code;
END$$

-- 155. GetAvailableWarehouseUserEmployees
DROP PROCEDURE IF EXISTS `GetAvailableWarehouseUserEmployees`$$
CREATE PROCEDURE `GetAvailableWarehouseUserEmployees`(IN p_warehouse_id INT)
BEGIN
    SELECT ua.id AS user_account_id, ua.username,
           pm.first_name, pm.last_name,
           wu.warehouse_id, wu.is_active AS warehouse_active
    FROM `user_accounts` ua
    LEFT JOIN `people_master` pm ON ua.people_master_id = pm.id
    LEFT JOIN `warehouse_users` wu ON wu.user_account_id = ua.id AND wu.warehouse_id = p_warehouse_id
    WHERE ua.is_active = 1
    ORDER BY pm.last_name, pm.first_name;
END$$

-- 156. GetAvailableItemsForIssuance
DROP PROCEDURE IF EXISTS `GetAvailableItemsForIssuance`$$
CREATE PROCEDURE `GetAvailableItemsForIssuance`(IN p_department_id INT)
BEGIN
    SELECT DISTINCT mti.id, mti.item_code, mti.item_name, mti.item_description,
           u.unit_name, u.unit_abbreviation, ic.category_name,
           IFNULL(SUM(ij.quantity), 0) AS on_hand_quantity
    FROM `mastertransactionitem` mti
    LEFT JOIN `units` u ON mti.unit_id = u.id
    LEFT JOIN `item_category` ic ON mti.category_id = ic.id
    LEFT JOIN `inventory_journal` ij ON ij.master_transaction_item_id = mti.id
    WHERE mti.is_active = 1
    GROUP BY mti.id, mti.item_code, mti.item_name, mti.item_description,
             u.unit_name, u.unit_abbreviation, ic.category_name
    HAVING IFNULL(SUM(ij.quantity), 0) > 0
    ORDER BY mti.item_name;
END$$

-- 157. AddEditProject
DROP PROCEDURE IF EXISTS `AddEditProject`$$
CREATE PROCEDURE `AddEditProject`(
    IN p_id INT,
    IN p_project_name VARCHAR(500),
    IN p_project_code VARCHAR(100),
    IN p_description LONGTEXT,
    IN p_start_date DATE,
    IN p_duration INT,
    IN p_department_id INT,
    IN p_status VARCHAR(50)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `project` (project_name, project_code, description, StartDate, Duration, department_id, status, created_at, updated_at)
        VALUES (p_project_name, p_project_code, p_description, p_start_date, p_duration, p_department_id, p_status, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `project`
        SET project_name = p_project_name, project_code = p_project_code,
            description = p_description, StartDate = p_start_date, Duration = p_duration,
            department_id = p_department_id, status = p_status, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 158. GetBiddingEvents
DROP PROCEDURE IF EXISTS `GetBiddingEvents`$$
CREATE PROCEDURE `GetBiddingEvents`(
    IN p_status VARCHAR(50),
    IN p_category VARCHAR(100)
)
BEGIN
    SELECT id, reference_number, title, description, procurement_mode,
           category, approved_budget, bid_date, award_date, status
    FROM `bid_events`
    WHERE (p_status IS NULL OR status = p_status)
      AND (p_category IS NULL OR category = p_category)
    ORDER BY bid_date DESC;
END$$

-- 159. AddEditProjectTask
DROP PROCEDURE IF EXISTS `AddEditProjectTask`$$
CREATE PROCEDURE `AddEditProjectTask`(
    IN p_id INT,
    IN p_project_id INT,
    IN p_task_name VARCHAR(500),
    IN p_description LONGTEXT,
    IN p_start_date DATE,
    IN p_duration INT,
    IN p_parent_task_id INT,
    IN p_assigned_to INT,
    IN p_status VARCHAR(50)
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `projecttask` (project_id, task_name, description, StartDate, Duration, parent_task_id, assigned_to, status, created_at, updated_at)
        VALUES (p_project_id, p_task_name, p_description, p_start_date, p_duration, p_parent_task_id, p_assigned_to, p_status, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `projecttask`
        SET project_id = p_project_id, task_name = p_task_name, description = p_description,
            StartDate = p_start_date, Duration = p_duration, parent_task_id = p_parent_task_id,
            assigned_to = p_assigned_to, status = p_status, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 160. GetBudgetItemsWithToken
DROP PROCEDURE IF EXISTS `GetBudgetItemsWithToken`$$
CREATE PROCEDURE `GetBudgetItemsWithToken`(
    IN p_token VARCHAR(500),
    IN p_program_budget_id BIGINT
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `user_accounts` WHERE token = p_token AND token_expiry > NOW() AND is_active = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid or expired token';
    END IF;
    CALL GetBudgetItems(p_program_budget_id);
END$$

-- 161. GetMainBudgetsWithToken
DROP PROCEDURE IF EXISTS `GetMainBudgetsWithToken`$$
CREATE PROCEDURE `GetMainBudgetsWithToken`(
    IN p_token VARCHAR(500),
    IN p_fiscal_year INT,
    IN p_department_id INT
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `user_accounts` WHERE token = p_token AND token_expiry > NOW() AND is_active = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid or expired token';
    END IF;
    CALL GetMainBudgets(p_fiscal_year, p_department_id);
END$$

-- 162. GetUserAccountByToken
DROP PROCEDURE IF EXISTS `GetUserAccountByToken`$$
CREATE PROCEDURE `GetUserAccountByToken`(IN p_token VARCHAR(500))
BEGIN
    SELECT ua.id, ua.username, ua.email, ua.is_active,
           ua.user_level_id, ua.department_id, ua.people_master_id,
           pm.first_name, pm.last_name, pm.middle_name, pm.phone_number,
           ul.level_name, ul.permissions,
           d.department_name
    FROM `user_accounts` ua
    LEFT JOIN `people_master` pm ON ua.people_master_id = pm.id
    LEFT JOIN `user_level` ul ON ua.user_level_id = ul.id
    LEFT JOIN `department` d ON ua.department_id = d.id
    WHERE ua.token = p_token AND ua.token_expiry > NOW() AND ua.is_active = 1
    LIMIT 1;
END$$

-- 163. GetParentUnitConversion
DROP PROCEDURE IF EXISTS `GetParentUnitConversion`$$
CREATE PROCEDURE `GetParentUnitConversion`(
    IN p_master_transaction_item_id INT,
    IN p_from_unit_id INT
)
BEGIN
    SELECT uc.id, uc.from_unit_id, uc.to_unit_id, uc.conversion_factor,
           fu.unit_name AS from_unit_name, tu.unit_name AS to_unit_name
    FROM `unit_conversion` uc
    LEFT JOIN `units` fu ON uc.from_unit_id = fu.id
    LEFT JOIN `units` tu ON uc.to_unit_id = tu.id
    WHERE uc.master_transaction_item_id = p_master_transaction_item_id
      AND uc.from_unit_id = p_from_unit_id
      AND uc.is_active = 1
    LIMIT 1;
END$$

-- 164. GetProductionUnits
DROP PROCEDURE IF EXISTS `GetProductionUnits`$$
CREATE PROCEDURE `GetProductionUnits`(IN p_master_transaction_item_id INT)
BEGIN
    SELECT u.id, u.unit_name, u.unit_abbreviation,
           uc.conversion_factor
    FROM `units` u
    LEFT JOIN `unit_conversion` uc ON uc.to_unit_id = u.id
        AND uc.master_transaction_item_id = p_master_transaction_item_id
        AND uc.is_active = 1
    WHERE u.is_active = 1
    ORDER BY u.unit_name;
END$$

-- 165. GetDirectIssuanceItems
DROP PROCEDURE IF EXISTS `GetDirectIssuanceItems`$$
CREATE PROCEDURE `GetDirectIssuanceItems`(IN p_department_id INT)
BEGIN
    SELECT mti.id, mti.item_code, mti.item_name, mti.unit_price,
           u.unit_name, u.unit_abbreviation,
           ic.category_name,
           IFNULL(SUM(ij.quantity), 0) AS available_quantity
    FROM `mastertransactionitem` mti
    LEFT JOIN `units` u ON mti.unit_id = u.id
    LEFT JOIN `item_category` ic ON mti.category_id = ic.id
    LEFT JOIN `inventory_journal` ij ON ij.master_transaction_item_id = mti.id
    WHERE mti.is_active = 1
    GROUP BY mti.id, mti.item_code, mti.item_name, mti.unit_price,
             u.unit_name, u.unit_abbreviation, ic.category_name
    HAVING IFNULL(SUM(ij.quantity), 0) > 0
    ORDER BY mti.item_name;
END$$

-- 166. GetPurchaseOrderItemAndJournal
DROP PROCEDURE IF EXISTS `GetPurchaseOrderItemAndJournal`$$
CREATE PROCEDURE `GetPurchaseOrderItemAndJournal`(IN p_purchase_order_id INT)
BEGIN
    SELECT poi.id, poi.purchase_order_id, poi.quantity, poi.unit_price, poi.total_price,
           poi.received_quantity, poi.remarks,
           mti.item_code, mti.item_name,
           u.unit_name,
           ij.id AS journal_id, ij.movement_type, ij.quantity AS journal_quantity, ij.journal_date
    FROM `purchaseorderitem` poi
    LEFT JOIN `mastertransactionitem` mti ON poi.master_transaction_item_id = mti.id
    LEFT JOIN `units` u ON poi.unit_id = u.id
    LEFT JOIN `inventory_journal` ij ON ij.reference_id = poi.purchase_order_id
        AND ij.reference_type = 'PURCHASE_ORDER'
        AND ij.master_transaction_item_id = poi.master_transaction_item_id
    WHERE poi.purchase_order_id = p_purchase_order_id
    ORDER BY poi.id;
END$$

-- 167. UpdateUacs
DROP PROCEDURE IF EXISTS `UpdateUacs`$$
CREATE PROCEDURE `UpdateUacs`(
    IN p_id INT,
    IN p_uacs_code VARCHAR(50),
    IN p_uacs_name VARCHAR(500),
    IN p_account_type VARCHAR(100),
    IN p_is_active TINYINT(1)
)
BEGIN
    UPDATE `uacs`
    SET uacs_code = p_uacs_code, uacs_name = p_uacs_name,
        account_type = p_account_type, is_active = p_is_active, updated_at = NOW()
    WHERE id = p_id;
    SELECT ROW_COUNT() AS updated_rows;
END$$

-- 168. GetInventoryJournal
DROP PROCEDURE IF EXISTS `GetInventoryJournal`$$
CREATE PROCEDURE `GetInventoryJournal`(
    IN p_master_transaction_item_id INT,
    IN p_date_from DATE,
    IN p_date_to DATE
)
BEGIN
    SELECT ij.id, ij.master_transaction_item_id, ij.movement_type, ij.quantity,
           ij.unit_id, ij.reference_id, ij.reference_type, ij.journal_date, ij.remarks,
           mti.item_code, mti.item_name,
           u.unit_name
    FROM `inventory_journal` ij
    LEFT JOIN `mastertransactionitem` mti ON ij.master_transaction_item_id = mti.id
    LEFT JOIN `units` u ON ij.unit_id = u.id
    WHERE (p_master_transaction_item_id IS NULL OR ij.master_transaction_item_id = p_master_transaction_item_id)
      AND (p_date_from IS NULL OR DATE(ij.journal_date) >= p_date_from)
      AND (p_date_to IS NULL OR DATE(ij.journal_date) <= p_date_to)
    ORDER BY ij.journal_date DESC, ij.id DESC;
END$$

-- 169. GetItemsWithVariants
DROP PROCEDURE IF EXISTS `GetItemsWithVariants`$$
CREATE PROCEDURE `GetItemsWithVariants`()
BEGIN
    SELECT mti.id, mti.item_code, mti.item_name, mti.has_variants,
           u.unit_name, ic.category_name,
           COUNT(iv.id) AS variant_count
    FROM `mastertransactionitem` mti
    LEFT JOIN `units` u ON mti.unit_id = u.id
    LEFT JOIN `item_category` ic ON mti.category_id = ic.id
    LEFT JOIN `item_variant` iv ON iv.master_transaction_item_id = mti.id
    WHERE mti.has_variants = 1 AND mti.is_active = 1
    GROUP BY mti.id, mti.item_code, mti.item_name, mti.has_variants, u.unit_name, ic.category_name
    ORDER BY mti.item_name;
END$$

-- 170. SaveItemVariants
DROP PROCEDURE IF EXISTS `SaveItemVariants`$$
CREATE PROCEDURE `SaveItemVariants`(
    IN p_master_transaction_item_id INT,
    IN p_variant_name VARCHAR(255),
    IN p_variant_value VARCHAR(255)
)
BEGIN
    INSERT INTO `item_variant` (master_transaction_item_id, variant_name, variant_value, created_at, updated_at)
    VALUES (p_master_transaction_item_id, p_variant_name, p_variant_value, NOW(), NOW());
    UPDATE `mastertransactionitem` SET has_variants = 1, updated_at = NOW() WHERE id = p_master_transaction_item_id;
    SELECT LAST_INSERT_ID() AS new_id;
END$$

-- 171. GetUserAccountsByUsernameAndPassword
DROP PROCEDURE IF EXISTS `GetUserAccountsByUsernameAndPassword`$$
CREATE PROCEDURE `GetUserAccountsByUsernameAndPassword`(
    IN p_username VARCHAR(255),
    IN p_password VARCHAR(500)
)
BEGIN
    DECLARE v_new_token VARCHAR(500);
    DECLARE v_user_id INT;

    SELECT id INTO v_user_id
    FROM `user_accounts`
    WHERE username = p_username AND password = p_password AND is_active = 1
    LIMIT 1;

    IF v_user_id IS NOT NULL THEN
        SET v_new_token = UUID();
        UPDATE `user_accounts`
        SET token = v_new_token, token_expiry = DATE_ADD(NOW(), INTERVAL 24 HOUR), updated_at = NOW()
        WHERE id = v_user_id;

        SELECT ua.id, ua.username, ua.email, ua.is_active, v_new_token AS token,
               pm.first_name, pm.last_name, pm.middle_name,
               ul.level_name, ul.permissions,
               d.department_name, ua.department_id, ua.user_level_id
        FROM `user_accounts` ua
        LEFT JOIN `people_master` pm ON ua.people_master_id = pm.id
        LEFT JOIN `user_level` ul ON ua.user_level_id = ul.id
        LEFT JOIN `department` d ON ua.department_id = d.id
        WHERE ua.id = v_user_id;
    ELSE
        SELECT NULL AS id, NULL AS username, NULL AS email, NULL AS is_active, NULL AS token,
               NULL AS first_name, NULL AS last_name, NULL AS middle_name,
               NULL AS level_name, NULL AS permissions,
               NULL AS department_name, NULL AS department_id, NULL AS user_level_id;
    END IF;
END$$

-- 172. GetItemWithVariantsHeader
DROP PROCEDURE IF EXISTS `GetItemWithVariantsHeader`$$
CREATE PROCEDURE `GetItemWithVariantsHeader`(IN p_master_transaction_item_id INT)
BEGIN
    SELECT mti.id, mti.item_code, mti.item_name, mti.item_description,
           mti.has_variants, mti.unit_price,
           u.unit_name, ic.category_name
    FROM `mastertransactionitem` mti
    LEFT JOIN `units` u ON mti.unit_id = u.id
    LEFT JOIN `item_category` ic ON mti.category_id = ic.id
    WHERE mti.id = p_master_transaction_item_id;
END$$

-- 173. GetItemVariants
DROP PROCEDURE IF EXISTS `GetItemVariants`$$
CREATE PROCEDURE `GetItemVariants`(IN p_master_transaction_item_id INT)
BEGIN
    SELECT id, master_transaction_item_id, variant_name, variant_value, created_at, updated_at
    FROM `item_variant`
    WHERE master_transaction_item_id = p_master_transaction_item_id
    ORDER BY variant_name, variant_value;
END$$

-- 174. SearchInventoryJournalEntriesByName
DROP PROCEDURE IF EXISTS `SearchInventoryJournalEntriesByName`$$
CREATE PROCEDURE `SearchInventoryJournalEntriesByName`(IN p_search VARCHAR(255))
BEGIN
    SELECT ij.id, ij.movement_type, ij.quantity, ij.journal_date, ij.remarks,
           mti.item_code, mti.item_name,
           u.unit_name
    FROM `inventory_journal` ij
    INNER JOIN `mastertransactionitem` mti ON ij.master_transaction_item_id = mti.id
    LEFT JOIN `units` u ON ij.unit_id = u.id
    WHERE mti.item_name LIKE CONCAT('%', p_search, '%')
       OR mti.item_code LIKE CONCAT('%', p_search, '%')
    ORDER BY ij.journal_date DESC;
END$$

-- 175. GetOnHandInventoryList
-- NOTE: requires 'inventory' database/schema
DROP PROCEDURE IF EXISTS `GetOnHandInventoryList`$$
CREATE PROCEDURE `GetOnHandInventoryList`(
    IN p_warehouse_id INT,
    IN p_search VARCHAR(255)
)
BEGIN
    SELECT mti.id AS master_transaction_item_id, mti.item_code, mti.item_name,
           w.warehouse_name, b.bin_code,
           ii.quantity_on_hand,
           u.unit_name, u.unit_abbreviation
    FROM `inventory`.`inventory_items` ii
    LEFT JOIN `inventory`.`bins` b ON ii.bin_id = b.id
    LEFT JOIN `inventory`.`warehouses` w ON b.warehouse_id = w.id
    LEFT JOIN `mastertransactionitem` mti ON ii.master_transaction_item_id = mti.id
    LEFT JOIN `units` u ON mti.unit_id = u.id
    WHERE (p_warehouse_id IS NULL OR w.id = p_warehouse_id)
      AND (p_search IS NULL OR mti.item_name LIKE CONCAT('%', p_search, '%') OR mti.item_code LIKE CONCAT('%', p_search, '%'))
    ORDER BY mti.item_name;
END$$

-- 176. GetUserWarehouse
DROP PROCEDURE IF EXISTS `GetUserWarehouse`$$
CREATE PROCEDURE `GetUserWarehouse`(IN p_user_account_id INT)
BEGIN
    SELECT wu.id, wu.warehouse_id, wu.is_active,
           ua.username
    FROM `warehouse_users` wu
    LEFT JOIN `user_accounts` ua ON wu.user_account_id = ua.id
    WHERE wu.user_account_id = p_user_account_id AND wu.is_active = 1;
END$$

-- 177. GetPointOfSales
DROP PROCEDURE IF EXISTS `GetPointOfSales`$$
CREATE PROCEDURE `GetPointOfSales`(
    IN p_customer_id INT,
    IN p_status VARCHAR(50),
    IN p_date_from DATE,
    IN p_date_to DATE
)
BEGIN
    SELECT pos.id, pos.transaction_number, pos.transaction_date,
           pos.total_amount, pos.status, pos.remarks,
           c.customer_name, c.contact_person
    FROM `point_of_sale` pos
    LEFT JOIN `customer` c ON pos.customer_id = c.id
    WHERE (p_customer_id IS NULL OR pos.customer_id = p_customer_id)
      AND (p_status IS NULL OR pos.status = p_status)
      AND (p_date_from IS NULL OR DATE(pos.transaction_date) >= p_date_from)
      AND (p_date_to IS NULL OR DATE(pos.transaction_date) <= p_date_to)
    ORDER BY pos.transaction_date DESC;
END$$

-- 178. InsertOrUpdatePointOfSale
DROP PROCEDURE IF EXISTS `InsertOrUpdatePointOfSale`$$
CREATE PROCEDURE `InsertOrUpdatePointOfSale`(
    IN p_id INT,
    IN p_transaction_number VARCHAR(100),
    IN p_transaction_date DATETIME,
    IN p_customer_id INT,
    IN p_total_amount DECIMAL(18,2),
    IN p_status VARCHAR(50),
    IN p_remarks LONGTEXT
)
BEGIN
    IF p_id IS NULL OR p_id = 0 THEN
        INSERT INTO `point_of_sale` (transaction_number, transaction_date, customer_id, total_amount, status, remarks, created_at, updated_at)
        VALUES (p_transaction_number, p_transaction_date, p_customer_id, p_total_amount, p_status, p_remarks, NOW(), NOW());
        SELECT LAST_INSERT_ID() AS new_id;
    ELSE
        UPDATE `point_of_sale`
        SET transaction_number = p_transaction_number, transaction_date = p_transaction_date,
            customer_id = p_customer_id, total_amount = p_total_amount,
            status = p_status, remarks = p_remarks, updated_at = NOW()
        WHERE id = p_id;
        SELECT p_id AS new_id;
    END IF;
END$$

-- 179. GetPointOfSale
DROP PROCEDURE IF EXISTS `GetPointOfSale`$$
CREATE PROCEDURE `GetPointOfSale`(IN p_id INT)
BEGIN
    SELECT pos.id, pos.transaction_number, pos.transaction_date, pos.total_amount, pos.status, pos.remarks,
           c.customer_name, c.contact_person, c.email
    FROM `point_of_sale` pos
    LEFT JOIN `customer` c ON pos.customer_id = c.id
    WHERE pos.id = p_id;

    SELECT posi.id, posi.quantity, posi.unit_price, posi.total_price, posi.remarks,
           mti.item_code, mti.item_name,
           u.unit_name, u.unit_abbreviation
    FROM `point_of_sale_item` posi
    LEFT JOIN `mastertransactionitem` mti ON posi.master_transaction_item_id = mti.id
    LEFT JOIN `units` u ON posi.unit_id = u.id
    WHERE posi.point_of_sale_id = p_id;
END$$

DELIMITER ;

SET FOREIGN_KEY_CHECKS = 1;
