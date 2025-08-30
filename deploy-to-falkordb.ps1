# 部署 render-custom MCP 服務器到 FalkorDB 倉庫
# 用法: .\deploy-to-falkordb.ps1

param(
    [string]$BranchName = "feature/render-custom-mcp"
)

Write-Host "🚀 開始部署 render-custom MCP 服務器到 FalkorDB 倉庫" -ForegroundColor Green

# 檢查是否在正確的目錄
if (!(Test-Path "package.json") -or !(Test-Path "src/index.ts")) {
    Write-Host "❌ 錯誤：請在 render-custom 項目根目錄運行此腳本" -ForegroundColor Red
    exit 1
}

# 檢查 Git 狀態
if (Test-Path ".git") {
    Write-Host "⚠️  發現現有的 Git 倉庫，將重新初始化" -ForegroundColor Yellow
    Remove-Item -Recurse -Force .git
}

# 初始化 Git 倉庫
Write-Host "📝 初始化 Git 倉庫..." -ForegroundColor Cyan
git init
git add .

# 檢查是否有要忽略的文件
if (Test-Path ".gitignore") {
    Write-Host "✅ 發現 .gitignore 文件" -ForegroundColor Green
} else {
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

# 添加 FalkorDB 倉庫為遠程倉庫
Write-Host "🔗 添加 FalkorDB 倉庫為遠程倉庫..." -ForegroundColor Cyan
git remote add origin https://github.com/FalkorDB/FalkorDB.git

# 獲取最新的 master 分支
Write-Host "📥 獲取 FalkorDB 倉庫內容..." -ForegroundColor Cyan
git fetch origin

# 創建新分支用於 MCP 服務器
Write-Host "🌿 創建新分支: $BranchName" -ForegroundColor Cyan
git checkout -b $BranchName

# 將 render-custom 項目移動到子目錄（如果需要）
if (!(Test-Path "render-custom")) {
    Write-Host "📁 創建 render-custom 子目錄..." -ForegroundColor Cyan
    New-Item -ItemType Directory -Path "render-custom" -Force
    Get-ChildItem -Exclude "render-custom", ".git" | Move-Item -Destination "render-custom/"
}

# 提交更改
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

# 推送到 FalkorDB 倉庫
Write-Host "⬆️  推送分支到 FalkorDB 倉庫..." -ForegroundColor Cyan
git push -u origin $BranchName

Write-Host "" -ForegroundColor Green
Write-Host "✅ 部署完成！" -ForegroundColor Green
Write-Host "" -ForegroundColor Green
Write-Host "📋 下一步操作：" -ForegroundColor Yellow
Write-Host "1. 在 GitHub 上訪問: https://github.com/FalkorDB/FalkorDB" -ForegroundColor White
Write-Host "2. 創建 Pull Request 從 $BranchName 分支到 master" -ForegroundColor White
Write-Host "3. 或者直接合併到 master 分支" -ForegroundColor White
Write-Host "" -ForegroundColor Green
Write-Host "🔗 Render 部署配置已準備就緒" -ForegroundColor Cyan
Write-Host "   - render.yaml 文件包含完整的部署配置" -ForegroundColor White
Write-Host "   - 不使用 Docker，直接運行在 Node.js 環境" -ForegroundColor White
Write-Host "" -ForegroundColor Green
Write-Host "🎯 部署到 Render (推薦使用 CLI):" -ForegroundColor Yellow
Write-Host "1. 安裝 Render CLI:" -ForegroundColor White
Write-Host "   npm install -g @render/cli" -ForegroundColor Cyan
Write-Host "2. 登入 Render:" -ForegroundColor White
Write-Host "   render login" -ForegroundColor Cyan
Write-Host "3. 部署服務:" -ForegroundColor White
Write-Host "   render deploy --service-name render-custom-mcp" -ForegroundColor Cyan
Write-Host "" -ForegroundColor Green
Write-Host "或者使用儀表板:" -ForegroundColor Yellow
Write-Host "1. 登入 Render Dashboard" -ForegroundColor White
Write-Host "2. 創建新 Web Service" -ForegroundColor White
Write-Host "3. 連接 FalkorDB 倉庫" -ForegroundColor White
Write-Host "4. 選擇 $BranchName 分支" -ForegroundColor White
Write-Host "5. Render 會自動讀取 render.yaml 配置" -ForegroundColor White
Write-Host "6. 設定 RENDER_API_KEY 環境變數" -ForegroundColor White
Write-Host "" -ForegroundColor Green
Write-Host "✨ 享受您的 Render MCP 服務器！" -ForegroundColor Magenta