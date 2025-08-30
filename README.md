# 自定義 Render MCP 服務器

這是一個自定義的 Model Context Protocol (MCP) 服務器，用於與 Render 平台進行交互，提供完整的 Render 服務管理和部署功能。

## 功能特點

- ✅ 列出 Render 帳戶中的所有服務
- ✅ 獲取特定服務的詳細訊息
- ✅ 創建新的 Web 服務
- ✅ 更新服務的環境變數
- ✅ 獲取部署詳細訊息
- ✅ 列出服務的部署歷史
- ✅ 獲取服務性能指標

## 本地開發

### 環境準備

1. 安裝 Node.js (>= 16)
2. 獲取 Render API 金鑰：
   - 登入 [Render Dashboard](https://dashboard.render.com/)
   - 前往 Account Settings → API Keys
   - 生成新的 API 金鑰

### 安裝和運行

```bash
# 安裝依賴
npm install

# 編譯 TypeScript
npm run build

# 設定環境變數並運行
RENDER_API_KEY=your_api_key_here npm start
```

## 部署到 Render

### 方法 1: 使用 Render CLI（推薦 - 完全自動化）

Render CLI 提供命令行介面，讓您無需進入 Web 儀表板即可管理和部署服務。

#### 1. 安裝和設定 Render CLI

```bash
# 安裝 Render CLI
npm install -g @render/cli

# 登入 Render（會開啟瀏覽器進行認證）
render login

# 驗證登入狀態
render whoami
```

#### 2. 使用自動化部署腳本

**Windows (PowerShell)**:
```powershell
.\deploy-with-cli.ps1
```

**Linux/macOS**:
```bash
# 將 PowerShell 腳本轉換為 Bash
# 或者手動執行以下命令
render services create render-custom-mcp \
  --type web \
  --repo https://github.com/FalkorDB/FalkorDB \
  --branch feature/render-custom-mcp
```

#### 3. 手動 CLI 命令

```bash
# 創建服務
render services create render-custom-mcp \
  --type web \
  --repo https://github.com/FalkorDB/FalkorDB \
  --branch feature/render-custom-mcp

# 部署服務
render deploy --service-name render-custom-mcp

# 查看服務狀態
render services show render-custom-mcp

# 查看日誌
render logs render-custom-mcp

# 重啟服務
render restart render-custom-mcp
```

#### 4. 設定環境變數

```bash
# 設定 API 金鑰
render env set render-custom-mcp RENDER_API_KEY your_api_key_here

# 其他環境變數會自動設定
# NODE_ENV=production
# PORT=自動分配
```

### 方法 2: 使用 FalkorDB 倉庫 + GitHub 集成

1. **運行部署腳本**：

   **Windows (PowerShell)**:
   ```powershell
   .\deploy-to-falkordb.ps1
   ```

   **Linux/macOS (Bash)**:
   ```bash
   chmod +x deploy-to-falkordb.sh
   ./deploy-to-falkordb.sh
   ```

2. **在 GitHub 上創建 Pull Request**：
   - 訪問: https://github.com/FalkorDB/FalkorDB
   - 從 `feature/render-custom-mcp` 分支創建 PR 到 `master`

3. **使用 Render CLI 部署**：
   ```bash
   render services create render-custom-mcp \
     --type web \
     --repo https://github.com/FalkorDB/FalkorDB \
     --branch feature/render-custom-mcp
   ```

### 方法 2: 使用獨立倉庫

1. 將 render-custom 項目推送到您自己的 GitHub 倉庫

2. 在 Render Dashboard 中：
   - 點擊 "New" → "Web Service"
   - 連接您的倉庫
   - 選擇 render-custom 倉庫

3. 配置服務：
   - **Name**: `render-custom-mcp`
   - **Runtime**: `Node`
   - **Build Command**: `npm install && npm run build`
   - **Start Command**: `npm start`

4. 設定環境變數：
   - `NODE_ENV`: `production`
   - `RENDER_API_KEY`: 您的 Render API 金鑰
   - `PORT`: 自動設定

### 方法 3: 使用獨立倉庫

1. 將 render-custom 項目推送到您自己的 GitHub 倉庫

2. 使用 Render CLI 部署：
   ```bash
   # 替換為您的倉庫 URL
   render services create render-custom-mcp \
     --type web \
     --repo https://github.com/your-username/your-repo \
     --branch main
   ```

3. 或者使用儀表板：
   - 登入 Render Dashboard
   - 點擊 "New" → "Web Service"
   - 連接您的倉庫
   - 選擇 render-custom 倉庫
   - Render 會自動讀取 `render.yaml` 配置

## 配置說明

### 環境變數

| 變數名稱 | 必需 | 說明 |
|---------|------|------|
| `RENDER_API_KEY` | 是 | Render API 金鑰 |
| `NODE_ENV` | 否 | 運行環境 (development/production) |
| `PORT` | 否 | 服務端口 (Render 自動設定) |

### MCP 設定

將以下配置添加到您的 MCP 設定文件中：

```json
{
  "mcpServers": {
    "render-custom": {
      "command": "node",
      "args": ["/path/to/render-custom/build/index.js"],
      "env": {
        "RENDER_API_KEY": "your_api_key_here"
      },
      "alwaysAllow": [
        "list_services",
        "get_service",
        "create_web_service",
        "update_env_vars",
        "get_deploy",
        "list_deploys",
        "get_metrics"
      ]
    }
  }
}
```

## 使用方式

一旦 MCP 服務器配置完成，您可以通過支持 MCP 的 AI 助手使用以下命令：

- "列出我的所有 Render 服務"
- "獲取服務 xyz 的詳細訊息"
- "創建一個新的 Node.js Web 服務"
- "更新服務的環境變數"
- "查看服務的部署歷史"
- "獲取服務的性能指標"

## 安全注意事項

- 🔒 確保 `RENDER_API_KEY` 安全保存，不要提交到版本控制系統
- 🔒 使用 Render 的私有網路功能來保護服務間通訊
- 🔒 定期輪換 API 金鑰
- 🔒 監控服務使用情況和費用

## 故障排除

### 常見問題

1. **API 金鑰錯誤**: 確認 `RENDER_API_KEY` 正確設定
2. **權限不足**: 確認 API 金鑰有足夠的權限
3. **服務不存在**: 確認服務 ID 正確
4. **網路問題**: 檢查網路連接和防火牆設定

### 除錯模式

啟用詳細日誌：
```bash
DEBUG=* npm start
```

## 貢獻

歡迎提交 Issue 和 Pull Request！

## 授權

ISC License
