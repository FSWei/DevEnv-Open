-- DevEnv 开源版数据库完整初始化脚本
-- 创建时间: 2025-08-07
-- 版本: 2.1.0
-- 描述: 合并所有SQL文件，修复中文乱码问题

-- ============================
-- 编码设置（修复中文乱码）
-- ============================
SET NAMES utf8mb4;
SET CHARACTER_SET_CLIENT = utf8mb4;
SET CHARACTER_SET_CONNECTION = utf8mb4;
SET CHARACTER_SET_RESULTS = utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- 使用现有数据库（由Docker环境变量创建）
USE devenv_opensource;

-- ============================
-- 数据库版本管理
-- ============================
CREATE TABLE IF NOT EXISTS `db_version` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `version` VARCHAR(20) NOT NULL,
  `description` VARCHAR(200) NULL,
  `executed_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================
-- 核心表结构
-- ============================

-- 用户表（合并增强功能）
CREATE TABLE IF NOT EXISTS `user` (
  `id` BIGINT(20) NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `username` VARCHAR(50) NOT NULL COMMENT '用户名',
  `email` VARCHAR(100) NOT NULL COMMENT '邮箱',
  `password` VARCHAR(255) NOT NULL COMMENT '密码（加密）',
  `nickname` VARCHAR(100) NULL COMMENT '昵称',
  `avatar_url` VARCHAR(500) NULL COMMENT '头像URL',
  `phone` VARCHAR(20) NULL COMMENT '手机号',
  `bio` VARCHAR(500) NULL COMMENT '个人简介',
  -- WeChat登录支持（开源版保留字段但不实现功能）
  `wechat_openid` VARCHAR(100) NULL COMMENT '微信OpenID（保留字段）',
  `wechat_unionid` VARCHAR(100) NULL COMMENT '微信UnionID（保留字段）',
  `login_type` VARCHAR(20) NULL DEFAULT 'normal' COMMENT '登录类型',
  `status` INT(11) NOT NULL DEFAULT 1 COMMENT '用户状态（1正常，0禁用）',
  `role` ENUM('USER', 'ADMIN') NOT NULL DEFAULT 'USER' COMMENT '用户角色',
  `last_login_time` DATETIME NULL COMMENT '最后登录时间',
  `last_login_ip` VARCHAR(50) NULL COMMENT '最后登录IP',
  `login_count` BIGINT(20) NOT NULL DEFAULT 0 COMMENT '登录次数',
  `script_generation_count` INT(11) NULL DEFAULT 0 COMMENT '脚本生成次数',
  `template_creation_count` INT(11) NULL DEFAULT 0 COMMENT '模板创建次数',
  `last_active_time` DATETIME NULL COMMENT '最后活跃时间',
  `profile_completion` DECIMAL(3,2) NULL DEFAULT 0.00 COMMENT '资料完整度',
  `preferences` JSON NULL COMMENT '用户偏好设置',
  `email_verified` BOOLEAN NOT NULL DEFAULT FALSE COMMENT '邮箱是否验证',
  `phone_verified` BOOLEAN NOT NULL DEFAULT FALSE COMMENT '手机是否验证',
  `email_verification_code` VARCHAR(10) NULL COMMENT '邮箱验证码',
  `phone_verification_code` VARCHAR(100) NULL COMMENT '手机验证码',
  `password_reset_token` VARCHAR(64) NULL COMMENT '密码重置令牌',
  `password_reset_token_expiry` DATETIME NULL COMMENT '密码重置令牌过期时间',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `created_by` BIGINT(20) NULL COMMENT '创建人ID',
  `updated_by` BIGINT(20) NULL COMMENT '更新人ID',
  `version` BIGINT(20) NOT NULL DEFAULT 0 COMMENT '版本号（乐观锁）',
  `deleted` BOOLEAN NOT NULL DEFAULT FALSE COMMENT '逻辑删除标志',
  `remark` VARCHAR(500) NULL COMMENT '备注',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_username` (`username`),
  UNIQUE KEY `uk_email` (`email`),
  UNIQUE KEY `uk_wechat_openid` (`wechat_openid`),
  KEY `idx_status` (`status`),
  KEY `idx_role` (`role`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_deleted` (`deleted`),
  KEY `idx_last_login` (`last_login_time`),
  KEY `idx_password_reset_token` (`password_reset_token`),
  KEY `idx_last_active_time` (`last_active_time`)
) ENGINE=InnoDB AUTO_INCREMENT=1000 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- 用户活动日志表
CREATE TABLE IF NOT EXISTS `user_activity_logs` (
    `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
    `user_id` BIGINT NOT NULL,
    `activity_type` VARCHAR(50) NOT NULL COMMENT '活动类型：login, logout, register等',
    `ip_address` VARCHAR(45) NULL COMMENT '客户端IP地址',
    `user_agent` TEXT NULL COMMENT '用户代理字符串',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (`user_id`) REFERENCES `user`(`id`) ON DELETE CASCADE,
    INDEX `idx_user_id` (`user_id`),
    INDEX `idx_activity_type` (`activity_type`),
    INDEX `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户活动日志表';

-- 用户统计表
CREATE TABLE IF NOT EXISTS `user_statistics` (
    `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
    `user_id` BIGINT NOT NULL,
    `daily_login_count` INT DEFAULT 0 COMMENT '每日登录次数',
    `total_login_count` INT DEFAULT 0 COMMENT '总登录次数', 
    `script_generation_count` INT DEFAULT 0 COMMENT '脚本生成次数',
    `template_creation_count` INT DEFAULT 0 COMMENT '模板创建次数',
    `favorite_count` INT DEFAULT 0 COMMENT '收藏次数',
    `last_login_date` DATE NULL COMMENT '最后登录日期',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    UNIQUE KEY `unique_user_id` (`user_id`),
    FOREIGN KEY (`user_id`) REFERENCES `user`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户统计表';

-- 软件表（核心功能）
CREATE TABLE IF NOT EXISTS `software` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL COMMENT '软件名称',
    `category` VARCHAR(50) NOT NULL COMMENT '软件类别',
    `description` TEXT COMMENT '软件描述',
    `version` VARCHAR(50) COMMENT '版本号',
    `file_size` VARCHAR(20) COMMENT '文件大小',
    `download_url` VARCHAR(500) COMMENT '下载链接',
    `homepage` VARCHAR(500) COMMENT '官方网站',
    `tags` JSON COMMENT '标签（JSON数组）',
    `icon` VARCHAR(200) COMMENT '图标URL',
    `supported_os` JSON COMMENT '支持的操作系统（JSON数组）',
    `license` VARCHAR(100) COMMENT '许可证类型',
    `download_count` BIGINT DEFAULT 0 COMMENT '下载次数',
    `view_count` BIGINT DEFAULT 0 COMMENT '查看次数',
    `rating` DECIMAL(3,2) DEFAULT 0.00 COMMENT '评分',
    `featured` BOOLEAN DEFAULT FALSE COMMENT '是否推荐',
    `install_commands` JSON COMMENT '安装命令（JSON对象）',
    `status` TINYINT DEFAULT 1 COMMENT '状态：0-禁用，1-启用',
    `created_by` BIGINT NULL COMMENT '创建者用户ID',
    `create_time` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `update_time` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX `idx_name` (`name`),
    INDEX `idx_category` (`category`),
    INDEX `idx_featured` (`featured`),
    INDEX `idx_status` (`status`),
    INDEX `idx_created_by` (`created_by`),
    FOREIGN KEY (`created_by`) REFERENCES `user`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='软件表';

-- 用户收藏表
CREATE TABLE IF NOT EXISTS `user_favorites` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `user_id` BIGINT NOT NULL COMMENT '用户ID',
    `software_id` BIGINT NOT NULL COMMENT '软件ID',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE KEY `unique_user_software` (`user_id`, `software_id`),
    FOREIGN KEY (`user_id`) REFERENCES `user`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`software_id`) REFERENCES `software`(`id`) ON DELETE CASCADE,
    INDEX `idx_user_id` (`user_id`),
    INDEX `idx_software_id` (`software_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户收藏表';

-- 软件下载日志表
CREATE TABLE IF NOT EXISTS `software_downloads` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `software_id` BIGINT NOT NULL COMMENT '软件ID',
    `user_id` BIGINT NULL COMMENT '用户ID（匿名下载时为空）',
    `ip_address` VARCHAR(45) NULL COMMENT '下载IP',
    `user_agent` TEXT NULL COMMENT '用户代理',
    `download_time` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (`software_id`) REFERENCES `software`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`user_id`) REFERENCES `user`(`id`) ON DELETE SET NULL,
    INDEX `idx_software_id` (`software_id`),
    INDEX `idx_user_id` (`user_id`),
    INDEX `idx_download_time` (`download_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='软件下载日志表';

-- 系统配置表
CREATE TABLE IF NOT EXISTS `system_config` (
  `id` BIGINT(20) NOT NULL AUTO_INCREMENT COMMENT '配置ID',
  `config_key` VARCHAR(100) NOT NULL COMMENT '配置键',
  `config_value` TEXT NULL COMMENT '配置值',
  `config_type` VARCHAR(20) NOT NULL DEFAULT 'STRING' COMMENT '配置类型',
  `category` VARCHAR(50) NULL COMMENT '配置分类',
  `description` VARCHAR(200) NULL COMMENT '配置描述',
  `is_public` BOOLEAN NOT NULL DEFAULT FALSE COMMENT '是否公开',
  `is_readonly` BOOLEAN NOT NULL DEFAULT FALSE COMMENT '是否只读',
  `sort_order` INT(11) NULL DEFAULT 0 COMMENT '排序顺序',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `created_by` BIGINT(20) NULL COMMENT '创建人ID',
  `updated_by` BIGINT(20) NULL COMMENT '更新人ID',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_config_key` (`config_key`),
  KEY `idx_category` (`category`),
  KEY `idx_is_public` (`is_public`),
  KEY `idx_created_at` (`created_at`),
  FOREIGN KEY (`created_by`) REFERENCES `user`(`id`) ON DELETE SET NULL,
  FOREIGN KEY (`updated_by`) REFERENCES `user`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统配置表';

-- 镜像源表
CREATE TABLE IF NOT EXISTS `mirror_sources` (
  `id` BIGINT(20) NOT NULL AUTO_INCREMENT COMMENT '镜像源ID',
  `name` VARCHAR(100) NOT NULL COMMENT '镜像源名称',
  `url` VARCHAR(500) NOT NULL COMMENT '镜像源URL',
  `type` VARCHAR(50) NOT NULL COMMENT '镜像源类型',
  `country` VARCHAR(50) NULL COMMENT '所在国家',
  `description` TEXT NULL COMMENT '描述',
  `is_active` BOOLEAN NOT NULL DEFAULT TRUE COMMENT '是否激活',
  `priority` INT(11) NOT NULL DEFAULT 0 COMMENT '优先级',
  `last_checked` DATETIME NULL COMMENT '最后检查时间',
  `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态：1-正常，0-异常',
  `response_time` INT(11) NULL COMMENT '响应时间（毫秒）',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_name` (`name`),
  KEY `idx_type` (`type`),
  KEY `idx_is_active` (`is_active`),
  KEY `idx_priority` (`priority`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='镜像源表';

-- ============================
-- 初始化数据
-- ============================

-- 管理员用户
INSERT INTO `user` (
  `id`, `username`, `email`, `password`, `nickname`, `role`, `status`, 
  `email_verified`, `created_at`, `created_by`
) VALUES (
  1, 'admin', 'admin@devenv.local', 
  '$2a$10$N.zmdr9k7uOCQb376NoUnuTXJpbxn54Q4X7fzabNRoyTrMzaLw16G', -- password: admin123
  '系统管理员', 'ADMIN', 1, TRUE, NOW(), 1
) ON DUPLICATE KEY UPDATE 
  `nickname` = VALUES(`nickname`),
  `role` = VALUES(`role`),
  `status` = VALUES(`status`),
  `email_verified` = VALUES(`email_verified`);

-- 演示用户
INSERT INTO `user` (
  `id`, `username`, `email`, `password`, `nickname`, `role`, `status`, 
  `email_verified`, `created_at`, `created_by`
) VALUES (
  2, 'demo', 'demo@devenv.local', 
  '$2a$10$N.zmdr9k7uOCQb376NoUnuTXJpbxn54Q4X7fzabNRoyTrMzaLw16G', -- password: admin123
  '演示用户', 'USER', 1, TRUE, NOW(), 1
) ON DUPLICATE KEY UPDATE 
  `nickname` = VALUES(`nickname`),
  `role` = VALUES(`role`),
  `status` = VALUES(`status`),
  `email_verified` = VALUES(`email_verified`);

-- 初始化用户统计
INSERT INTO `user_statistics` (`user_id`, `created_at`) VALUES (1, NOW()), (2, NOW())
ON DUPLICATE KEY UPDATE `updated_at` = NOW();

-- 系统配置
INSERT INTO `system_config` (
  `config_key`, `config_value`, `config_type`, `category`, `description`, 
  `is_public`, `is_readonly`, `sort_order`, `created_by`
) VALUES 
('app.name', 'DevEnv开源版', 'STRING', 'app', '应用名称', TRUE, FALSE, 1, 1),
('app.version', '2.1.0', 'STRING', 'app', '应用版本', TRUE, TRUE, 2, 1),
('app.description', 'DevEnv是一个智能开发环境部署工具，支持一键安装常用软件和开发环境配置', 'STRING', 'app', '应用描述', TRUE, FALSE, 3, 1),
('feature.user_registration', 'true', 'BOOLEAN', 'feature', '用户注册功能', TRUE, FALSE, 10, 1),
('feature.download_statistics', 'true', 'BOOLEAN', 'feature', '下载统计', TRUE, FALSE, 13, 1),
('security.jwt_secret', 'DevEnv2025OpenSourceKey!@#', 'STRING', 'security', 'JWT密钥', FALSE, TRUE, 50, 1),
('security.jwt_expiration', '86400', 'NUMBER', 'security', 'JWT过期时间（秒）', FALSE, FALSE, 51, 1),
('security.password_min_length', '6', 'NUMBER', 'security', '密码最小长度', TRUE, FALSE, 52, 1)
ON DUPLICATE KEY UPDATE 
  `config_value` = VALUES(`config_value`),
  `description` = VALUES(`description`),
  `updated_at` = NOW();

-- 软件数据（演示数据）
INSERT INTO `software` (
  `id`, `name`, `category`, `description`, `version`, `download_url`, `homepage`,
  `tags`, `supported_os`, `license`, `featured`, `status`, `created_by`
) VALUES 
(1, 'Visual Studio Code', 'Editor', '微软开发的免费代码编辑器，支持多种编程语言', '1.90.0', 'https://code.visualstudio.com/download', 'https://code.visualstudio.com/', 
 '["编辑器", "IDE", "微软"]', '["Windows", "macOS", "Linux"]', 'MIT', TRUE, 1, 1),
(2, 'Git', 'Development', '分布式版本控制系统', '2.45.0', 'https://git-scm.com/downloads', 'https://git-scm.com/', 
 '["版本控制", "开发工具"]', '["Windows", "macOS", "Linux"]', 'GPL-2.0', TRUE, 1, 1),
(3, 'Node.js', 'Development', 'JavaScript运行时环境', '20.14.0', 'https://nodejs.org/download/', 'https://nodejs.org/', 
 '["JavaScript", "运行时", "Web开发"]', '["Windows", "macOS", "Linux"]', 'MIT', TRUE, 1, 1),
(4, 'Python', 'Development', '通用编程语言', '3.12.4', 'https://www.python.org/downloads/', 'https://www.python.org/', 
 '["编程语言", "数据科学", "Web开发"]', '["Windows", "macOS", "Linux"]', 'PSF', TRUE, 1, 1),
(5, 'Docker', 'DevOps', '容器化平台', '24.0.7', 'https://docs.docker.com/get-docker/', 'https://www.docker.com/', 
 '["容器", "DevOps", "部署"]', '["Windows", "macOS", "Linux"]', 'Apache-2.0', TRUE, 1, 1),
(6, 'MySQL', 'Database', '开源关系型数据库', '8.0.37', 'https://dev.mysql.com/downloads/', 'https://www.mysql.com/', 
 '["数据库", "SQL", "关系型"]', '["Windows", "macOS", "Linux"]', 'GPL-2.0', TRUE, 1, 1),
(7, 'PostgreSQL', 'Database', '高级开源关系型数据库', '16.3', 'https://www.postgresql.org/download/', 'https://www.postgresql.org/', 
 '["数据库", "SQL", "关系型"]', '["Windows", "macOS", "Linux"]', 'PostgreSQL', TRUE, 1, 1),
(8, 'Redis', 'Database', '内存数据结构存储', '7.2.5', 'https://redis.io/download/', 'https://redis.io/', 
 '["缓存", "NoSQL", "内存数据库"]', '["Windows", "macOS", "Linux"]', 'BSD-3-Clause', FALSE, 1, 1),
(9, 'Nginx', 'Server', '高性能Web服务器', '1.26.1', 'https://nginx.org/download/', 'https://nginx.org/', 
 '["Web服务器", "反向代理"]', '["Windows", "macOS", "Linux"]', 'BSD-2-Clause', FALSE, 1, 1),
(10, 'IntelliJ IDEA Community', 'Editor', 'JetBrains开发的免费Java IDE', '2024.1.4', 'https://www.jetbrains.com/idea/download/', 'https://www.jetbrains.com/idea/', 
 '["IDE", "Java", "开发工具"]', '["Windows", "macOS", "Linux"]', 'Apache-2.0', TRUE, 1, 1)
ON DUPLICATE KEY UPDATE 
  `description` = VALUES(`description`),
  `version` = VALUES(`version`),
  `tags` = VALUES(`tags`),
  `supported_os` = VALUES(`supported_os`),
  `updated_at` = NOW();

-- 镜像源数据
INSERT INTO `mirror_sources` (
  `name`, `url`, `type`, `country`, `description`, `is_active`, `priority`
) VALUES 
('阿里云', 'https://mirrors.aliyun.com', 'general', 'CN', '阿里云开源镜像站', TRUE, 10),
('腾讯云', 'https://mirrors.tencent.com', 'general', 'CN', '腾讯云开源镜像站', TRUE, 9),
('华为云', 'https://mirrors.huaweicloud.com', 'general', 'CN', '华为云开源镜像站', TRUE, 8),
('清华大学', 'https://mirrors.tuna.tsinghua.edu.cn', 'general', 'CN', '清华大学开源软件镜像站', TRUE, 7),
('中科大', 'https://mirrors.ustc.edu.cn', 'general', 'CN', '中科大开源软件镜像站', TRUE, 6)
ON DUPLICATE KEY UPDATE 
  `url` = VALUES(`url`),
  `description` = VALUES(`description`),
  `is_active` = VALUES(`is_active`),
  `priority` = VALUES(`priority`);

-- 记录数据库版本
INSERT INTO `db_version` (`version`, `description`) VALUES 
('2.1.0', '开源版完整初始化，合并所有功能表，修复中文乱码')
ON DUPLICATE KEY UPDATE 
  `description` = VALUES(`description`),
  `executed_at` = NOW();

-- 重新启用外键检查
SET FOREIGN_KEY_CHECKS = 1;

-- 输出初始化完成信息
SELECT 'DevEnv OpenSource Database v2.1.0 initialized successfully! 中文编码已修复！' AS message;
