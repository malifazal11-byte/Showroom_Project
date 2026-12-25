-- Generated from a verified PostgreSQL metadata snapshot.
-- No production rows or secrets are included.
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS=0;

CREATE TABLE IF NOT EXISTS `audit_logs` (
  `id` BIGINT NOT NULL,
  `tenant_id` CHAR(36) NULL,
  `actor_id` CHAR(36) NULL,
  `action` TEXT NOT NULL,
  `entity` TEXT NOT NULL,
  `entity_id` TEXT NULL,
  `before` JSON NULL,
  `after` JSON NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `audit_logs_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `branches` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `name` TEXT NOT NULL,
  `city` TEXT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `branches_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `broker_payments` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `broker_id` CHAR(36) NOT NULL,
  `amount_pkr` DECIMAL(24, 2) NOT NULL,
  `paid_on` DATE NOT NULL DEFAULT (CURRENT_DATE),
  `note` TEXT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `partner_id` CHAR(36) NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `broker_payments_broker_id_fkey` FOREIGN KEY (`broker_id`) REFERENCES `brokers` (`id`),
  CONSTRAINT `broker_payments_partner_id_fkey` FOREIGN KEY (`partner_id`) REFERENCES `partners` (`id`),
  CONSTRAINT `broker_payments_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `brokers` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `name` TEXT NOT NULL,
  `phone` TEXT NOT NULL,
  `id_card` TEXT NOT NULL,
  `address` TEXT NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `brokers_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `customers` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `name` TEXT NOT NULL,
  `phone` TEXT NOT NULL,
  `phone_key` TEXT NOT NULL,
  `email` TEXT NULL,
  `city` TEXT NULL,
  `budget_min_pkr` DECIMAL(24, 2) NULL,
  `budget_max_pkr` DECIMAL(24, 2) NULL,
  `preferences` TEXT NULL,
  `source` TEXT NOT NULL DEFAULT 'walk_in',
  `created_by` CHAR(36) NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `customers_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `document_counters` (
  `tenant_id` CHAR(36) NOT NULL,
  `kind` TEXT NOT NULL,
  `year` INT NOT NULL,
  `next_value` INT NOT NULL DEFAULT 1,
  PRIMARY KEY (`tenant_id`, `tenant_id`, `tenant_id`, `kind`, `kind`, `kind`, `year`, `year`, `year`),
  CONSTRAINT `document_counters_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `follow_ups` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `lead_id` CHAR(36) NOT NULL,
  `kind` TEXT NOT NULL DEFAULT 'call',
  `due_at` DATETIME(3) NOT NULL,
  `note` TEXT NULL,
  `assigned_to` CHAR(36) NULL,
  `completed_at` DATETIME(3) NULL,
  `completed_by` CHAR(36) NULL,
  `outcome` TEXT NULL,
  `created_by` CHAR(36) NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `follow_ups_tenant_id_lead_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `leads` (`id`),
  CONSTRAINT `follow_ups_tenant_id_lead_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `leads` (`tenant_id`),
  CONSTRAINT `follow_ups_tenant_id_lead_id_fkey` FOREIGN KEY (`lead_id`) REFERENCES `leads` (`id`),
  CONSTRAINT `follow_ups_tenant_id_lead_id_fkey` FOREIGN KEY (`lead_id`) REFERENCES `leads` (`tenant_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `inquiries` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `vehicle_id` CHAR(36) NULL,
  `kind` TEXT NOT NULL,
  `name` TEXT NOT NULL,
  `phone` TEXT NOT NULL,
  `email` TEXT NULL,
  `message` TEXT NULL,
  `details` JSON NOT NULL DEFAULT '{}',
  `ip_hash` TEXT NULL,
  `status` TEXT NOT NULL DEFAULT 'new',
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `inquiries_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`),
  CONSTRAINT `inquiries_tenant_id_vehicle_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicles` (`id`),
  CONSTRAINT `inquiries_tenant_id_vehicle_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicles` (`tenant_id`),
  CONSTRAINT `inquiries_tenant_id_vehicle_id_fkey` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`tenant_id`),
  CONSTRAINT `inquiries_tenant_id_vehicle_id_fkey` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `invoices` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `sale_id` CHAR(36) NOT NULL,
  `number` TEXT NOT NULL,
  `issued_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `issued_by` CHAR(36) NULL,
  `total_pkr` DECIMAL(24, 2) NOT NULL,
  `snapshot` JSON NOT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `invoices_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`),
  CONSTRAINT `invoices_tenant_id_sale_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `sales` (`id`),
  CONSTRAINT `invoices_tenant_id_sale_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `sales` (`tenant_id`),
  CONSTRAINT `invoices_tenant_id_sale_id_fkey` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`tenant_id`),
  CONSTRAINT `invoices_tenant_id_sale_id_fkey` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `lead_activities` (
  `id` BIGINT NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `lead_id` CHAR(36) NOT NULL,
  `kind` TEXT NOT NULL,
  `body` TEXT NULL,
  `meta` JSON NOT NULL DEFAULT '{}',
  `actor_id` CHAR(36) NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `lead_activities_tenant_id_lead_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `leads` (`tenant_id`),
  CONSTRAINT `lead_activities_tenant_id_lead_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `leads` (`id`),
  CONSTRAINT `lead_activities_tenant_id_lead_id_fkey` FOREIGN KEY (`lead_id`) REFERENCES `leads` (`tenant_id`),
  CONSTRAINT `lead_activities_tenant_id_lead_id_fkey` FOREIGN KEY (`lead_id`) REFERENCES `leads` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `leads` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `customer_id` CHAR(36) NOT NULL,
  `vehicle_id` CHAR(36) NULL,
  `source` TEXT NOT NULL,
  `kind` TEXT NOT NULL DEFAULT 'buy',
  `status` TEXT NOT NULL DEFAULT 'new',
  `assigned_to` CHAR(36) NULL,
  `lost_reason` TEXT NULL,
  `inquiry_id` CHAR(36) NULL,
  `created_by` CHAR(36) NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `last_activity_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `closed_at` DATETIME(3) NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `leads_inquiry_id_fkey` FOREIGN KEY (`inquiry_id`) REFERENCES `inquiries` (`id`),
  CONSTRAINT `leads_tenant_id_customer_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `customers` (`tenant_id`),
  CONSTRAINT `leads_tenant_id_customer_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `leads_tenant_id_customer_id_fkey` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`tenant_id`),
  CONSTRAINT `leads_tenant_id_customer_id_fkey` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `leads_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`),
  CONSTRAINT `leads_tenant_id_vehicle_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicles` (`id`),
  CONSTRAINT `leads_tenant_id_vehicle_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicles` (`tenant_id`),
  CONSTRAINT `leads_tenant_id_vehicle_id_fkey` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`tenant_id`),
  CONSTRAINT `leads_tenant_id_vehicle_id_fkey` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `memberships` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `role` TEXT NOT NULL,
  `branch_id` CHAR(36) NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `memberships_tenant_id_branch_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `branches` (`tenant_id`),
  CONSTRAINT `memberships_tenant_id_branch_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `memberships_tenant_id_branch_id_fkey` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`tenant_id`),
  CONSTRAINT `memberships_tenant_id_branch_id_fkey` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `memberships_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `partner_investments` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `partner_id` CHAR(36) NOT NULL,
  `amount_pkr` DECIMAL(24, 2) NOT NULL,
  `invested_on` DATE NOT NULL DEFAULT (CURRENT_DATE),
  `note` TEXT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `partner_investments_partner_id_fkey` FOREIGN KEY (`partner_id`) REFERENCES `partners` (`id`),
  CONSTRAINT `partner_investments_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `partners` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `name` TEXT NOT NULL,
  `phone` TEXT NOT NULL,
  `id_card` TEXT NOT NULL,
  `address` TEXT NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `partners_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `payments` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `sale_id` CHAR(36) NOT NULL,
  `kind` TEXT NOT NULL,
  `method` TEXT NOT NULL,
  `amount_pkr` DECIMAL(24, 2) NOT NULL,
  `received_on` DATE NOT NULL DEFAULT (CURRENT_DATE),
  `reference` TEXT NULL,
  `note` TEXT NULL,
  `receipt_number` TEXT NOT NULL,
  `received_by` CHAR(36) NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `voided_at` DATETIME(3) NULL,
  `voided_by` CHAR(36) NULL,
  `void_reason` TEXT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `payments_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`),
  CONSTRAINT `payments_tenant_id_sale_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `sales` (`tenant_id`),
  CONSTRAINT `payments_tenant_id_sale_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `sales` (`id`),
  CONSTRAINT `payments_tenant_id_sale_id_fkey` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`tenant_id`),
  CONSTRAINT `payments_tenant_id_sale_id_fkey` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `plans` (
  `id` CHAR(36) NOT NULL,
  `code` TEXT NOT NULL,
  `name` TEXT NOT NULL,
  `price_pkr` DECIMAL(24, 2) NOT NULL,
  `billing_period` TEXT NOT NULL,
  `trial_days` INT NOT NULL DEFAULT 0,
  `max_staff` INT NULL,
  `max_vehicles` INT NULL,
  `max_storage_mb` INT NULL,
  `features` TEXT NOT NULL DEFAULT '{}'::text[],
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `is_default` TINYINT(1) NOT NULL DEFAULT 0,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `platform_admins` (
  `user_id` CHAR(36) NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `publishing_jobs` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `post_id` CHAR(36) NOT NULL,
  `provider` TEXT NOT NULL,
  `account_id` CHAR(36) NULL,
  `caption` TEXT NOT NULL,
  `status` TEXT NOT NULL DEFAULT 'pending',
  `scheduled_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `attempts` INT NOT NULL DEFAULT 0,
  `max_attempts` INT NOT NULL DEFAULT 3,
  `next_attempt_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `locked_at` DATETIME(3) NULL,
  `external_id` TEXT NULL,
  `external_url` TEXT NULL,
  `published_manually` TINYINT(1) NOT NULL DEFAULT 0,
  `last_error` TEXT NULL,
  `published_at` DATETIME(3) NULL,
  `created_by` CHAR(36) NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `publishing_jobs_tenant_id_account_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `social_accounts` (`id`),
  CONSTRAINT `publishing_jobs_tenant_id_account_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `social_accounts` (`tenant_id`),
  CONSTRAINT `publishing_jobs_tenant_id_account_id_fkey` FOREIGN KEY (`account_id`) REFERENCES `social_accounts` (`id`),
  CONSTRAINT `publishing_jobs_tenant_id_account_id_fkey` FOREIGN KEY (`account_id`) REFERENCES `social_accounts` (`tenant_id`),
  CONSTRAINT `publishing_jobs_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`),
  CONSTRAINT `publishing_jobs_tenant_id_post_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `social_posts` (`id`),
  CONSTRAINT `publishing_jobs_tenant_id_post_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `social_posts` (`tenant_id`),
  CONSTRAINT `publishing_jobs_tenant_id_post_id_fkey` FOREIGN KEY (`post_id`) REFERENCES `social_posts` (`tenant_id`),
  CONSTRAINT `publishing_jobs_tenant_id_post_id_fkey` FOREIGN KEY (`post_id`) REFERENCES `social_posts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `publishing_logs` (
  `id` BIGINT NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `job_id` CHAR(36) NOT NULL,
  `event` TEXT NOT NULL,
  `detail` JSON NOT NULL DEFAULT '{}',
  `actor_id` CHAR(36) NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `publishing_logs_job_id_fkey` FOREIGN KEY (`job_id`) REFERENCES `publishing_jobs` (`id`),
  CONSTRAINT `publishing_logs_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `sales` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `vehicle_id` CHAR(36) NOT NULL,
  `customer_id` CHAR(36) NOT NULL,
  `lead_id` CHAR(36) NULL,
  `salesperson_id` CHAR(36) NOT NULL,
  `status` TEXT NOT NULL DEFAULT 'draft',
  `sale_price_pkr` DECIMAL(24, 2) NOT NULL,
  `sale_date` DATE NOT NULL DEFAULT (CURRENT_DATE),
  `notes` TEXT NULL,
  `created_by` CHAR(36) NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `finalized_at` DATETIME(3) NULL,
  `finalized_by` CHAR(36) NULL,
  `cancelled_at` DATETIME(3) NULL,
  `cancelled_by` CHAR(36) NULL,
  `cancel_reason` TEXT NULL,
  `broker_id` CHAR(36) NULL,
  `broker_commission_pkr` DECIMAL(24, 2) NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `sales_broker_id_fkey` FOREIGN KEY (`broker_id`) REFERENCES `brokers` (`id`),
  CONSTRAINT `sales_tenant_id_customer_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `customers` (`tenant_id`),
  CONSTRAINT `sales_tenant_id_customer_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `sales_tenant_id_customer_id_fkey` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`tenant_id`),
  CONSTRAINT `sales_tenant_id_customer_id_fkey` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `sales_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`),
  CONSTRAINT `sales_tenant_id_lead_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `leads` (`tenant_id`),
  CONSTRAINT `sales_tenant_id_lead_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `leads` (`id`),
  CONSTRAINT `sales_tenant_id_lead_id_fkey` FOREIGN KEY (`lead_id`) REFERENCES `leads` (`tenant_id`),
  CONSTRAINT `sales_tenant_id_lead_id_fkey` FOREIGN KEY (`lead_id`) REFERENCES `leads` (`id`),
  CONSTRAINT `sales_tenant_id_vehicle_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicles` (`tenant_id`),
  CONSTRAINT `sales_tenant_id_vehicle_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicles` (`id`),
  CONSTRAINT `sales_tenant_id_vehicle_id_fkey` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`),
  CONSTRAINT `sales_tenant_id_vehicle_id_fkey` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`tenant_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `social_accounts` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `provider` TEXT NOT NULL,
  `external_account_id` TEXT NOT NULL,
  `display_name` TEXT NOT NULL,
  `status` TEXT NOT NULL DEFAULT 'connected',
  `scopes` TEXT NOT NULL DEFAULT '{}'::text[],
  `access_token_enc` TEXT NULL,
  `refresh_token_enc` TEXT NULL,
  `token_expires_at` DATETIME(3) NULL,
  `last_error` TEXT NULL,
  `connected_by` CHAR(36) NULL,
  `connected_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `social_accounts_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `social_posts` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `vehicle_id` CHAR(36) NOT NULL,
  `image_ids` TEXT NOT NULL DEFAULT '{}'::uuid[],
  `created_by` CHAR(36) NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `social_posts_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`),
  CONSTRAINT `social_posts_tenant_id_vehicle_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicles` (`id`),
  CONSTRAINT `social_posts_tenant_id_vehicle_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicles` (`tenant_id`),
  CONSTRAINT `social_posts_tenant_id_vehicle_id_fkey` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`),
  CONSTRAINT `social_posts_tenant_id_vehicle_id_fkey` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`tenant_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `subscriptions` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `plan_id` CHAR(36) NOT NULL,
  `status` TEXT NOT NULL,
  `trial_ends_at` DATETIME(3) NULL,
  `current_period_end` DATETIME(3) NULL,
  `cancelled_at` DATETIME(3) NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `subscriptions_plan_id_fkey` FOREIGN KEY (`plan_id`) REFERENCES `plans` (`id`),
  CONSTRAINT `subscriptions_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `tenant_branding` (
  `tenant_id` CHAR(36) NOT NULL,
  `logo_path` TEXT NULL,
  `primary_color` TEXT NOT NULL DEFAULT '#16181d',
  `accent_color` TEXT NOT NULL DEFAULT '#b4532a',
  `tagline` TEXT NULL,
  `phone` TEXT NULL,
  `whatsapp` TEXT NULL,
  `email` TEXT NULL,
  `address` TEXT NULL,
  `city` TEXT NULL,
  `social_links` JSON NOT NULL DEFAULT '{}',
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `site_style` TEXT NOT NULL DEFAULT 'classic',
  `hero_headline` TEXT NULL,
  `hero_subline` TEXT NULL,
  `seo_title` TEXT NULL,
  `seo_description` TEXT NULL,
  `seo_keywords` TEXT NOT NULL DEFAULT '{}'::text[],
  PRIMARY KEY (`tenant_id`),
  CONSTRAINT `tenant_branding_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `tenant_domains` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `domain` TEXT NOT NULL,
  `kind` TEXT NOT NULL,
  `verified_at` DATETIME(3) NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `tenant_domains_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `tenants` (
  `id` CHAR(36) NOT NULL,
  `slug` TEXT NOT NULL,
  `name` TEXT NOT NULL,
  `status` TEXT NOT NULL DEFAULT 'pending',
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `vehicle_body_panels` (
  `tenant_id` CHAR(36) NOT NULL,
  `inspection_id` CHAR(36) NOT NULL,
  `panel` TEXT NOT NULL,
  `condition` TEXT NOT NULL DEFAULT 'not_inspected',
  `notes` TEXT NULL,
  PRIMARY KEY (`inspection_id`, `inspection_id`, `panel`, `panel`),
  CONSTRAINT `vehicle_body_panels_tenant_id_inspection_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicle_inspections` (`tenant_id`),
  CONSTRAINT `vehicle_body_panels_tenant_id_inspection_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicle_inspections` (`id`),
  CONSTRAINT `vehicle_body_panels_tenant_id_inspection_id_fkey` FOREIGN KEY (`inspection_id`) REFERENCES `vehicle_inspections` (`id`),
  CONSTRAINT `vehicle_body_panels_tenant_id_inspection_id_fkey` FOREIGN KEY (`inspection_id`) REFERENCES `vehicle_inspections` (`tenant_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `vehicle_documents` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `vehicle_id` CHAR(36) NOT NULL,
  `kind` TEXT NOT NULL,
  `file_name` TEXT NOT NULL,
  `storage_path` TEXT NOT NULL,
  `mime` TEXT NOT NULL,
  `size_bytes` BIGINT NOT NULL,
  `uploaded_by` CHAR(36) NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `vehicle_documents_tenant_id_vehicle_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicles` (`id`),
  CONSTRAINT `vehicle_documents_tenant_id_vehicle_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicles` (`tenant_id`),
  CONSTRAINT `vehicle_documents_tenant_id_vehicle_id_fkey` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`),
  CONSTRAINT `vehicle_documents_tenant_id_vehicle_id_fkey` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`tenant_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `vehicle_expenses` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `vehicle_id` CHAR(36) NOT NULL,
  `category` TEXT NOT NULL,
  `amount_pkr` DECIMAL(24, 2) NOT NULL,
  `incurred_on` DATE NOT NULL DEFAULT (CURRENT_DATE),
  `vendor` TEXT NULL,
  `note` TEXT NULL,
  `created_by` CHAR(36) NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `voided_at` DATETIME(3) NULL,
  `voided_by` CHAR(36) NULL,
  `void_reason` TEXT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `vehicle_expenses_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`),
  CONSTRAINT `vehicle_expenses_tenant_id_vehicle_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicles` (`id`),
  CONSTRAINT `vehicle_expenses_tenant_id_vehicle_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicles` (`tenant_id`),
  CONSTRAINT `vehicle_expenses_tenant_id_vehicle_id_fkey` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`tenant_id`),
  CONSTRAINT `vehicle_expenses_tenant_id_vehicle_id_fkey` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `vehicle_images` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `vehicle_id` CHAR(36) NOT NULL,
  `storage_path` TEXT NOT NULL,
  `position` INT NOT NULL DEFAULT 0,
  `is_cover` TINYINT(1) NOT NULL DEFAULT 0,
  `alt` TEXT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `kind` TEXT NOT NULL DEFAULT 'exterior',
  `panel` TEXT NULL,
  `thumb_path` TEXT NULL,
  `mime` TEXT NOT NULL DEFAULT 'image/webp',
  `size_bytes` BIGINT NOT NULL DEFAULT 0,
  `width` INT NULL,
  `height` INT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `vehicle_images_tenant_id_vehicle_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicles` (`id`),
  CONSTRAINT `vehicle_images_tenant_id_vehicle_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicles` (`tenant_id`),
  CONSTRAINT `vehicle_images_tenant_id_vehicle_id_fkey` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`tenant_id`),
  CONSTRAINT `vehicle_images_tenant_id_vehicle_id_fkey` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `vehicle_inspections` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `vehicle_id` CHAR(36) NOT NULL,
  `status` TEXT NOT NULL DEFAULT 'draft',
  `notes` TEXT NULL,
  `public_summary` TEXT NULL,
  `inspected_by` CHAR(36) NULL,
  `approved_by` CHAR(36) NULL,
  `approved_at` DATETIME(3) NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  CONSTRAINT `vehicle_inspections_tenant_id_vehicle_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicles` (`tenant_id`),
  CONSTRAINT `vehicle_inspections_tenant_id_vehicle_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicles` (`id`),
  CONSTRAINT `vehicle_inspections_tenant_id_vehicle_id_fkey` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`tenant_id`),
  CONSTRAINT `vehicle_inspections_tenant_id_vehicle_id_fkey` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `vehicle_mechanical_checks` (
  `tenant_id` CHAR(36) NOT NULL,
  `inspection_id` CHAR(36) NOT NULL,
  `item` TEXT NOT NULL,
  `result` TEXT NOT NULL DEFAULT 'not_inspected',
  `notes` TEXT NULL,
  PRIMARY KEY (`inspection_id`, `inspection_id`, `item`, `item`),
  CONSTRAINT `vehicle_mechanical_checks_tenant_id_inspection_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicle_inspections` (`tenant_id`),
  CONSTRAINT `vehicle_mechanical_checks_tenant_id_inspection_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `vehicle_inspections` (`id`),
  CONSTRAINT `vehicle_mechanical_checks_tenant_id_inspection_id_fkey` FOREIGN KEY (`inspection_id`) REFERENCES `vehicle_inspections` (`tenant_id`),
  CONSTRAINT `vehicle_mechanical_checks_tenant_id_inspection_id_fkey` FOREIGN KEY (`inspection_id`) REFERENCES `vehicle_inspections` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `vehicles` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `branch_id` CHAR(36) NULL,
  `status` TEXT NOT NULL DEFAULT 'draft',
  `make` TEXT NOT NULL,
  `model` TEXT NOT NULL,
  `variant` TEXT NULL,
  `model_year` INT NOT NULL,
  `registration_year` INT NULL,
  `registration_city` TEXT NULL,
  `mileage_km` INT NULL,
  `engine_cc` INT NULL,
  `fuel` TEXT NULL,
  `transmission` TEXT NULL,
  `body_type` TEXT NULL,
  `exterior_color` TEXT NULL,
  `interior_color` TEXT NULL,
  `asking_price_pkr` DECIMAL(24, 2) NULL,
  `title` TEXT NULL,
  `description` TEXT NULL,
  `features` TEXT NOT NULL DEFAULT '{}'::text[],
  `published_at` DATETIME(3) NULL,
  `purchase_price_pkr` DECIMAL(24, 2) NULL,
  `acquisition_date` DATE NULL,
  `registration_number` TEXT NULL,
  `chassis_number` TEXT NULL,
  `engine_number` TEXT NULL,
  `created_by` CHAR(36) NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `summary` TEXT NULL,
  `vin` TEXT NULL,
  `previous_owners` INT NULL,
  `import_status` TEXT NULL,
  `documents_on_file` TEXT NOT NULL DEFAULT '{}'::text[],
  `internal_notes` TEXT NULL,
  `partner_id` CHAR(36) NULL,
  `broker_id` CHAR(36) NULL,
  `broker_commission_pkr` DECIMAL(24, 2) NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `vehicles_broker_id_fkey` FOREIGN KEY (`broker_id`) REFERENCES `brokers` (`id`),
  CONSTRAINT `vehicles_partner_id_fkey` FOREIGN KEY (`partner_id`) REFERENCES `partners` (`id`),
  CONSTRAINT `vehicles_tenant_id_branch_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `branches` (`tenant_id`),
  CONSTRAINT `vehicles_tenant_id_branch_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `vehicles_tenant_id_branch_id_fkey` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `vehicles_tenant_id_branch_id_fkey` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`tenant_id`),
  CONSTRAINT `vehicles_tenant_id_fkey` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX IF NOT EXISTS `audit_logs_tenant_id_created_at_idx` ON `audit_logs` (tenant_id, created_at);
CREATE UNIQUE INDEX IF NOT EXISTS `branches_tenant_id_id_key` ON `branches` (tenant_id, id);
CREATE INDEX IF NOT EXISTS `branches_tenant_id_idx` ON `branches` (tenant_id);
CREATE INDEX IF NOT EXISTS `broker_payments_broker_date` ON `broker_payments` (tenant_id, broker_id, paid_on);
CREATE UNIQUE INDEX IF NOT EXISTS `brokers_tenant_id_id_card_key` ON `brokers` (tenant_id, id_card);
CREATE INDEX IF NOT EXISTS `brokers_tenant_name` ON `brokers` (tenant_id, lower(name));
CREATE UNIQUE INDEX IF NOT EXISTS `customers_tenant_id_id_key` ON `customers` (tenant_id, id);
CREATE UNIQUE INDEX IF NOT EXISTS `customers_tenant_id_phone_key_key` ON `customers` (tenant_id, phone_key);
CREATE INDEX IF NOT EXISTS `follow_ups_lead_id_idx` ON `follow_ups` (lead_id);
CREATE INDEX IF NOT EXISTS `inquiries_ip_hash_created_at_idx` ON `inquiries` (ip_hash, created_at);
CREATE INDEX IF NOT EXISTS `inquiries_tenant_id_created_at_idx` ON `inquiries` (tenant_id, created_at);
CREATE UNIQUE INDEX IF NOT EXISTS `invoices_sale_id_key` ON `invoices` (sale_id);
CREATE UNIQUE INDEX IF NOT EXISTS `invoices_tenant_id_number_key` ON `invoices` (tenant_id, number);
CREATE INDEX IF NOT EXISTS `lead_activities_lead_id_created_at_idx` ON `lead_activities` (lead_id, created_at);
CREATE INDEX IF NOT EXISTS `leads_customer_id_idx` ON `leads` (customer_id);
CREATE UNIQUE INDEX IF NOT EXISTS `leads_inquiry_id_key` ON `leads` (inquiry_id);
CREATE INDEX IF NOT EXISTS `leads_tenant_id_assigned_to_idx` ON `leads` (tenant_id, assigned_to);
CREATE UNIQUE INDEX IF NOT EXISTS `leads_tenant_id_id_key` ON `leads` (tenant_id, id);
CREATE INDEX IF NOT EXISTS `leads_tenant_id_status_last_activity_at_idx` ON `leads` (tenant_id, status, last_activity_at);
CREATE UNIQUE INDEX IF NOT EXISTS `memberships_tenant_id_user_id_key` ON `memberships` (tenant_id, user_id);
CREATE INDEX IF NOT EXISTS `memberships_user_id_idx` ON `memberships` (user_id);
CREATE INDEX IF NOT EXISTS `partner_investments_partner_date` ON `partner_investments` (tenant_id, partner_id, invested_on, created_at);
CREATE UNIQUE INDEX IF NOT EXISTS `partners_tenant_id_id_card_key` ON `partners` (tenant_id, id_card);
CREATE INDEX IF NOT EXISTS `partners_tenant_name` ON `partners` (tenant_id, lower(name));
CREATE UNIQUE INDEX IF NOT EXISTS `payments_tenant_id_receipt_number_key` ON `payments` (tenant_id, receipt_number);
CREATE INDEX IF NOT EXISTS `payments_tenant_id_received_on_idx` ON `payments` (tenant_id, received_on);
CREATE INDEX IF NOT EXISTS `payments_tenant_id_sale_id_idx` ON `payments` (tenant_id, sale_id);
CREATE UNIQUE INDEX IF NOT EXISTS `plans_code_key` ON `plans` (code);
CREATE UNIQUE INDEX IF NOT EXISTS `plans_one_default` ON `plans` (is_default);
CREATE UNIQUE INDEX IF NOT EXISTS `publishing_jobs_post_id_provider_key` ON `publishing_jobs` (post_id, provider);
CREATE INDEX IF NOT EXISTS `publishing_jobs_tenant_id_created_at_idx` ON `publishing_jobs` (tenant_id, created_at);
CREATE INDEX IF NOT EXISTS `publishing_logs_job_id_id_idx` ON `publishing_logs` (job_id, id);
CREATE INDEX IF NOT EXISTS `sales_customer_id_idx` ON `sales` (customer_id);
CREATE UNIQUE INDEX IF NOT EXISTS `sales_tenant_id_id_key` ON `sales` (tenant_id, id);
CREATE INDEX IF NOT EXISTS `sales_tenant_id_salesperson_id_idx` ON `sales` (tenant_id, salesperson_id);
CREATE INDEX IF NOT EXISTS `sales_tenant_id_status_sale_date_idx` ON `sales` (tenant_id, status, sale_date);
CREATE UNIQUE INDEX IF NOT EXISTS `social_accounts_tenant_id_id_key` ON `social_accounts` (tenant_id, id);
CREATE UNIQUE INDEX IF NOT EXISTS `social_accounts_tenant_id_provider_external_account_id_key` ON `social_accounts` (tenant_id, provider, external_account_id);
CREATE INDEX IF NOT EXISTS `social_posts_tenant_id_created_at_idx` ON `social_posts` (tenant_id, created_at);
CREATE UNIQUE INDEX IF NOT EXISTS `social_posts_tenant_id_id_key` ON `social_posts` (tenant_id, id);
CREATE INDEX IF NOT EXISTS `social_posts_vehicle` ON `social_posts` (vehicle_id);
CREATE INDEX IF NOT EXISTS `subscriptions_plan_id_idx` ON `subscriptions` (plan_id);
CREATE UNIQUE INDEX IF NOT EXISTS `tenant_domains_domain_key` ON `tenant_domains` (domain);
CREATE INDEX IF NOT EXISTS `tenant_domains_tenant_id_idx` ON `tenant_domains` (tenant_id);
CREATE UNIQUE INDEX IF NOT EXISTS `tenants_slug_key` ON `tenants` (slug);
CREATE UNIQUE INDEX IF NOT EXISTS `vehicle_documents_storage_path_key` ON `vehicle_documents` (storage_path);
CREATE INDEX IF NOT EXISTS `vehicle_documents_vehicle_id_idx` ON `vehicle_documents` (vehicle_id);
CREATE INDEX IF NOT EXISTS `vehicle_expenses_tenant_id_incurred_on_idx` ON `vehicle_expenses` (tenant_id, incurred_on);
CREATE INDEX IF NOT EXISTS `vehicle_expenses_tenant_id_vehicle_id_idx` ON `vehicle_expenses` (tenant_id, vehicle_id);
CREATE UNIQUE INDEX IF NOT EXISTS `vehicle_images_one_cover` ON `vehicle_images` (vehicle_id);
CREATE INDEX IF NOT EXISTS `vehicle_images_vehicle_id_position_idx` ON `vehicle_images` (vehicle_id, "position");
CREATE UNIQUE INDEX IF NOT EXISTS `vehicle_inspections_tenant_id_id_key` ON `vehicle_inspections` (tenant_id, id);
CREATE INDEX IF NOT EXISTS `vehicle_inspections_vehicle_id_approved_at_idx` ON `vehicle_inspections` (vehicle_id, approved_at);
CREATE INDEX IF NOT EXISTS `vehicles_tenant_id_asking_price_pkr_idx` ON `vehicles` (tenant_id, asking_price_pkr);
CREATE UNIQUE INDEX IF NOT EXISTS `vehicles_tenant_id_id_key` ON `vehicles` (tenant_id, id);
CREATE INDEX IF NOT EXISTS `vehicles_tenant_id_make_model_idx` ON `vehicles` (tenant_id, make, model);
CREATE INDEX IF NOT EXISTS `vehicles_tenant_id_status_idx` ON `vehicles` (tenant_id, status);
SET FOREIGN_KEY_CHECKS=1;
