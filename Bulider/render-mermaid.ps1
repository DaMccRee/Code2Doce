param(
    [string]$RootDir = ".",
    [string]$ImgDir = ".\img",
    [double]$Scale = 2
)

Set-Location -Path $RootDir
# 允许通过环境变量覆盖缩放倍数（可选）
if ($env:MERMAID_PNG_SCALE) {
    try { $Scale = [double]$env:MERMAID_PNG_SCALE } catch { }
}

# Ensure MERMAID_BIN is set: prefer user env, otherwise use a wrapper in the script directory if present
try {
    $scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
} catch {
    $scriptDir = Split-Path -Parent $PSCommandPath
}
$wrapper = Join-Path $scriptDir 'mermaid-wrapper.cmd'
if (-not $env:MERMAID_BIN -or [string]::IsNullOrWhiteSpace($env:MERMAID_BIN)) {
    if (Test-Path $wrapper) {
        $env:MERMAID_BIN = $wrapper
        Write-Host "MERMAID_BIN not set; using wrapper from script dir: $env:MERMAID_BIN"
    } else {
        Write-Host "MERMAID_BIN not set and no mermaid-wrapper.cmd found in script dir; will use 'mmdc' from PATH if available." -ForegroundColor Yellow
    }
} else {
    Write-Host "Using MERMAID_BIN from environment: $env:MERMAID_BIN"
}

# Ensure image directory exists
if (!(Test-Path -Path $ImgDir)) { New-Item -ItemType Directory -Path $ImgDir | Out-Null }

Get-ChildItem -Path $RootDir -Filter *.md -Recurse | ForEach-Object {
    $file = $_.FullName
    $text = Get-Content -Raw -Encoding UTF8 -Path $file
    $pattern = '(?ms)```mermaid\s*(.*?)```'
    $matches = [regex]::Matches($text, $pattern)
    if ($matches.Count -gt 0) {
        # 将匹配结果转为数组并按索引逆序处理，避免修改文本导致后续索引错位
        $matchList = @()
        foreach ($m in $matches) { $matchList += $m }
        $matchList = $matchList | Sort-Object { $_.Index } -Descending

        $i = 0
        foreach ($m in $matchList) {
            $i++
            $diagram = $m.Groups[1].Value.Trim()
            # compute a short hash based on file path + diagram to avoid collisions
            $md5 = [System.Security.Cryptography.MD5]::Create()
            $bytes = [System.Text.Encoding]::UTF8.GetBytes($diagram + "|" + $file)
            $hash = ([System.BitConverter]::ToString($md5.ComputeHash($bytes))).Replace('-','').ToLower()

            $mmd = Join-Path $Env:TEMP ("mermaid-$hash-$i.mmd")
            $pngName = "mermaid-$hash-$i.png"
            $png = Join-Path $ImgDir $pngName

            $diagram | Out-File -FilePath $mmd -Encoding UTF8
            Write-Host "Rendering mermaid block #$i in $file -> generate PNG(scale=$Scale) and append below: $png"

            # Call mmdc (mermaid-cli). Prefer MERMAID_BIN env var if set, otherwise use 'mmdc' from PATH.
            if ($env:MERMAID_BIN) { $mmdc = $env:MERMAID_BIN } else { $mmdc = "mmdc" }

            $exit = 1
            try {
                & $mmdc -i $mmd -o $png -s $Scale 2>&1 | ForEach-Object { Write-Host $_ }
                $exit = $LASTEXITCODE
            } catch {
                Write-Host "Error running mmdc for PNG: $_" -ForegroundColor Yellow
            }

            if (-not (Test-Path $png)) {
                Write-Host "Warning: PNG rendering failed for block #$i (exit $exit). Keeping original mermaid block only." -ForegroundColor Yellow
                Remove-Item $mmd -ErrorAction SilentlyContinue
                continue
            }

            Remove-Item $mmd -ErrorAction SilentlyContinue

            # Build relative path (保持与原脚本一致的相对路径策略)
            try { $relPath = Resolve-Path -Path $png -Relative -ErrorAction Stop } catch { $relPath = $png -replace '\\','/' }

            $imgMarkdown = "![mermaid]($relPath)"

            # 在 mermaid 代码块之后附加 PNG（若已附加则跳过，避免重复）
            $insertPos = $m.Index + $m.Length
            $after = $text.Substring($insertPos)
            $afterTrim = $after.TrimStart("`r","`n"," ","`t")
            if ($afterTrim.StartsWith($imgMarkdown)) {
                Write-Host "Image already appended for block #$i; skip."
                continue
            }

            $insertion = "`r`n`r`n$imgMarkdown`r`n"
            $text = $text.Substring(0, $insertPos) + $insertion + $after
        }

        # Write back
        $text | Out-File -FilePath $file -Encoding UTF8
        Write-Host "Updated $file"
    }
}

Write-Host "Render complete."