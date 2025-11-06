-- ==========================================================
-- DATABASE: asset_tokenization_db
-- Purpose: Backend for asset-backed token marketplace
-- Includes users, assets, tokens, wallets, KYC, marketplace orders, transactions, notifications, and admin logs
-- ==========================================================

CREATE DATABASE asset_tokenization_db;
USE asset_tokenization_db;

-- ==========================================================
-- TABLE: users
-- Description: Stores registered user accounts and statuses
-- ==========================================================
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone_number VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('user', 'admin') DEFAULT 'user',
    kyc_status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================================
-- TABLE: kyc_documents
-- Description: Stores documents uploaded for KYC verification
-- Linked to users table
-- ==========================================================
CREATE TABLE kyc_documents (
    kyc_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    document_type ENUM('id_card', 'passport', 'driver_license') NOT NULL,
    document_number VARCHAR(50) NOT NULL,
    document_url VARCHAR(255) NOT NULL,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ==========================================================
-- TABLE: assets
-- Description: Stores real-world assets owned by users
-- ==========================================================
CREATE TABLE assets (
    asset_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    asset_name VARCHAR(100) NOT NULL,
    asset_type ENUM('land', 'livestock', 'property', 'other') NOT NULL,
    description TEXT,
    estimated_value DECIMAL(15,2),
    verification_status ENUM('pending', 'verified', 'rejected') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ==========================================================
-- TABLE: tokens
-- Description: Digital tokens representing real-world assets
-- Linked to assets
-- ==========================================================
CREATE TABLE tokens (
    token_id INT AUTO_INCREMENT PRIMARY KEY,
    asset_id INT NOT NULL,
    token_symbol VARCHAR(10) NOT NULL UNIQUE,
    total_supply DECIMAL(15,2) NOT NULL,
    issued_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (asset_id) REFERENCES assets(asset_id) ON DELETE CASCADE
);

-- ==========================================================
-- TABLE: wallets
-- Description: User wallets holding fiat balance and tokens
-- ==========================================================
CREATE TABLE wallets (
    wallet_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    balance_fiat DECIMAL(15,2) DEFAULT 0.00,
    balance_tokens DECIMAL(15,2) DEFAULT 0.00,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ==========================================================
-- TABLE: marketplace
-- Description: Marketplace orders for buying and selling tokens
-- ==========================================================
CREATE TABLE marketplace (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    token_id INT NOT NULL,
    order_type ENUM('buy', 'sell') NOT NULL,
    quantity DECIMAL(15,2) NOT NULL,
    price DECIMAL(15,2) NOT NULL,
    status ENUM('open', 'completed', 'cancelled') DEFAULT 'open',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (token_id) REFERENCES tokens(token_id) ON DELETE CASCADE
);

-- ==========================================================
-- TABLE: transactions
-- Description: Records all transactions (token transfers, purchases, sales)
-- ==========================================================
CREATE TABLE transactions (
    txn_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    type ENUM('deposit', 'withdrawal', 'buy', 'sell', 'transfer') NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    token_id INT,
    status ENUM('pending', 'completed', 'failed') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (token_id) REFERENCES tokens(token_id) ON DELETE SET NULL
);

-- ==========================================================
-- TABLE: notifications
-- Description: Stores notifications sent to users
-- ==========================================================
CREATE TABLE notifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    message TEXT NOT NULL,
    is_read TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ==========================================================
-- TABLE: admin_logs
-- Description: Logs actions performed by admin accounts
-- ==========================================================
CREATE TABLE admin_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    admin_id INT NOT NULL,
    action VARCHAR(255) NOT NULL,
    details TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_id) REFERENCES users(user_id) ON DELETE CASCADE
);
