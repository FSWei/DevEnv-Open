# 快速部署脚本说明

## d.bat - Windows 一键部署脚本

这个批处理脚本可以快速部署 DevEnv 开源版：

```batch
@echo off
# 停止所有服务
docker-compose -f docker-compose.yml down

# 先启动数据库和 Redis
docker-compose -f docker-compose.yml up -d mysql redis

# 然后启动后端和前端
docker-compose -f docker-compose.yml up -d backend frontend
```

## 使用方法

### Windows 用户：
```cmd
# 直接运行批处理文件
d.bat
```

### Linux/macOS 用户：
```bash
# 停止所有服务
docker-compose down

# 分步启动服务
docker-compose up -d mysql redis
docker-compose up -d backend frontend

# 或者一键启动所有服务
docker-compose up -d
```

## 查看状态

```bash
# 查看所有容器状态
docker-compose ps

# 查看日志
docker-compose logs -f [service-name]
```

## 常用命令

```bash
# 重启所有服务
docker-compose restart

# 重新构建并启动
docker-compose up --build -d

# 停止并清理
docker-compose down -v
```
