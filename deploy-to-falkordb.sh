#!/bin/bash

# 部署 render-custom MCP 服務器到 FalkorDB 倉庫
# 用法: ./deploy-to-falkordb.sh

set -e

echo "🚀 開始部署 render-custom MCP 服務器到 FalkorDB 倉庫"

# 檢查是否在正確的目錄
if [ ! -f "package.json" ] || [ ! -f "src/index.ts" ]; then
    echo "❌ 錯誤：請在 render-custom 項目根目錄運行此腳本"
    exit 1
fi

# 檢查 Git 狀態
if [ -d ".git" ]; then
    echo "⚠️  發現現有的 Git 倉庫，將重新初始化"
    rm -rf .git
fi

# 初始化 Git 倉庫
echo "📝 初始化 Git 倉庫..."
git init
git add .

# 檢查是否有要忽略的文件
if [ -f ".gitignore" ]; then
    echo "✅ 發現 .gitignore 文件"
else
    echo "📝 創建 .gitignore 文件..."
    cat > .gitignore << 'EOF'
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
EOF
fi

git add .gitignore
git commit -m "Initial commit: Render Custom MCP Server"

# 添加 FalkorDB 倉庫為遠程倉庫
echo "🔗 添加 FalkorDB 倉庫為遠程倉庫..."
git remote add origin https://github.com/FalkorDB/FalkorDB.git

# 獲取最新的 master 分支
echo "📥 獲取 FalkorDB 倉庫內容..."
git fetch origin

# 創建新分支用於 MCP 服務器
BRANCH_NAME="feature/render-custom-mcp"
echo "🌿 創建新分支: $BRANCH_NAME"
git checkout -b $BRANCH_NAME

# 將 render-custom 項目移動到子目錄（如果需要）
if [ ! -d "render-custom" ]; then
    echo "📁 創建 render-custom 子目錄..."
    mkdir -p render-custom
    mv * render-custom/ 2>/dev/null || true
    mv render-custom/.git . 2>/dev/null || true
fi

# 提交更改
echo "💾 提交 render-custom MCP 服務器..."
git add .
git commit -m "Add render-custom MCP server for Render platform management

Features:
- List Render services
- Get service details
- Create web services
- Update environment variables
- Get deployment information
- List deployment history
- Get service metrics

No Docker required - runs directly on Node.js runtime"

# 推送到 FalkorDB 倉庫
echo "⬆️  推送分支到 FalkorDB 倉庫..."
git push -u origin $BRANCH_NAME

echo ""
echo "✅ 部署完成！"
echo ""
echo "📋 下一步操作："
echo "1. 在 GitHub 上訪問: https://github.com/FalkorDB/FalkorDB"
echo "2. 創建 Pull Request 從 $BRANCH_NAME 分支到 master"
echo "3. 或者直接合併到 master 分支"
echo ""
echo "🔗 Render 部署配置已準備就緒"
echo "   - render.yaml 文件包含完整的部署配置"
echo "   - 不使用 Docker，直接運行在 Node.js 環境"
echo ""
echo "🎯 部署到 Render:"
echo "1. 登入 Render Dashboard"
echo "2. 創建新 Web Service"
echo "3. 連接 FalkorDB 倉庫"
echo "4. 選擇 $BRANCH_NAME 分支"
echo "5. Render 會自動讀取 render.yaml 配置"
echo "6. 設定 RENDER_API_KEY 環境變數"
echo ""
echo "✨ 享受您的 Render MCP 服務器！"