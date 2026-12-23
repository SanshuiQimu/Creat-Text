@echo off
setlocal EnableExtensions
chcp 65001 >nul
title 化学智能题库 - 停止服务

echo 正在查找占用 8000 端口的化学智能题库服务进程...
set "FOUND="
for /f "tokens=5" %%a in ('netstat -ano ^| findstr /r /c:":8000 .*LISTENING"') do (
    set "FOUND=1"
    echo 停止进程 PID=%%a
    taskkill /F /PID %%a >nul 2>&1
)
if defined FOUND (
    echo 服务已停止。
) else (
    echo 端口 8000 当前没有运行中的服务。
)
pause