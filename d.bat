@echo off

docker-compose -f docker-compose.yml down

docker-compose -f docker-compose.yml up -d mysql redis

@REM timeout /t 30 /nobreak > nul

docker-compose -f docker-compose.yml up -d backend frontend
