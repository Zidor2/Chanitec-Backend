-- MySQL Schema for Chanitec Pricing System

-- Create and use the database
CREATE DATABASE IF NOT EXISTS Chanitec;
USE Chanitec;

-- Clients table
CREATE TABLE IF NOT EXISTS clients (
    id CHAR(36) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255),
    phone VARCHAR(50),
    address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Sites table
CREATE TABLE IF NOT EXISTS sites (
    id CHAR(36) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    address TEXT,
    client_id CHAR(36) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE
);

-- Items table (catalog of available items)
CREATE TABLE IF NOT EXISTS items (
    id CHAR(36) PRIMARY KEY,
    description VARCHAR(255) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    quantity INT DEFAULT 0 COMMENT 'Available quantity in inventory',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Quotes table
CREATE TABLE IF NOT EXISTS quotes (
    internal_id INT AUTO_INCREMENT PRIMARY KEY,
    id VARCHAR(36) NOT NULL UNIQUE,
    client_name VARCHAR(255) NOT NULL,
    site_name VARCHAR(255) NOT NULL,
    object TEXT,
    date VARCHAR(255) NOT NULL,
    supply_description TEXT,
    labor_description TEXT,
    supply_exchange_rate DECIMAL(10, 4) NOT NULL,
    supply_margin_rate DECIMAL(10, 4) NOT NULL,
    labor_exchange_rate DECIMAL(10, 4) NOT NULL,
    labor_margin_rate DECIMAL(10, 4) NOT NULL,
    total_supplies_ht DECIMAL(10, 2) NOT NULL,
    total_labor_ht DECIMAL(10, 2) NOT NULL,
    total_ht DECIMAL(10, 2) NOT NULL,
    tva DECIMAL(10, 2) NOT NULL,
    total_ttc DECIMAL(10, 2) NOT NULL,
    remise FLOAT DEFAULT 0.00 COMMENT 'Discount/rebate amount applied to the quote',
    HBC FLOAT DEFAULT 0.00 COMMENT 'Percentage-based adjustment applied after remise',
    parentId VARCHAR(36) DEFAULT NULL,
    confirmed TINYINT(1) DEFAULT 0 COMMENT 'Whether the quote has been confirmed',
    reminderDate DATE NULL COMMENT 'Reminder date for follow-up',
    split_id VARCHAR(50) NULL COMMENT 'Reference to split/group ID',
    number_chanitec INT NULL COMMENT 'Chanitec order number',
    user_id INT NULL COMMENT 'User who created the quote',
    INDEX idx_quotes_user_id (user_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Supply items table
CREATE TABLE IF NOT EXISTS supply_items (
    id CHAR(36) PRIMARY KEY,
    quote_id CHAR(36) NOT NULL,
    item_id CHAR(36) NULL COMMENT 'Reference to catalog item',
    description TEXT NOT NULL,
    quantity INT NOT NULL,
    price_euro DECIMAL(10, 2) NOT NULL,
    price_dollar DECIMAL(10, 2) NOT NULL,
    unit_price_dollar DECIMAL(10, 2) NOT NULL,
    total_price_dollar DECIMAL(10, 2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (quote_id) REFERENCES quotes(id) ON DELETE CASCADE
);

-- Labor items table
CREATE TABLE IF NOT EXISTS labor_items (
    id CHAR(36) PRIMARY KEY,
    quote_id CHAR(36) NOT NULL,
    description TEXT NOT NULL,
    nb_technicians INT NOT NULL,
    nb_hours DECIMAL(10, 2) NOT NULL,
    weekend_multiplier DECIMAL(10, 2) NOT NULL,
    price_euro DECIMAL(10, 2) NOT NULL,
    price_dollar DECIMAL(10, 2) NOT NULL,
    unit_price_dollar DECIMAL(10, 2) NOT NULL,
    total_price_dollar DECIMAL(10, 2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (quote_id) REFERENCES quotes(id) ON DELETE CASCADE
);

-- Descriptions/Comments table (for supply and labor descriptions)
CREATE TABLE IF NOT EXISTS comments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    content TEXT NOT NULL,
    section TINYINT NOT NULL DEFAULT 1 COMMENT '1 = fourniture, 2 = labour',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Price Offers table
CREATE TABLE IF NOT EXISTS price_offers (
    id VARCHAR(36) PRIMARY KEY,
    quote_id VARCHAR(36) NOT NULL,
    client_name VARCHAR(255) NOT NULL,
    site_name VARCHAR(255) NOT NULL,
    object TEXT,
    date DATE NOT NULL,
    supply_description TEXT,
    supply_total_ht DECIMAL(10,2) NOT NULL,
    labor_description TEXT,
    labor_total_ht DECIMAL(10,2) NOT NULL,
    total_ht DECIMAL(10,2) NOT NULL,
    tva DECIMAL(10,2) NOT NULL,
    total_ttc DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (quote_id) REFERENCES quotes(id) ON DELETE CASCADE
);

-- Users table for authentication and authorization
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(60) NOT NULL DEFAULT 'viewer',
    permissions TEXT NULL,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_users_username (username)
);

-- CEE element feedback
CREATE TABLE IF NOT EXISTS cee_feedback (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    route VARCHAR(500) NOT NULL,
    selector_json JSON NOT NULL,
    comment TEXT NOT NULL,
    status TINYINT(1) NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_cee_feedback_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE CASCADE,
    INDEX idx_cee_feedback_user_created (user_id, created_at),
    INDEX idx_cee_feedback_route (route),
    INDEX idx_cee_feedback_route_status (route, status)
);

-- Activity log of user actions
CREATE TABLE IF NOT EXISTS activity_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,
    username VARCHAR(255) NULL,
    action VARCHAR(150) NOT NULL,
    entity_type VARCHAR(80) NULL,
    entity_id VARCHAR(64) NULL,
    method VARCHAR(10) NOT NULL,
    path VARCHAR(255) NOT NULL,
    status_code INT NOT NULL,
    details TEXT NULL,
    ip_address VARCHAR(45) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_activity_created (created_at),
    INDEX idx_activity_user (user_id),
    INDEX idx_activity_action (action)
);

-- Planning table
CREATE TABLE IF NOT EXISTS planning (
    id VARCHAR(36) PRIMARY KEY,
    client_id VARCHAR(36) NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    status ENUM('planned','active','finished') DEFAULT 'planned',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE,
    INDEX idx_planning_client_id (client_id)
);

-- Planning Sites table
CREATE TABLE IF NOT EXISTS planning_sites (
    id VARCHAR(36) PRIMARY KEY,
    planning_id VARCHAR(36) NOT NULL,
    site_id VARCHAR(36) NOT NULL,
    planned_date DATETIME,
    effective_date DATETIME,
    status ENUM('planned','active','finished') DEFAULT 'planned',
    is_delayed TINYINT(1) DEFAULT 0,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (planning_id) REFERENCES planning(id) ON DELETE CASCADE,
    FOREIGN KEY (site_id) REFERENCES sites(id) ON DELETE CASCADE,
    INDEX idx_planning_sites_planning_id (planning_id),
    INDEX idx_planning_sites_site_id (site_id),
    INDEX idx_planning_sites_status (status)
);

-- Planning Split table
CREATE TABLE IF NOT EXISTS planning_split (
    id VARCHAR(36) PRIMARY KEY,
    planning_site_id VARCHAR(36) NOT NULL,
    split_id VARCHAR(36) DEFAULT NULL,
    status VARCHAR(50) DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (planning_site_id) REFERENCES planning_sites(id) ON DELETE CASCADE,
    FOREIGN KEY (split_id) REFERENCES splits(id) ON DELETE SET NULL,
    INDEX idx_planning_split_planning_site_id (planning_site_id),
    INDEX idx_planning_split_split_id (split_id),
    INDEX idx_planning_split_status (status)
);

-- Interventions table
CREATE TABLE IF NOT EXISTS interventions (
    intervention_id INT AUTO_INCREMENT PRIMARY KEY,
    quote_id CHAR(36) DEFAULT NULL,
    client_id CHAR(36) DEFAULT NULL,
    site_id CHAR(36) DEFAULT NULL,
    intervention_date DATE NOT NULL,
    heure_arrive TIME DEFAULT NULL,
    heure_depart TIME DEFAULT NULL,
    object TEXT DEFAULT NULL,
    raison TEXT DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_interventions_quote_id (quote_id),
    INDEX idx_interventions_client_id (client_id),
    INDEX idx_interventions_site_id (site_id),
    CONSTRAINT fk_interventions_quote_id FOREIGN KEY (quote_id)
        REFERENCES quotes(id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    CONSTRAINT fk_interventions_client_id FOREIGN KEY (client_id)
        REFERENCES clients(id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    CONSTRAINT fk_interventions_site_id FOREIGN KEY (site_id)
        REFERENCES sites(id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

-- Intervention unité extérieure table
CREATE TABLE IF NOT EXISTS intervention_unite_exterieure (
    unite_exterieure_id INT NOT NULL AUTO_INCREMENT,
    intervention_id INT NOT NULL,
    absence_echauffement TINYINT(1) DEFAULT NULL,
    absence_vibration TINYINT(1) DEFAULT NULL,
    serrage_connexions_electriques TINYINT(1) DEFAULT NULL,
    depoussierage_cablage_electrique TINYINT(1) DEFAULT NULL,
    nettoyage_condenseur_eau_produit_detergent TINYINT(1) DEFAULT NULL,
    verification_unite_exterieure TINYINT(1) DEFAULT NULL,
    verification_fonctionnement_variateur_vitesse TINYINT(1) DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (unite_exterieure_id),
    KEY idx_intervention_unite_exterieure_intervention_id (intervention_id),
    CONSTRAINT fk_intervention_unite_exterieure_intervention_id FOREIGN KEY (intervention_id)
        REFERENCES interventions (intervention_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Drop existing indexes if they exist
-- Note: DROP INDEX IF EXISTS requires MySQL 8.0+
-- DROP INDEX IF EXISTS idx_clients_name ON clients;
-- DROP INDEX IF EXISTS idx_sites_client_id ON sites;
-- DROP INDEX IF EXISTS idx_sites_name ON sites;
-- DROP INDEX IF EXISTS idx_quotes_date ON quotes;
-- DROP INDEX IF EXISTS idx_quotes_client_name ON quotes;
-- DROP INDEX IF EXISTS idx_supply_items_quote_id ON supply_items;
-- DROP INDEX IF EXISTS idx_labor_items_quote_id ON labor_items;
-- DROP INDEX IF EXISTS idx_items_description ON items;

-- Create indexes for better performance
CREATE INDEX idx_clients_name ON clients(name);
CREATE INDEX idx_sites_client_id ON sites(client_id);
CREATE INDEX idx_sites_name ON sites(name);
CREATE INDEX idx_quotes_date ON quotes(date);
CREATE INDEX idx_quotes_client_name ON quotes(client_name);
CREATE INDEX idx_supply_items_quote_id ON supply_items(quote_id);
CREATE INDEX idx_labor_items_quote_id ON labor_items(quote_id);
CREATE INDEX idx_items_description ON items(description);

-- Add constraints
ALTER TABLE clients
    ADD CONSTRAINT chk_client_email CHECK (email IS NULL OR email LIKE '%@%.%');

ALTER TABLE quotes
    ADD CONSTRAINT chk_quote_rates CHECK (
        supply_exchange_rate > 0 AND
        supply_margin_rate > 0 AND
        labor_exchange_rate > 0 AND
        labor_margin_rate > 0
    );

ALTER TABLE supply_items
    ADD CONSTRAINT chk_supply_quantity CHECK (quantity > 0),
    ADD CONSTRAINT chk_supply_prices CHECK (
        price_euro > 0 AND
        price_dollar > 0 AND
        unit_price_dollar > 0 AND
        total_price_dollar > 0
    );

ALTER TABLE labor_items
    ADD CONSTRAINT chk_labor_technicians CHECK (nb_technicians > 0),
    ADD CONSTRAINT chk_labor_hours CHECK (nb_hours > 0),
    ADD CONSTRAINT chk_labor_multiplier CHECK (weekend_multiplier >= 1),
    ADD CONSTRAINT chk_labor_prices CHECK (
        price_euro > 0 AND
        price_dollar > 0 AND
        unit_price_dollar > 0 AND
        total_price_dollar > 0
    );
-- Add missing columns to quotes table if they don't exist
ALTER TABLE quotes ADD COLUMN IF NOT EXISTS reminderDate DATE NULL;
ALTER TABLE quotes ADD COLUMN IF NOT EXISTS confirmed BOOLEAN DEFAULT FALSE;
ALTER TABLE quotes ADD COLUMN IF NOT EXISTS split_id VARCHAR(36) NULL;
ALTER TABLE quotes ADD COLUMN IF NOT EXISTS number_chanitec VARCHAR(255) NULL;
