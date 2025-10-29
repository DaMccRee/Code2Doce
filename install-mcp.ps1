# Code2Doce MCP 安装脚本
# 自动安装所有依赖并配置 MCP 服务器

Write-Host "🚀 Code2Doce MCP 服务器安装脚本" -ForegroundColor Cyan
Write-Host ""

# 检查 Python
Write-Host "📌 检查 Python 环境..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>&1
    Write-Host "✅ $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ 未找到 Python,请先安装 Python 3.6+" -ForegroundColor Red
    exit 1
}

# 安装依赖
Write-Host ""
Write-Host "📦 安装 Python 依赖..." -ForegroundColor Yellow
pip install -r requirements-mcp.txt

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ 依赖安装成功" -ForegroundColor Green
} else {
    Write-Host "❌ 依赖安装失败" -ForegroundColor Red
    exit 1
}

# 安装 Playwright 浏览器
Write-Host ""
Write-Host "🌐 安装 Playwright Chromium 浏览器..." -ForegroundColor Yellow
playwright install chromium

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ 浏览器安装成功" -ForegroundColor Green
} else {
    Write-Host "⚠️  浏览器安装失败,但可以稍后手动安装" -ForegroundColor Yellow
}

# 测试 MCP 服务器
Write-Host ""
Write-Host "🧪 测试 MCP 服务器..." -ForegroundColor Yellow
$testResult = python -c "import mcp_server; print('OK')" 2>&1

if ($testResult -like "*OK*") {
    Write-Host "✅ MCP 服务器可用" -ForegroundColor Green
} else {
    Write-Host "❌ MCP 服务器测试失败:" -ForegroundColor Red
    Write-Host $testResult
    exit 1
}

# 显示配置信息
Write-Host ""
Write-Host "=" * 60 -ForegroundColor Cyan
Write-Host "✅ 安装完成!" -ForegroundColor Green
Write-Host "=" * 60 -ForegroundColor Cyan
Write-Host ""
Write-Host "📋 下一步配置:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1️⃣  在 Claude Desktop 配置文件中添加:" -ForegroundColor White
Write-Host ""
Write-Host '{' -ForegroundColor Gray
Write-Host '  "mcpServers": {' -ForegroundColor Gray
Write-Host '    "code2doce": {' -ForegroundColor Gray
Write-Host '      "command": "python",' -ForegroundColor Gray
Write-Host "      `"args`": [`"$(Get-Location)\mcp_server.py`"]," -ForegroundColor Gray
Write-Host "      `"cwd`": `"$(Get-Location)`"" -ForegroundColor Gray
Write-Host '    }' -ForegroundColor Gray
Write-Host '  }' -ForegroundColor Gray
Write-Host '}' -ForegroundColor Gray
Write-Host ""
Write-Host "2️⃣  配置文件位置:" -ForegroundColor White
Write-Host "   Windows: %APPDATA%\Claude\claude_desktop_config.json" -ForegroundColor Gray
Write-Host "   macOS: ~/Library/Application Support/Claude/claude_desktop_config.json" -ForegroundColor Gray
Write-Host "   Linux: ~/.config/Claude/claude_desktop_config.json" -ForegroundColor Gray
Write-Host ""
Write-Host "3️⃣  重启 Claude Desktop" -ForegroundColor White
Write-Host ""
Write-Host "📖 详细文档: MCP_README.md" -ForegroundColor Cyan
Write-Host ""
