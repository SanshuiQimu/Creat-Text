@echo off
setlocal EnableExtensions
chcp 65001 >nul
title 化学智能题库 - 私人本地服务
cd /d "%~dp0"

echo ================================================
echo        化学智能题库（私人免登录本地版）
echo ================================================

set "PY=%~dp0runtime\python\python.exe"
if exist "%PY%" goto HAVE_PY
if exist "%~dp0.venv\Scripts\python.exe" set "PY=%~dp0.venv\Scripts\python.exe"
if exist "%PY%" goto HAVE_PY

where python >nul 2>&1
if errorlevel 1 (
    echo [错误] 未找到可用的 Python 运行时（runtime\python 目录缺失，系统也未安装 Python）。
    echo        请确认项目目录完整，或安装 Python 3.10+ 后重新运行。
    pause
    exit /b 1
)
set "PY=python"

:HAVE_PY

if not exist ".env" copy ".env.example" ".env" >nul

echo [1/4] 检查后端 Python 依赖...
"%PY%" -c "import fastapi,uvicorn,sqlalchemy,reportlab,docx,fitz,bs4,dotenv,httpx,PIL,bleach,pytesseract,multipart" >nul 2>&1
if errorlevel 1 (
    echo 正在安装后端依赖，请稍候...
    "%PY%" -m pip install -r "backend\requirements.txt" -i https://mirrors.aliyun.com/pypi/simple/
    if errorlevel 1 (
        echo 镜像源安装失败，改用默认 PyPI 源重试...
        "%PY%" -m pip install -r "backend\requirements.txt"
        if errorlevel 1 (
            echo [错误] 后端依赖安装失败，请检查网络后重试。
            pause
            exit /b 1
        )
    )
)

echo [2/4] 初始化数据库与原创示例题库...
"%PY%" scripts\init_db.py
if errorlevel 1 (
    echo [错误] 数据库初始化失败，请查看上方提示。
    pause
    exit /b 1
)

echo [3/4] 检查前端页面构建产物...
if not exist "frontend\dist\index.html" goto BUILD_FE
if /i "%1"=="build" goto BUILD_FE
goto START_SERVER

:BUILD_FE
where npm >nul 2>&1
if errorlevel 1 (
    echo [错误] 需要构建前端，但未检测到 Node.js / npm。请安装 Node.js 18+ 后重试。
    pause
    exit /b 1
)
pushd frontend
if not exist "node_modules" (
    echo 正在安装前端 npm 依赖...
    call npm install --registry=https://registry.npmmirror.com
    if errorlevel 1 call npm install
)
echo 正在构建生产版前端...
call npm run build
if errorlevel 1 (
    popd
    echo [错误] 前端构建失败。
    pause
    exit /b 1
)
popd

:START_SERVER
echo [4/4] 启动网站服务（关闭本窗口即停止服务）...
echo.
echo   本机访问：  http://127.0.0.1:8000
echo   局域网手机/平板访问： http://本机局域网IP:8000 （需防火墙允许 8000 端口）
echo   API 接口文档： http://127.0.0.1:8000/docs
echo.

start "" cmd /c "timeout /t 3 /nobreak >nul & start http://127.0.0.1:8000"
pushd backend
"%PY%" -m uvicorn app.main:app --host 0.0.0.0 --port 8000
popd
echo.
echo 服务已停止。
pause