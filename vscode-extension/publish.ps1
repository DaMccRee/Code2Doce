# Code2Doce MCP 扩展发布脚本
# 使用方法: .\publish.ps1 [patch|minor|major]

param(
    [ValidateSet('patch', 'minor', 'major', 'package')]
    [string]$VersionBump = 'package'
)

Write-Host "🚀 Code2Doce MCP 扩展发布工具" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

# 检查是否在正确的目录
if (!(Test-Path "package.json")) {
    Write-Host "❌ 错误: 请在 vscode-extension 目录下运行此脚本" -ForegroundColor Red
    exit 1
}

# 检查是否安装了 vsce
Write-Host "🔍 检查 vsce 工具..." -ForegroundColor Yellow
if (!(Get-Command vsce -ErrorAction SilentlyContinue)) {
    Write-Host "⚠️  未找到 vsce，正在安装..." -ForegroundColor Yellow
    npm install -g @vscode/vsce
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ vsce 安装失败，请手动运行: npm install -g @vscode/vsce" -ForegroundColor Red
        exit 1
    }
}
Write-Host "✅ vsce 已安装" -ForegroundColor Green

# 安装依赖
Write-Host ""
Write-Host "📦 安装依赖..." -ForegroundColor Yellow
npm install
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ 依赖安装失败" -ForegroundColor Red
    exit 1
}
Write-Host "✅ 依赖安装完成" -ForegroundColor Green

# 编译
Write-Host ""
Write-Host "🔨 编译 TypeScript..." -ForegroundColor Yellow
npm run compile
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ 编译失败" -ForegroundColor Red
    exit 1
}
Write-Host "✅ 编译成功" -ForegroundColor Green

# Lint 检查
Write-Host ""
Write-Host "🔍 运行 Lint 检查..." -ForegroundColor Yellow
npm run lint
if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠️  Lint 检查发现问题，但继续执行..." -ForegroundColor Yellow
}

# 打包或发布
Write-Host ""
if ($VersionBump -eq 'package') {
    Write-Host "📦 打包扩展（不发布）..." -ForegroundColor Yellow
    vsce package
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ 打包成功！" -ForegroundColor Green
        Write-Host ""
        Write-Host "生成的文件:" -ForegroundColor Cyan
        Get-ChildItem *.vsix | ForEach-Object {
            Write-Host "  📄 $($_.Name)" -ForegroundColor White
        }
        Write-Host ""
        Write-Host "💡 本地测试安装:" -ForegroundColor Yellow
        Write-Host "   code --install-extension $((Get-ChildItem *.vsix | Select-Object -First 1).Name)" -ForegroundColor Gray
    } else {
        Write-Host "❌ 打包失败" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "🚀 准备发布到 VS Code Marketplace..." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "📝 发布前检查清单:" -ForegroundColor Cyan
    Write-Host "  □ 已更新 package.json 中的 publisher 字段？" -ForegroundColor White
    Write-Host "  □ 已添加扩展图标 (resources/icon.png)？" -ForegroundColor White
    Write-Host "  □ README.md 内容完整？" -ForegroundColor White
    Write-Host "  □ CHANGELOG.md 已更新？" -ForegroundColor White
    Write-Host "  □ 已创建 Personal Access Token？" -ForegroundColor White
    Write-Host "  □ 已在 marketplace.visualstudio.com 创建 Publisher？" -ForegroundColor White
    Write-Host ""
    
    $confirm = Read-Host "确认继续发布？(y/N)"
    if ($confirm -ne 'y' -and $confirm -ne 'Y') {
        Write-Host "❌ 已取消发布" -ForegroundColor Yellow
        exit 0
    }
    
    Write-Host ""
    Write-Host "🔐 请确保已登录 vsce (如未登录，请运行: vsce login <publisher-id>)" -ForegroundColor Yellow
    Write-Host ""
    
    Write-Host "🚀 发布版本: $VersionBump" -ForegroundColor Yellow
    vsce publish $VersionBump
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "✅ 发布成功！" -ForegroundColor Green
        Write-Host ""
        Write-Host "🎉 扩展已提交到 VS Code Marketplace" -ForegroundColor Cyan
        Write-Host "📊 查看统计: https://marketplace.visualstudio.com/manage" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "⏰ 注意: 扩展可能需要几分钟才能在市场上可见" -ForegroundColor Yellow
    } else {
        Write-Host ""
        Write-Host "❌ 发布失败" -ForegroundColor Red
        Write-Host ""
        Write-Host "💡 常见问题:" -ForegroundColor Yellow
        Write-Host "  1. 确认已运行: vsce login <publisher-id>" -ForegroundColor White
        Write-Host "  2. 确认 Personal Access Token 有效且具有 Marketplace 权限" -ForegroundColor White
        Write-Host "  3. 确认 package.json 中的 publisher 字段正确" -ForegroundColor White
        Write-Host "  4. 查看详细说明: PUBLISHING.md" -ForegroundColor White
        exit 1
    }
}

Write-Host ""
Write-Host "🎊 完成!" -ForegroundColor Green
