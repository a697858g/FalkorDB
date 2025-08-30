#!/usr/bin/env node

/**
 * 自定義 Render MCP 服務器
 * 實現 Render 平台的管理和部署功能
 */

import { Server } from "@modelcontextprotocol/sdk/server/index.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} from "@modelcontextprotocol/sdk/types.js";
import axios, { AxiosInstance } from "axios";
import { z } from "zod";

// Render API 配置
const RENDER_API_BASE = "https://api.render.com/v1";
const API_KEY = process.env.RENDER_API_KEY;

if (!API_KEY) {
  throw new Error("RENDER_API_KEY 環境變數未設定");
}

// 創建 Render API 客戶端
const renderApi: AxiosInstance = axios.create({
  baseURL: RENDER_API_BASE,
  headers: {
    Authorization: `Bearer ${API_KEY}`,
    "Content-Type": "application/json",
  },
});

// 工具參數驗證模式
const ListServicesSchema = z.object({});

const GetServiceSchema = z.object({
  serviceId: z.string().describe("Render 服務 ID"),
});

const CreateWebServiceSchema = z.object({
  name: z.string().describe("服務名稱"),
  repo: z.string().url().describe("Git 倉庫 URL"),
  branch: z.string().optional().describe("分支名稱，預設為 main"),
  buildCommand: z.string().optional().describe("建置命令"),
  startCommand: z.string().describe("啟動命令"),
  runtime: z.enum(["node", "python", "go", "rust", "ruby", "elixir"]).optional().describe("運行時環境"),
  plan: z.enum(["starter", "standard", "pro", "pro_max", "pro_plus", "pro_ultra"]).optional().describe("定價方案"),
});

const UpdateEnvironmentVariablesSchema = z.object({
  serviceId: z.string().describe("服務 ID"),
  envVars: z.array(z.object({
    key: z.string().describe("環境變數名稱"),
    value: z.string().describe("環境變數值"),
  })).describe("環境變數列表"),
});

const GetDeploySchema = z.object({
  serviceId: z.string().describe("服務 ID"),
  deployId: z.string().describe("部署 ID"),
});

const ListDeploysSchema = z.object({
  serviceId: z.string().describe("服務 ID"),
  limit: z.number().min(1).max(100).optional().describe("返回結果數量限制"),
});

const GetMetricsSchema = z.object({
  serviceId: z.string().describe("服務 ID"),
  metricTypes: z.array(z.enum([
    "cpu_usage", "memory_usage", "http_request_count",
    "active_connections", "instance_count", "http_latency"
  ])).describe("指標類型"),
  startTime: z.string().optional().describe("開始時間 (RFC3339 格式)"),
  endTime: z.string().optional().describe("結束時間 (RFC3339 格式)"),
});

/**
 * 創建 MCP 服務器
 */
const server = new Server(
  {
    name: "render-custom",
    version: "1.0.0",
  },
  {
    capabilities: {
      tools: {},
    },
  }
);

/**
 * 列出可用工具
 */
server.setRequestHandler(ListToolsRequestSchema, async () => {
  return {
    tools: [
      {
        name: "list_services",
        description: "列出 Render 帳戶中的所有服務",
        inputSchema: {
          type: "object",
          properties: {},
        },
      },
      {
        name: "get_service",
        description: "獲取特定 Render 服務的詳細訊息",
        inputSchema: {
          type: "object",
          properties: {
            serviceId: {
              type: "string",
              description: "Render 服務 ID",
            },
          },
          required: ["serviceId"],
        },
      },
      {
        name: "create_web_service",
        description: "在 Render 上創建新的 Web 服務",
        inputSchema: {
          type: "object",
          properties: {
            name: {
              type: "string",
              description: "服務名稱",
            },
            repo: {
              type: "string",
              description: "Git 倉庫 URL",
            },
            branch: {
              type: "string",
              description: "分支名稱",
            },
            buildCommand: {
              type: "string",
              description: "建置命令",
            },
            startCommand: {
              type: "string",
              description: "啟動命令",
            },
            runtime: {
              type: "string",
              enum: ["node", "python", "go", "rust", "ruby", "elixir"],
              description: "運行時環境",
            },
            plan: {
              type: "string",
              enum: ["starter", "standard", "pro", "pro_max", "pro_plus", "pro_ultra"],
              description: "定價方案",
            },
          },
          required: ["name", "repo", "startCommand"],
        },
      },
      {
        name: "update_env_vars",
        description: "更新服務的環境變數",
        inputSchema: {
          type: "object",
          properties: {
            serviceId: {
              type: "string",
              description: "服務 ID",
            },
            envVars: {
              type: "array",
              items: {
                type: "object",
                properties: {
                  key: { type: "string" },
                  value: { type: "string" },
                },
                required: ["key", "value"],
              },
              description: "環境變數列表",
            },
          },
          required: ["serviceId", "envVars"],
        },
      },
      {
        name: "get_deploy",
        description: "獲取特定部署的詳細訊息",
        inputSchema: {
          type: "object",
          properties: {
            serviceId: {
              type: "string",
              description: "服務 ID",
            },
            deployId: {
              type: "string",
              description: "部署 ID",
            },
          },
          required: ["serviceId", "deployId"],
        },
      },
      {
        name: "list_deploys",
        description: "列出服務的部署歷史",
        inputSchema: {
          type: "object",
          properties: {
            serviceId: {
              type: "string",
              description: "服務 ID",
            },
            limit: {
              type: "number",
              description: "返回結果數量限制",
            },
          },
          required: ["serviceId"],
        },
      },
      {
        name: "get_metrics",
        description: "獲取服務的性能指標",
        inputSchema: {
          type: "object",
          properties: {
            serviceId: {
              type: "string",
              description: "服務 ID",
            },
            metricTypes: {
              type: "array",
              items: {
                type: "string",
                enum: ["cpu_usage", "memory_usage", "http_request_count", "active_connections", "instance_count", "http_latency"],
              },
              description: "指標類型",
            },
            startTime: {
              type: "string",
              description: "開始時間 (RFC3339 格式)",
            },
            endTime: {
              type: "string",
              description: "結束時間 (RFC3339 格式)",
            },
          },
          required: ["serviceId", "metricTypes"],
        },
      },
    ],
  };
});

/**
 * 處理工具調用
 */
server.setRequestHandler(CallToolRequestSchema, async (request) => {
  try {
    switch (request.params.name) {
      case "list_services": {
        const response = await renderApi.get("/services");
        return {
          content: [{
            type: "text",
            text: JSON.stringify(response.data, null, 2),
          }],
        };
      }

      case "get_service": {
        const { serviceId } = GetServiceSchema.parse(request.params.arguments);
        const response = await renderApi.get(`/services/${serviceId}`);
        return {
          content: [{
            type: "text",
            text: JSON.stringify(response.data, null, 2),
          }],
        };
      }

      case "create_web_service": {
        const params = CreateWebServiceSchema.parse(request.params.arguments);
        const payload = {
          type: "web_service",
          name: params.name,
          repo: params.repo,
          branch: params.branch || "main",
          buildCommand: params.buildCommand || "npm install && npm run build",
          startCommand: params.startCommand,
          runtime: params.runtime || "node",
          plan: params.plan || "starter",
        };

        const response = await renderApi.post("/services", payload);
        return {
          content: [{
            type: "text",
            text: `成功創建 Web 服務: ${response.data.service.name}\n服務 ID: ${response.data.service.id}\nURL: ${response.data.service.serviceDetails.url}`,
          }],
        };
      }

      case "update_env_vars": {
        const { serviceId, envVars } = UpdateEnvironmentVariablesSchema.parse(request.params.arguments);
        const response = await renderApi.put(`/services/${serviceId}/env-vars`, {
          envVars: envVars,
        });
        return {
          content: [{
            type: "text",
            text: `成功更新環境變數，共 ${envVars.length} 個變數`,
          }],
        };
      }

      case "get_deploy": {
        const { serviceId, deployId } = GetDeploySchema.parse(request.params.arguments);
        const response = await renderApi.get(`/services/${serviceId}/deploys/${deployId}`);
        return {
          content: [{
            type: "text",
            text: JSON.stringify(response.data, null, 2),
          }],
        };
      }

      case "list_deploys": {
        const { serviceId, limit = 10 } = ListDeploysSchema.parse(request.params.arguments);
        const response = await renderApi.get(`/services/${serviceId}/deploys`, {
          params: { limit },
        });
        return {
          content: [{
            type: "text",
            text: JSON.stringify(response.data, null, 2),
          }],
        };
      }

      case "get_metrics": {
        const { serviceId, metricTypes, startTime, endTime } = GetMetricsSchema.parse(request.params.arguments);
        const params: any = {
          metricTypes: metricTypes.join(","),
        };

        if (startTime) params.startTime = startTime;
        if (endTime) params.endTime = endTime;

        const response = await renderApi.get(`/services/${serviceId}/metrics`, { params });
        return {
          content: [{
            type: "text",
            text: JSON.stringify(response.data, null, 2),
          }],
        };
      }

      default:
        throw new Error(`未知工具: ${request.params.name}`);
    }
  } catch (error) {
    if (axios.isAxiosError(error)) {
      return {
        content: [{
          type: "text",
          text: `Render API 錯誤: ${error.response?.data?.message || error.message}`,
        }],
        isError: true,
      };
    }
    throw error;
  }
});

/**
 * 啟動服務器
 */
async function main() {
  const transport = new StdioServerTransport();
  await server.connect(transport);
  console.error("Render 自定義 MCP 服務器已啟動");
}

main().catch((error) => {
  console.error("服務器錯誤:", error);
  process.exit(1);
});
