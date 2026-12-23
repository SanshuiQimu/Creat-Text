@echo off
rem 内部使用：无窗口后台启动 FastAPI（日志写入 backend\data\server.log）
setlocal
cd /d "%~dp0..\backend"
"%~dp0..\runtime\python\python.exe" -m uvicorn app.main:app --host 0.0.0.0 --port 8000 >> "%~dp0..\backend\data\server.log" 2>&1