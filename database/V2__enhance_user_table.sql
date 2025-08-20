-- DevEnv Database Enhancement Script V2
-- Target: Align with development version while keeping open source simplicity
-- Created: 2025-08-07

USE devenv_opensource;

-- 1. Add WeChat login support fields (optional, reserved for plugin architecture)
ALTER TABLE `user` 
ADD COLUMN wechat_openid VARCHAR(100) NULL COMMENT 'WeChat OpenID',
ADD COLUMN wechat_unionid VARCHAR(100) NULL COMMENT 'WeChat UnionID';

-- 2. Add additional verification fields
ALTER TABLE `user` 
ADD COLUMN phone_verification_code VARCHAR(100) NULL COMMENT 'Phone verification code';

-- 3. Add user preferences
ALTER TABLE `user` 
ADD COLUMN preferences JSON NULL COMMENT 'User preferences';

-- 4. Add indexes
CREATE INDEX idx_wechat_openid ON `user`(wechat_openid);
CREATE INDEX idx_last_active_time ON `user`(last_active_time);

-- 5. Create user activity logs table (simplified version)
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

-- 6. Create user statistics table
CREATE TABLE IF NOT EXISTS user_statistics (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    daily_login_count INT DEFAULT 0 COMMENT 'Daily login count',
    total_login_count INT DEFAULT 0 COMMENT 'Total login count', 
    script_generation_count INT DEFAULT 0 COMMENT 'Script generation count',
    template_creation_count INT DEFAULT 0 COMMENT 'Template creation count',
    favorite_count INT DEFAULT 0 COMMENT 'Favorite count',
    last_login_date DATE NULL COMMENT 'Last login date',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    UNIQUE KEY unique_user_id (user_id),
    FOREIGN KEY (user_id) REFERENCES `user`(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='User statistics table';

-- 7. Initialize existing user statistics data
INSERT INTO user_statistics (user_id, total_login_count, script_generation_count, template_creation_count)
SELECT id, 
       COALESCE(login_count, 0), 
       COALESCE(script_generation_count, 0), 
       COALESCE(template_creation_count, 0)
FROM `user`
ON DUPLICATE KEY UPDATE
    total_login_count = VALUES(total_login_count),
    script_generation_count = VALUES(script_generation_count),
    template_creation_count = VALUES(template_creation_count);

-- 8. Create software table (open source core functionality)
CREATE TABLE IF NOT EXISTS software (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL COMMENT 'Software name',
    category VARCHAR(50) NOT NULL COMMENT 'Software category',
    description TEXT COMMENT 'Software description',
    version VARCHAR(50) COMMENT 'Version number',
    file_size VARCHAR(20) COMMENT 'File size',
    download_url VARCHAR(500) COMMENT 'Download link',
    homepage VARCHAR(500) COMMENT 'Official website',
    tags JSON COMMENT 'Tags (JSON array)',
    icon VARCHAR(200) COMMENT 'Icon URL',
    supported_os JSON COMMENT 'Supported operating systems (JSON array)',
    license VARCHAR(100) COMMENT 'License type',
    download_count BIGINT DEFAULT 0 COMMENT 'Download count',
    view_count BIGINT DEFAULT 0 COMMENT 'View count',
    rating DECIMAL(3,2) DEFAULT 0.00 COMMENT 'Rating',
    featured BOOLEAN DEFAULT FALSE COMMENT 'Is featured',
    install_commands JSON COMMENT 'Install commands (JSON object)',
    status TINYINT DEFAULT 1 COMMENT 'Status: 0-disabled, 1-active',
    created_by BIGINT NULL COMMENT 'Creator user ID',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_name (name),
    INDEX idx_category (category),
    INDEX idx_featured (featured),
    INDEX idx_status (status),
    INDEX idx_created_by (created_by),
    FOREIGN KEY (created_by) REFERENCES `user`(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Software table';

-- 9. Create user favorites table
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

-- 10. Create software downloads log table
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

-- Database enhancement completed
-- Version: V2
-- Updates:
-- 1. Added WeChat login support fields
-- 2. Enhanced user statistics functionality 
-- 3. Added software management core tables
-- 4. Added user activity logs
-- 5. Added user favorites functionality
-- 6. Added download statistics functionality
