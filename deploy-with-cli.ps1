# 使用 Render CLI 部署 render-custom MCP 服務器
# 用法: .\deploy-with-cli.ps1

param(
    [string]$ServiceName = "render-custom-mcp",
    [string]$BranchName = "feature/render-custom-mcp"
)

Write-Host "🚀 使用 Render CLI 部署 render-custom MCP 服務器" -ForegroundColor Green

# 檢查 Render CLI 是否已安裝
Write-Host "🔍 檢查 Render CLI..." -ForegroundColor Cyan
try {
    $cliVersion = & render --version 2>$null
    Write-Host "✅ Render CLI 已安裝: $cliVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Render CLI 未安裝" -ForegroundColor Red
    Write-Host "📦 安裝 Render CLI:" -ForegroundColor Yellow
    Write-Host "   npm install -g @render/cli" -ForegroundColor Cyan
    exit 1
}

# 檢查是否已登入
Write-Host "🔐 檢查登入狀態..." -ForegroundColor Cyan
try {
    $loginStatus = & render whoami 2>$null
    Write-Host "✅ 已登入: $loginStatus" -ForegroundColor Green
} catch {
    Write-Host "❌ 未登入 Render" -ForegroundColor Red
    Write-Host "🔑 請先登入:" -ForegroundColor Yellow
    Write-Host "   render login" -ForegroundColor Cyan
    exit 1
}

# 檢查服務是否已存在
Write-Host "📋 檢查服務狀態..." -ForegroundColor Cyan
try {
    $serviceInfo = & render services list | Where-Object { $_ -match $ServiceName }
    if ($serviceInfo) {
        Write-Host "⚠️  服務 '$ServiceName' 已存在" -ForegroundColor Yellow
        Write-Host "   服務信息: $serviceInfo" -ForegroundColor White

        # 詢問是否要重新部署
        $redeploy = Read-Host "是否要重新部署現有服務? (y/N)"
        if ($redeploy -ne 'y' -and $redeploy -ne 'Y') {
            Write-Host "❌ 取消部署" -ForegroundColor Red
            exit 0
        }
    } else {
        Write-Host "✅ 服務 '$ServiceName' 不存在，將創建新服務" -ForegroundColor Green
    }
} catch {
    Write-Host "ℹ️  無法檢查服務狀態，將嘗試創建新服務" -ForegroundColor Yellow
}

# 部署服務
Write-Host "⬆️  開始部署服務..." -ForegroundColor Cyan
try {
    if ($serviceInfo) {
        # 重新部署現有服務
        Write-Host "🔄 重新部署現有服務..." -ForegroundColor Yellow
        & render deploy --service-name $ServiceName
    } else {
        # 創建新服務
        Write-Host "➕ 創建新服務..." -ForegroundColor Yellow
        & render services create $ServiceName --type web --repo https://github.com/FalkorDB/FalkorDB --branch $BranchName
    }

    Write-Host "" -ForegroundColor Green
    Write-Host "✅ 部署成功！" -ForegroundColor Green
    Write-Host "" -ForegroundColor Green

    # 顯示服務信息
    Write-Host "📊 服務信息:" -ForegroundColor Yellow
    try {
        $serviceDetails = & render services show $ServiceName
        Write-Host $serviceDetails -ForegroundColor White
    } catch {
        Write-Host "ℹ️  無法獲取服務詳細信息" -ForegroundColor Yellow
    }

    Write-Host "" -ForegroundColor Green
    Write-Host "🔗 管理命令:" -ForegroundColor Yellow
    Write-Host "   查看日誌: render logs $ServiceName" -ForegroundColor Cyan
    Write-Host "   重啟服務: render restart $ServiceName" -ForegroundColor Cyan
    Write-Host "   刪除服務: render services delete $ServiceName" -ForegroundColor Cyan
    Write-Host "   列出所有服務: render services list" -ForegroundColor Cyan

} catch {
    Write-Host "❌ 部署失敗: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "" -ForegroundColor Yellow
    Write-Host "🔧 故障排除:" -ForegroundColor Yellow
    Write-Host "1. 確保 render.yaml 文件正確配置" -ForegroundColor White
    Write-Host "2. 檢查 RENDER_API_KEY 環境變數" -ForegroundColor White
    Write-Host "3. 確認 GitHub 倉庫和分支存在" -ForegroundColor White
    Write-Host "4. 檢查網路連接" -ForegroundColor White
    exit 1
}

Write-Host "" -ForegroundColor Green
Write-Host "✨ 享受您的 Render MCP 服務器！" -ForegroundColor Magenta
Write-Host "💡 提示: 您現在可以使用 AI 助手通過 MCP 協議管理您的 Render 服務" -ForegroundColor Cyan