# DevEnv 开源版项目结构

```
📁 devenv-opensource/
├── 📄 README.md                    # 项目说明文档
├── 📄 DEPLOYMENT.md               # 部署说明
├── 📄 LICENSE                     # MIT 许可证
├── 📄 .gitignore                  # Git 忽略规则
├── 📄 .env.example                # 环境变量示例
├── 📄 docker-compose.yml          # Docker 编排文件
├── 📄 d.bat                       # Windows 快速部署脚本
├── 📁 backend/                    # 后端 Spring Boot 应用
│   ├── 📄 pom.xml                 # Maven 配置
│   ├── 📄 Dockerfile              # 后端容器构建文件
│   └── 📁 src/main/
│       ├── 📁 java/               # Java 源码
│       └── 📁 resources/          # 配置文件和资源
├── 📁 frontend/                   # 前端 Vue.js 应用
│   ├── 📄 package.json            # npm 配置
│   ├── 📄 Dockerfile              # 前端容器构建文件
│   ├── 📄 nginx.conf              # Nginx 配置
│   └── 📁 src/                    # Vue.js 源码
├── 📁 database/                   # 数据库初始化
│   └── 📄 init.sql                # 数据库初始化脚本
├── 📁 data/                       # 应用数据文件
├── 📁 config/                     # 应用配置文件
└── 📁 logs/                       # 应用日志目录（运行时生成）
```

## 核心功能模块

### 后端模块
- **用户认证**：注册、登录、JWT 令牌管理
- **软件管理**：软件列表、搜索、分类
- **脚本生成**：基于选择生成安装脚本（模拟）
- **数据持久化**：MySQL 数据库存储

### 前端模块  
- **用户界面**：登录注册、个人中心
- **软件选择**：浏览、搜索、批量选择软件
- **脚本生成**：配置参数、生成脚本内容
- **响应式设计**：支持桌面和移动设备

### 部署模块
- **Docker 容器化**：一键部署所有服务
- **Nginx 代理**：前端静态文件服务
- **数据持久化**：MySQL 和 Redis 数据卷

## 技术栈

- **后端**: Java 17 + Spring Boot 3.x + MySQL 8.0 + Redis
- **前端**: Vue.js 3 + Element Plus + Pinia + Vite  
- **部署**: Docker + Docker Compose + Nginx
