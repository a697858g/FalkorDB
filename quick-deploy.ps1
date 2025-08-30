# 快速部署腳本 - 使用您的 Fork 倉庫
# 倉庫 URL: https://github.com/a697858g/FalkorDB (私有)

$GitHubUsername = "a697858g"  # 您的 GitHub 用戶名
$ServiceName = "render-custom-mcp"
$BranchName = "feature/render-custom-mcp"
$ForkRepoUrl = "https://github.com/$GitHubUsername/FalkorDB"

Write-Host "🚀 快速部署到個人 Fork 倉庫" -ForegroundColor Green
Write-Host "假設 GitHub 用戶名: $GitHubUsername" -ForegroundColor Yellow
Write-Host "Fork 倉庫 URL: $ForkRepoUrl" -ForegroundColor Cyan
Write-Host ""
Write-Host "⚠️  重要提醒:" -ForegroundColor Red
Write-Host "如果您的 GitHub 用戶名不是 '$GitHubUsername'，請先修改此腳本中的用戶名！" -ForegroundColor Red
Write-Host ""

$continue = Read-Host "是否繼續？(y/N)"
if ($continue -ne 'y' -and $continue -ne 'Y') {
    Write-Host "❌ 已取消部署" -ForegroundColor Red
    exit 0
}

# 檢查是否在正確的目錄
if (!(Test-Path "package.json") -or !(Test-Path "src/index.ts")) {
    Write-Host "❌ 錯誤：請在 render-custom 項目根目錄運行此腳本" -ForegroundColor Red
    exit 1
}

# 檢查 Render CLI
$cliPath = "H:\idm-dl-ok\Compressed\render-oss-cli_2.1.5_windows_amd64\cli_v2.1.5.exe"
if (!(Test-Path $cliPath)) {
    Write-Host "❌ 錯誤：找不到 Render CLI" -ForegroundColor Red
    exit 1
}

Write-Host "✅ 環境檢查通過" -ForegroundColor Green

# 清理舊的 Git 倉庫
if (Test-Path ".git") {
    Write-Host "🧹 清理舊的 Git 倉庫..." -ForegroundColor Yellow
    Remove-Item -Recurse -Force .git
}

# 初始化新的 Git 倉庫
Write-Host "🔧 初始化 Git 倉庫..." -ForegroundColor Cyan
git init
git add .

if (!(Test-Path ".gitignore")) {
    @"
node_modules/
build/
.env
.env.local
.env.*.local
npm-debug.log*
yarn-debug.log*
yarn-error.log*
.DS_Store
*.log
dist/
*.tsbuildinfo
"@ | Out-File -FilePath .gitignore -Encoding UTF8
}

git add .gitignore
git commit -m "Initial commit: Render Custom MCP Server"

# 設定遠程倉庫
Write-Host "🔗 設定遠程倉庫: $ForkRepoUrl" -ForegroundColor Cyan
git remote add origin $ForkRepoUrl

# 創建分支
Write-Host "🌿 創建功能分支: $BranchName" -ForegroundColor Cyan
git checkout -b $BranchName

# 提交代碼
Write-Host "💾 提交代碼..." -ForegroundColor Cyan
git add .
git commit -m @"
Add render-custom MCP server for Render platform management

Features:
- List Render services
- Get service details
- Create web services
- Update environment variables
- Get deployment information
- List deployment history
- Get service metrics

No Docker required - runs directly on Node.js runtime
"@

# 推送代碼
Write-Host "⬆️  推送代碼到 Fork 倉庫..." -ForegroundColor Cyan
try {
    git push -u origin $BranchName
    Write-Host "✅ 代碼推送成功！" -ForegroundColor Green
} catch {
    Write-Host "❌ 推送失敗: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "請確認:" -ForegroundColor Yellow
    Write-Host "1. Fork 倉庫已創建" -ForegroundColor White
    Write-Host "2. GitHub 用戶名正確" -ForegroundColor White
    Write-Host "3. 您有推送權限" -ForegroundColor White
    exit 1
}

# 使用 Render CLI 部署
Write-Host "" -ForegroundColor Yellow
Write-Host "🚀 使用 Render CLI 部署服務..." -ForegroundColor Yellow

try {
    # 檢查登入狀態
    $result = & $cliPath whoami 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ 未登入 Render，請先運行: & '$cliPath' login" -ForegroundColor Red
        exit 1
    }

    Write-Host "✅ Render CLI 已登入" -ForegroundColor Green

    # 創建服務
    Write-Host "➕ 創建服務: $ServiceName" -ForegroundColor Cyan
    & $cliPath services create $ServiceName --type web --repo $ForkRepoUrl --branch $BranchName

    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ 服務創建成功！" -ForegroundColor Green

        # 設定環境變數
        $apiKey = Read-Host "請輸入您的 Render API 金鑰 (可留空稍後設定)"
        if ($apiKey) {
            & $cliPath env set $ServiceName RENDER_API_KEY $apiKey
            Write-Host "✅ 環境變數設定成功！" -ForegroundColor Green
        }

        # 顯示服務信息
        Write-Host "" -ForegroundColor Green
        Write-Host "📊 服務信息:" -ForegroundColor Yellow
        try {
            $serviceInfo = & $cliPath services show $ServiceName
            Write-Host $serviceInfo -ForegroundColor White
        } catch {
            Write-Host "ℹ️  服務正在啟動中..." -ForegroundColor Cyan
        }

    } else {
        Write-Host "❌ 服務創建失敗" -ForegroundColor Red
    }

} catch {
    Write-Host "❌ Render CLI 操作失敗: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "" -ForegroundColor Green
Write-Host "🎉 部署流程完成！" -ForegroundColor Green
Write-Host "" -ForegroundColor Green
Write-Host "📋 總結:" -ForegroundColor Yellow
Write-Host "• 倉庫: $ForkRepoUrl" -ForegroundColor White
Write-Host "• 分支: $BranchName" -ForegroundColor White
Write-Host "• 服務: $ServiceName" -ForegroundColor White
Write-Host "" -ForegroundColor Green
Write-Host "🔗 管理命令:" -ForegroundColor Cyan
Write-Host "  查看日誌: & '$cliPath' logs $ServiceName" -ForegroundColor White
Write-Host "  重啟服務: & '$cliPath' restart $ServiceName" -ForegroundColor White
Write-Host "" -ForegroundColor Green
Write-Host "✨ 享受您的私有 Render MCP 服務器！" -ForegroundColor Magenta