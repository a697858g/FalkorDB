# 部署到個人 Fork 倉庫的腳本
# 用法: .\deploy-to-my-fork.ps1 -GitHubUsername "您的用戶名"

param(
    [Parameter(Mandatory=$true)]
    [string]$GitHubUsername,

    [string]$ServiceName = "render-custom-mcp",
    [string]$BranchName = "feature/render-custom-mcp"
)

# 構造 fork 倉庫 URL
$ForkRepoUrl = "https://github.com/$GitHubUsername/FalkorDB"

Write-Host "🚀 部署到個人 Fork 倉庫" -ForegroundColor Green
Write-Host "GitHub 用戶名: $GitHubUsername" -ForegroundColor Cyan
Write-Host "Fork 倉庫 URL: $ForkRepoUrl" -ForegroundColor Cyan
Write-Host "分支名稱: $BranchName" -ForegroundColor Cyan
Write-Host ""

# 檢查是否在正確的目錄
if (!(Test-Path "package.json") -or !(Test-Path "src/index.ts")) {
    Write-Host "❌ 錯誤：請在 render-custom 項目根目錄運行此腳本" -ForegroundColor Red
    exit 1
}

# 檢查 Render CLI 是否已安裝
$cliPath = "H:\idm-dl-ok\Compressed\render-oss-cli_2.1.5_windows_amd64\cli_v2.1.5.exe"
if (!(Test-Path $cliPath)) {
    Write-Host "❌ 錯誤：找不到 Render CLI，請確認安裝路徑" -ForegroundColor Red
    Write-Host "預期路徑: $cliPath" -ForegroundColor Yellow
    exit 1
}

Write-Host "✅ 找到 Render CLI: $cliPath" -ForegroundColor Green

# 步驟 1: 初始化 Git 倉庫並推送代碼
Write-Host "" -ForegroundColor Yellow
Write-Host "📝 步驟 1: 準備 Git 倉庫" -ForegroundColor Yellow

if (Test-Path ".git") {
    Write-Host "⚠️  發現現有的 Git 倉庫，將重新初始化" -ForegroundColor Yellow
    Remove-Item -Recurse -Force .git
}

Write-Host "🔧 初始化 Git 倉庫..." -ForegroundColor Cyan
git init
git add .

# 檢查是否有要忽略的文件
if (!(Test-Path ".gitignore")) {
    Write-Host "📝 創建 .gitignore 文件..." -ForegroundColor Cyan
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

Write-Host "🔗 添加個人 Fork 倉庫為遠程倉庫..." -ForegroundColor Cyan
git remote add origin $ForkRepoUrl

Write-Host "📥 獲取倉庫內容..." -ForegroundColor Cyan
try {
    git fetch origin
} catch {
    Write-Host "ℹ️  Fork 倉庫可能為空，這是正常的" -ForegroundColor Yellow
}

Write-Host "🌿 創建功能分支..." -ForegroundColor Cyan
git checkout -b $BranchName

Write-Host "💾 提交 render-custom MCP 服務器..." -ForegroundColor Cyan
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

Write-Host "⬆️  推送分支到個人 Fork 倉庫..." -ForegroundColor Cyan
git push -u origin $BranchName

Write-Host "✅ Git 操作完成！" -ForegroundColor Green

# 步驟 2: 使用 Render CLI 部署
Write-Host "" -ForegroundColor Yellow
Write-Host "🚀 步驟 2: 使用 Render CLI 部署" -ForegroundColor Yellow

# 檢查登入狀態
Write-Host "🔐 檢查登入狀態..." -ForegroundColor Cyan
try {
    $result = & $cliPath whoami 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ 已登入 Render" -ForegroundColor Green
    } else {
        Write-Host "❌ 未登入 Render" -ForegroundColor Red
        Write-Host "請運行以下命令登入:" -ForegroundColor Yellow
        Write-Host "  & '$cliPath' login" -ForegroundColor Cyan
        exit 1
    }
} catch {
    Write-Host "❌ 登入檢查失敗: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 創建新服務
Write-Host "➕ 創建新服務..." -ForegroundColor Cyan
Write-Host "使用倉庫: $ForkRepoUrl" -ForegroundColor White
Write-Host "使用分支: $BranchName" -ForegroundColor White

try {
    & $cliPath services create $ServiceName --type web --repo $ForkRepoUrl --branch $BranchName
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ 服務創建成功！" -ForegroundColor Green
    } else {
        Write-Host "❌ 服務創建失敗" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ 服務創建失敗: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 步驟 3: 設定環境變數
Write-Host "" -ForegroundColor Yellow
Write-Host "⚙️  步驟 3: 設定環境變數" -ForegroundColor Yellow

$apiKey = Read-Host "請輸入您的 Render API 金鑰 (如果不想設定請留空)"

if ($apiKey) {
    Write-Host "🔑 設定 RENDER_API_KEY..." -ForegroundColor Cyan
    try {
        & $cliPath env set $ServiceName RENDER_API_KEY $apiKey
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ 環境變數設定成功！" -ForegroundColor Green
        } else {
            Write-Host "⚠️  環境變數設定可能失敗，請手動在 Render 儀表板中設定" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "⚠️  環境變數設定失敗: $($_.Exception.Message)" -ForegroundColor Yellow
        Write-Host "請在 Render 儀表板中手動設定 RENDER_API_KEY" -ForegroundColor Yellow
    }
} else {
    Write-Host "ℹ️  跳過環境變數設定" -ForegroundColor Yellow
    Write-Host "請在 Render 儀表板中手動設定 RENDER_API_KEY" -ForegroundColor Cyan
}

# 步驟 4: 顯示服務信息
Write-Host "" -ForegroundColor Yellow
Write-Host "📊 步驟 4: 服務信息" -ForegroundColor Yellow

try {
    Write-Host "🔍 獲取服務詳細信息..." -ForegroundColor Cyan
    $serviceInfo = & $cliPath services show $ServiceName
    Write-Host "服務信息:" -ForegroundColor Green
    Write-Host $serviceInfo -ForegroundColor White
} catch {
    Write-Host "⚠️  無法獲取服務詳細信息" -ForegroundColor Yellow
}

Write-Host "" -ForegroundColor Green
Write-Host "🎉 部署完成！" -ForegroundColor Green
Write-Host "" -ForegroundColor Green

Write-Host "📋 重要信息:" -ForegroundColor Yellow
Write-Host "• 服務名稱: $ServiceName" -ForegroundColor White
Write-Host "• 分支名稱: $BranchName" -ForegroundColor White
Write-Host "• 倉庫 URL: $ForkRepoUrl" -ForegroundColor White
Write-Host "• 倉庫狀態: 私有 (已 fork)" -ForegroundColor White
Write-Host "" -ForegroundColor Green

Write-Host "🔗 管理命令:" -ForegroundColor Yellow
Write-Host "  查看日誌: & '$cliPath' logs $ServiceName" -ForegroundColor Cyan
Write-Host "  重啟服務: & '$cliPath' restart $ServiceName" -ForegroundColor Cyan
Write-Host "  刪除服務: & '$cliPath' services delete $ServiceName" -ForegroundColor Cyan
Write-Host "" -ForegroundColor Green

Write-Host "💡 使用提示:" -ForegroundColor Cyan
Write-Host "• 確保 RENDER_API_KEY 已正確設定" -ForegroundColor White
Write-Host "• 服務啟動可能需要幾分鐘" -ForegroundColor White
Write-Host "• 可以使用 AI 助手通過 MCP 協議管理您的 Render 服務" -ForegroundColor White
Write-Host "• 您的代碼現在安全地存儲在私有 Fork 倉庫中" -ForegroundColor White
Write-Host "" -ForegroundColor Green

Write-Host "✨ 享受您的私有 Render MCP 服務器！" -ForegroundColor Magenta