@echo off
setlocal EnableExtensions
chcp 65001 >nul
title 化学智能题库 - 开发热更新模式
cd /d "%~dp0"

set "PY=%~dp0runtime\python\python.exe"
if not exist "%PY%" set "PY=python"

"%PY%" scripts\init_db.py
if errorlevel 1 (
    pause
    exit /b 1
)

start "ChemFastAPI (8000)" cmd /k "cd /d ""%~dp0backend"" && ""%PY%"" -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8000"
where npm >nul 2>&1
if errorlevel 1 (
    echo [提示] 未检测到 Node.js / npm，仅启动了后端 API： http://127.0.0.1:8000
    pause
    exit /b 0
)
start "ChemVite (5173)" cmd /k "cd /d ""%~dp0frontend"" && npm run dev"

echo 已打开两个独立窗口：
echo   前端热更新开发地址： http://127.0.0.1:5173
echo   后端 API 服务地址：  http://127.0.0.1:8000
pause