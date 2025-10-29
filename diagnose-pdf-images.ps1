# 诊断 PDF 图片包含问题

$testMd = "test_pdf_with_images.md"
$testPdf = "test_diagnostic.pdf"

Write-Host "`n🔍 诊断 PDF 图片包含问题`n" -ForegroundColor Cyan

# 获取当前目录
$currentDir = Get-Location
Write-Host "📁 当前目录: $currentDir" -ForegroundColor Yellow

# 检查 Markdown 文件
Write-Host "`n📄 检查 Markdown 文件..." -ForegroundColor Yellow
if (Test-Path $testMd) {
    Write-Host "✅ 找到文件: $testMd" -ForegroundColor Green
    
    # 提取图片路径
    $content = Get-Content $testMd -Raw
    $imagePattern = '!\[.*?\]\((.*?)\)'
    $images = [regex]::Matches($content, $imagePattern) | ForEach-Object { $_.Groups[1].Value }
    
    Write-Host "`n🖼️  发现的图片引用:" -ForegroundColor Cyan
    foreach ($img in $images) {
        Write-Host "   $img" -ForegroundColor White
        
        # 检查图片是否存在
        $imgPath = Join-Path $currentDir $img
        if (Test-Path $imgPath) {
            Write-Host "   ✅ 图片存在: $imgPath" -ForegroundColor Green
        } else {
            Write-Host "   ❌ 图片不存在: $imgPath" -ForegroundColor Red
        }
    }
}

# 测试不同的 Pandoc 配置
Write-Host "`n🧪 测试配置 1: 使用当前目录作为资源路径" -ForegroundColor Yellow
pandoc $testMd -o "${testPdf}.v1.pdf" `
    --from gfm `
    --pdf-engine xelatex `
    -V CJKmainfont=SimSun `
    --resource-path . `
    --standalone `
    2>&1 | Select-String -Pattern "image|图片|not found" -CaseSensitive

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ 配置1成功" -ForegroundColor Green
} else {
    Write-Host "❌ 配置1失败" -ForegroundColor Red
}

Write-Host "`n🧪 测试配置 2: 使用绝对路径作为资源路径" -ForegroundColor Yellow
pandoc $testMd -o "${testPdf}.v2.pdf" `
    --from gfm `
    --pdf-engine xelatex `
    -V CJKmainfont=SimSun `
    --resource-path "$currentDir" `
    --standalone `
    2>&1 | Select-String -Pattern "image|图片|not found" -CaseSensitive

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ 配置2成功" -ForegroundColor Green
} else {
    Write-Host "❌ 配置2失败" -ForegroundColor Red
}

Write-Host "`n🧪 测试配置 3: 使用多个资源路径" -ForegroundColor Yellow
pandoc $testMd -o "${testPdf}.v3.pdf" `
    --from gfm `
    --pdf-engine xelatex `
    -V CJKmainfont=SimSun `
    --resource-path ".:./Builder:./Builder/img" `
    --standalone `
    2>&1 | Select-String -Pattern "image|图片|not found" -CaseSensitive

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ 配置3成功" -ForegroundColor Green
} else {
    Write-Host "❌ 配置3失败" -ForegroundColor Red
}

Write-Host "`n🧪 测试配置 4: 完整配置（包含 Lua filter）" -ForegroundColor Yellow
pandoc $testMd -o $testPdf `
    --from gfm `
    --pdf-engine xelatex `
    -V CJKmainfont=SimSun `
    -V documentclass=article `
    -V papersize=a4 `
    --lua-filter Builder/pandoc-wrap-tables.lua `
    --include-in-header Builder/pandoc-header-includes.tex `
    --resource-path ".:./Builder:./Builder/img" `
    --standalone `
    --verbose 2>&1 | Select-String -Pattern "image|图片|Missing|not found" -CaseSensitive

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ 配置4成功" -ForegroundColor Green
    
    if (Test-Path $testPdf) {
        $size = (Get-Item $testPdf).Length
        Write-Host "`n📊 PDF 信息:" -ForegroundColor Cyan
        Write-Host "   文件大小: $([math]::Round($size/1KB, 2)) KB" -ForegroundColor White
        
        $open = Read-Host "`n是否打开 PDF 检查图片? (Y/N)"
        if ($open -eq 'Y' -or $open -eq 'y') {
            Start-Process $testPdf
        }
    }
} else {
    Write-Host "❌ 配置4失败" -ForegroundColor Red
}

Write-Host ""
