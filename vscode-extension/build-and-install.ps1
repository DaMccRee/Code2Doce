#!/usr/bin/env pwsh
# Code2Doce MCP VSCode 扩展 - 一键构建和安装脚本

Write-Host "🚀 Code2Doce MCP VSCode Extension Builder" -ForegroundColor Cyan
Write-Host ("=" * 60) -ForegroundColor Gray
Write-Host ""

$extensionDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# 检查 Node.js
Write-Host "1️⃣  检查 Node.js..." -ForegroundColor Yellow
try {
    $nodeVersion = node --version
    Write-Host "   ✅ Node.js $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Node.js 未安装" -ForegroundColor Red
    Write-Host "   请从 https://nodejs.org 下载安装" -ForegroundColor Yellow
    exit 1
}

# 检查 npm
Write-Host ""
Write-Host "2️⃣  检查 npm..." -ForegroundColor Yellow
try {
    $npmVersion = npm --version
    Write-Host "   ✅ npm $npmVersion" -ForegroundColor Green
} catch {
    Write-Host "   ❌ npm 未安装" -ForegroundColor Red
    exit 1
}

# 安装依赖
Write-Host ""
Write-Host "3️⃣  安装依赖..." -ForegroundColor Yellow
Push-Location $extensionDir
try {
    if (Test-Path "node_modules") {
        Write-Host "   ℹ️  node_modules 已存在,跳过安装" -ForegroundColor Gray
    } else {
        npm install
        Write-Host "   ✅ 依赖安装完成" -ForegroundColor Green
    }
} catch {
    Write-Host "   ❌ 依赖安装失败" -ForegroundColor Red
    Pop-Location
    exit 1
}

# 编译 TypeScript
Write-Host ""
Write-Host "4️⃣  编译 TypeScript..." -ForegroundColor Yellow
try {
    npm run compile
    Write-Host "   ✅ 编译完成" -ForegroundColor Green
} catch {
    Write-Host "   ❌ 编译失败" -ForegroundColor Red
    Pop-Location
    exit 1
}

# 检查 vsce
Write-Host ""
Write-Host "5️⃣  检查打包工具..." -ForegroundColor Yellow
$vsceInstalled = $false
try {
    $vsceVersion = vsce --version
    Write-Host "   ✅ vsce $vsceVersion" -ForegroundColor Green
    $vsceInstalled = $true
} catch {
    Write-Host "   ⚠️  vsce 未安装,正在安装..." -ForegroundColor Yellow
    npm install -g @vscode/vsce
    Write-Host "   ✅ vsce 安装完成" -ForegroundColor Green
    $vsceInstalled = $true
}

# 打包扩展
Write-Host ""
Write-Host "6️⃣  打包扩展..." -ForegroundColor Yellow
try {
    vsce package --out code2doce-mcp.vsix
    Write-Host "   ✅ 打包完成: code2doce-mcp.vsix" -ForegroundColor Green
} catch {
    Write-Host "   ❌ 打包失败" -ForegroundColor Red
    Pop-Location
    exit 1
}

Pop-Location

# 询问是否安装
Write-Host ""
Write-Host ("=" * 60) -ForegroundColor Gray
Write-Host ""
$install = Read-Host "是否安装到 VSCode? (Y/n)"

if ($install -eq "" -or $install -eq "Y" -or $install -eq "y") {
    Write-Host ""
    Write-Host "7️⃣  安装扩展..." -ForegroundColor Yellow
    Push-Location $extensionDir
    try {
        code --install-extension code2doce-mcp.vsix --force
        Write-Host "   ✅ 扩展安装成功!" -ForegroundColor Green
    } catch {
        Write-Host "   ❌ 扩展安装失败" -ForegroundColor Red
        Write-Host "   请手动安装: code --install-extension code2doce-mcp.vsix" -ForegroundColor Yellow
    }
    Pop-Location
}

# 完成
Write-Host ""
Write-Host ("=" * 60) -ForegroundColor Gray
Write-Host ""
Write-Host "🎉 完成!" -ForegroundColor Green
Write-Host ""
Write-Host "📝 下一步操作:" -ForegroundColor Cyan
Write-Host ""
Write-Host "1️⃣  重启 VSCode 或重新加载窗口" -ForegroundColor White
Write-Host "   命令面板 → Reload Window" -ForegroundColor Gray
Write-Host ""
Write-Host "2️⃣  打开 Code2Doce 项目" -ForegroundColor White
Write-Host "   File → Open Folder → Code2Doce" -ForegroundColor Gray
Write-Host ""
Write-Host "3️⃣  安装 MCP 依赖" -ForegroundColor White
Write-Host "   命令面板 → Code2Doce: Install MCP Dependencies" -ForegroundColor Gray
Write-Host ""
Write-Host "4️⃣  启用 MCP 服务器" -ForegroundColor White
Write-Host "   命令面板 → Code2Doce: Enable MCP Server" -ForegroundColor Gray
Write-Host ""
Write-Host ("=" * 60) -ForegroundColor Gray
