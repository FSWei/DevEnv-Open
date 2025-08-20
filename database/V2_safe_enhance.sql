-- DevEnv Database Enhancement Script V2 (Safe)
-- Target: Safely add missing fields and tables
-- Created: 2025-08-07

USE devenv_opensource;

-- 1. Add WeChat login support fields if not exists
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA='devenv_opensource' AND TABLE_NAME='user' AND COLUMN_NAME='wechat_openid') = 0,
    'ALTER TABLE `user` ADD COLUMN wechat_openid VARCHAR(100) NULL COMMENT "WeChat OpenID"',
    'SELECT "wechat_openid already exists" as info'
));
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA='devenv_opensource' AND TABLE_NAME='user' AND COLUMN_NAME='wechat_unionid') = 0,
    'ALTER TABLE `user` ADD COLUMN wechat_unionid VARCHAR(100) NULL COMMENT "WeChat UnionID"',
    'SELECT "wechat_unionid already exists" as info'
));
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 2. Add phone verification code field if not exists
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA='devenv_opensource' AND TABLE_NAME='user' AND COLUMN_NAME='phone_verification_code') = 0,
    'ALTER TABLE `user` ADD COLUMN phone_verification_code VARCHAR(100) NULL COMMENT "Phone verification code"',
    'SELECT "phone_verification_code already exists" as info'
));
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 3. Add preferences field if not exists
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA='devenv_opensource' AND TABLE_NAME='user' AND COLUMN_NAME='preferences') = 0,
    'ALTER TABLE `user` ADD COLUMN preferences JSON NULL COMMENT "User preferences"',
    'SELECT "preferences already exists" as info'
));
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 4. Create user activity logs table if not exists
CREATE TABLE IF NOT EXISTS user_activity_logs (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    activity_type VARCHAR(50) NOT NULL COMMENT 'Activity type: login, logout, register etc',
    ip_address VARCHAR(45) NULL COMMENT 'Client IP address',
    user_agent TEXT NULL COMMENT 'User agent string',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES `user`(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_activity_type (activity_type),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='User activity logs table';

-- 5. Create user favorites table if not exists
CREATE TABLE IF NOT EXISTS user_favorites (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL COMMENT 'User ID',
    software_id BIGINT NOT NULL COMMENT 'Software ID',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE KEY unique_user_software (user_id, software_id),
    FOREIGN KEY (user_id) REFERENCES `user`(id) ON DELETE CASCADE,
    FOREIGN KEY (software_id) REFERENCES software(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_software_id (software_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='User favorites table';

-- 6. Create software downloads log table if not exists
CREATE TABLE IF NOT EXISTS software_downloads (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    software_id BIGINT NOT NULL COMMENT 'Software ID',
    user_id BIGINT NULL COMMENT 'User ID (nullable for anonymous downloads)',
    ip_address VARCHAR(45) NULL COMMENT 'Download IP',
    user_agent TEXT NULL COMMENT 'User agent',
    download_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (software_id) REFERENCES software(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES `user`(id) ON DELETE SET NULL,
    INDEX idx_software_id (software_id),
    INDEX idx_user_id (user_id),
    INDEX idx_download_time (download_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Software downloads log table';

-- 7. Create indexes safely (ignore if exists)
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS 
     WHERE TABLE_SCHEMA='devenv_opensource' AND TABLE_NAME='user' AND INDEX_NAME='idx_wechat_openid') = 0,
    'CREATE INDEX idx_wechat_openid ON `user`(wechat_openid)',
    'SELECT "idx_wechat_openid already exists" as info'
));
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS 
     WHERE TABLE_SCHEMA='devenv_opensource' AND TABLE_NAME='user' AND INDEX_NAME='idx_last_active_time') = 0,
    'CREATE INDEX idx_last_active_time ON `user`(last_active_time)',
    'SELECT "idx_last_active_time already exists" as info'
));
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Database enhancement completed safely
SELECT 'Database enhancement V2 completed successfully' as result;
