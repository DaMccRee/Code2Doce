# Publisher 配置向导
# 帮助你快速配置 Publisher 信息

Write-Host "🎯 Code2Doce Publisher 配置向导" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

# 检查当前配置
$packageJsonPath = ".\package.json"
if (!(Test-Path $packageJsonPath)) {
    Write-Host "❌ 错误: 找不到 package.json 文件" -ForegroundColor Red
    Write-Host "   请在 vscode-extension 目录下运行此脚本" -ForegroundColor Yellow
    exit 1
}

$content = Get-Content $packageJsonPath -Raw | ConvertFrom-Json
$currentPublisher = $content.publisher

Write-Host "📋 当前配置:" -ForegroundColor Yellow
Write-Host "   Publisher: $currentPublisher" -ForegroundColor White
Write-Host ""

# 选项菜单
Write-Host "📝 请选择操作:" -ForegroundColor Cyan
Write-Host "   1. 我已经创建了 Publisher，需要更新 package.json" -ForegroundColor White
Write-Host "   2. 我还没有创建 Publisher，告诉我怎么做" -ForegroundColor White
Write-Host "   3. 查看当前配置" -ForegroundColor White
Write-Host "   4. 退出" -ForegroundColor White
Write-Host ""

$choice = Read-Host "请输入选项 (1-4)"

switch ($choice) {
    "1" {
        Write-Host ""
        Write-Host "✏️  更新 Publisher ID" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "请输入你在 marketplace.visualstudio.com 创建的 Publisher ID:" -ForegroundColor Yellow
        Write-Host "(例如: liangxuewen, code2doce, damccree)" -ForegroundColor Gray
        Write-Host ""
        
        $newPublisher = Read-Host "Publisher ID"
        
        if ([string]::IsNullOrWhiteSpace($newPublisher)) {
            Write-Host "❌ Publisher ID 不能为空" -ForegroundColor Red
            exit 1
        }
        
        # 验证格式（只允许小写字母、数字、连字符）
        if ($newPublisher -notmatch '^[a-z0-9-]+$') {
            Write-Host "❌ Publisher ID 格式无效" -ForegroundColor Red
            Write-Host "   只能包含小写字母、数字和连字符" -ForegroundColor Yellow
            exit 1
        }
        
        Write-Host ""
        Write-Host "📝 确认更新:" -ForegroundColor Yellow
        Write-Host "   旧值: $currentPublisher" -ForegroundColor Gray
        Write-Host "   新值: $newPublisher" -ForegroundColor Green
        Write-Host ""
        
        $confirm = Read-Host "确认更新？(y/N)"
        
        if ($confirm -eq 'y' -or $confirm -eq 'Y') {
            # 备份原文件
            Copy-Item $packageJsonPath "$packageJsonPath.backup"
            
            # 更新 publisher
            $content.publisher = $newPublisher
            
            # 保存（保持格式）
            $content | ConvertTo-Json -Depth 10 | Set-Content $packageJsonPath
            
            Write-Host ""
            Write-Host "✅ Publisher 已更新为: $newPublisher" -ForegroundColor Green
            Write-Host "📄 原文件已备份为: package.json.backup" -ForegroundColor Gray
            Write-Host ""
            Write-Host "🚀 下一步:" -ForegroundColor Cyan
            Write-Host "   1. 运行: vsce login $newPublisher" -ForegroundColor White
            Write-Host "   2. 输入你的 Personal Access Token" -ForegroundColor White
            Write-Host "   3. 运行: .\publish.ps1 patch" -ForegroundColor White
        } else {
            Write-Host "❌ 已取消" -ForegroundColor Yellow
        }
    }
    
    "2" {
        Write-Host ""
        Write-Host "📚 创建 Publisher 的步骤:" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "第一步: 访问 Marketplace 管理页面" -ForegroundColor Yellow
        Write-Host "   URL: https://marketplace.visualstudio.com/manage" -ForegroundColor White
        Write-Host "   1. 使用 Microsoft 账号登录" -ForegroundColor Gray
        Write-Host "   2. 点击 'Create publisher' 按钮" -ForegroundColor Gray
        Write-Host "   3. 填写信息:" -ForegroundColor Gray
        Write-Host "      - ID: 唯一标识符（建议: liangxuewen 或 code2doce）" -ForegroundColor Gray
        Write-Host "      - Name: 显示名称（Code2Doce 或你的名字）" -ForegroundColor Gray
        Write-Host "      - Email: 你的邮箱" -ForegroundColor Gray
        Write-Host "   4. 点击 'Create' 创建" -ForegroundColor Gray
        Write-Host ""
        
        Write-Host "第二步: 创建 Personal Access Token" -ForegroundColor Yellow
        Write-Host "   URL: https://dev.azure.com" -ForegroundColor White
        Write-Host "   1. 用同一个 Microsoft 账号登录" -ForegroundColor Gray
        Write-Host "   2. 右上角用户头像 → User Settings → Personal Access Tokens" -ForegroundColor Gray
        Write-Host "   3. 点击 '+ New Token'" -ForegroundColor Gray
        Write-Host "   4. 配置:" -ForegroundColor Gray
        Write-Host "      - Name: vscode-marketplace" -ForegroundColor Gray
        Write-Host "      - Scopes: Marketplace → Acquire + Manage" -ForegroundColor Gray
        Write-Host "   5. 复制并保存 Token（只显示一次！）" -ForegroundColor Gray
        Write-Host ""
        
        Write-Host "第三步: 更新配置" -ForegroundColor Yellow
        Write-Host "   1. 创建完成后，再次运行此脚本" -ForegroundColor Gray
        Write-Host "   2. 选择选项 1，输入你的 Publisher ID" -ForegroundColor Gray
        Write-Host ""
        
        Write-Host "📄 详细文档: CREATE_PUBLISHER.md" -ForegroundColor Cyan
        Write-Host ""
        
        $openDocs = Read-Host "是否打开详细文档？(y/N)"
        if ($openDocs -eq 'y' -or $openDocs -eq 'Y') {
            if (Test-Path "CREATE_PUBLISHER.md") {
                code "CREATE_PUBLISHER.md"
            } else {
                Write-Host "❌ 找不到 CREATE_PUBLISHER.md 文件" -ForegroundColor Red
            }
        }
        
        Write-Host ""
        $openBrowser = Read-Host "是否在浏览器中打开 Marketplace 管理页面？(y/N)"
        if ($openBrowser -eq 'y' -or $openBrowser -eq 'Y') {
            Start-Process "https://marketplace.visualstudio.com/manage"
            Write-Host "✅ 已在浏览器中打开" -ForegroundColor Green
        }
    }
    
    "3" {
        Write-Host ""
        Write-Host "📋 当前完整配置:" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Publisher:   $($content.publisher)" -ForegroundColor White
        Write-Host "Name:        $($content.name)" -ForegroundColor White
        Write-Host "DisplayName: $($content.displayName)" -ForegroundColor White
        Write-Host "Version:     $($content.version)" -ForegroundColor White
        Write-Host "Description: $($content.description)" -ForegroundColor White
        Write-Host ""
        
        if (Test-Path "resources\icon.png") {
            Write-Host "✅ 图标文件: resources\icon.png (存在)" -ForegroundColor Green
        } else {
            Write-Host "⚠️  图标文件: resources\icon.png (不存在)" -ForegroundColor Yellow
            Write-Host "   请先生成图标: 打开 generate_icon.html" -ForegroundColor Gray
        }
        
        Write-Host ""
        Write-Host "📄 配置文件: $packageJsonPath" -ForegroundColor Gray
    }
    
    "4" {
        Write-Host "👋 再见!" -ForegroundColor Cyan
        exit 0
    }
    
    default {
        Write-Host "❌ 无效的选项" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "🎊 完成!" -ForegroundColor Green
