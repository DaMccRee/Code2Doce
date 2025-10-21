@echo off
REM Mermaid图表渲染和网络图片下载脚本的Windows批处理包装器

REM 获取脚本所在目录
set SCRIPT_DIR=%~dp0

REM 检查Python是否可用
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo Error: Python is not installed or not in PATH
    echo Please install Python 3.6+ and add it to your PATH
    pause
    exit /b 1
)

REM 检查是否安装了必要的依赖
python -c "import requests, PIL" >nul 2>&1
if %errorlevel% neq 0 (
    echo Installing required Python packages...
    python -m pip install -r "%SCRIPT_DIR%requirements.txt"
    if %errorlevel% neq 0 (
        echo Error: Failed to install required packages
        pause
        exit /b 1
    )
)

REM 运行Python脚本，传递所有参数
python "%SCRIPT_DIR%render-mermaid.py" %*