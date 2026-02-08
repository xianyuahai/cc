# Claude Code 通用启动器 v2.0

支持多服务商的 Claude Code 启动脚本，支持 OpenRouter、DeepSeek 官方、Z.ai、Anthropic 官方等多种 API 服务。

## 📁 文件说明

| 文件 | 说明 |
|------|------|
| `cc.ps1` | PowerShell 独立脚本（推荐） |
| `cc.bat` | CMD 批处理脚本 |
| `cc-config.json` | 服务商和模型配置文件 |
| `cc-api-keys.json` | **API Key 配置文件（重要：不要提交到版本控制）** |
| `cc-profile.ps1` | PowerShell 函数配置（添加到 $PROFILE） |

---

## 🚀 快速开始

### 方法1：PowerShell 独立脚本（推荐）

```powershell
# 直接运行
.\cc.ps1

# 或指定配置文件
.\cc.ps1 -ConfigPath "C:\path\to\config.json"
```

### 方法2：添加到 PowerShell 配置文件

```powershell
# 1. 打开配置文件
notepad $PROFILE

# 2. 将 cc-profile.ps1 的内容粘贴进去
# 3. 保存后重新加载配置
. $PROFILE

# 4. 使用
cc
```

### 方法3：CMD 批处理

```cmd
# 双击运行 cc.bat
# 或命令行运行
cc.bat
```

---

## ⚙️ 配置文件说明 (cc-config.json)

### 配置文件结构

```json
{
  "providers": [
    {
      "name": "服务商名称",
      "description": "服务商描述",
      "baseUrl": "API端点URL",
      "authType": "认证类型 (bearer 或 api_key)",
      "authTokenEnv": "环境变量名",
      "models": [
        {
          "name": "模型显示名称",
          "model": "模型ID",
          "fastModel": "快速模型ID",
          "description": "模型描述"
        }
      ]
    }
  ]
}
```

### 内置服务商

1. **OpenRouter** - 多模型聚合服务
2. **DeepSeek Official** - DeepSeek 官方 API
3. **Z.ai** - 智谱 AI
4. **Anthropic Official** - Anthropic 官方 API
5. **Google Vertex AI** - Google 企业级服务
6. **Local/Custom** - 本地或自定义端点

### 添加自定义服务商

编辑 `cc-config.json`，在 `providers` 数组中添加：

```json
{
  "name": "我的服务商",
  "description": "自定义 API 服务商",
  "baseUrl": "https://api.example.com/v1",
  "authType": "bearer",
  "authTokenEnv": "MY_API_KEY",
  "models": [
    {
      "name": "GPT-4",
      "model": "gpt-4",
      "fastModel": "gpt-3.5-turbo",
      "description": "OpenAI GPT-4"
    }
  ]
}
```

### 配置参数说明

| 参数 | 说明 | 示例值 |
|------|------|--------|
| `name` | 服务商名称（显示用） | "OpenRouter" |
| `description` | 服务商描述 | "多模型聚合服务" |
| `baseUrl` | API 基础 URL | "https://api.example.com" |
| `authType` | 认证方式 | `"bearer"` 或 `"api_key"` |
| `authTokenEnv` | API Key 环境变量名 | `"OPENROUTER_API_KEY"` |
| `models` | 模型列表数组 | 见下表 |

#### 模型配置参数

| 参数 | 说明 | 示例值 |
|------|------|--------|
| `name` | 模型显示名称 | "DeepSeek V3" |
| `model` | 主模型 ID | "deepseek/deepseek-chat" |
| `fastModel` | 轻量任务使用的模型 | "deepseek/deepseek-chat" |
| `description` | 模型描述 | "性价比高" |

---

## 🔑 设置 API Key

API Key 优先级：
1. **手动输入**（临时）
2. **配置文件**（`cc-api-keys.json` - 推荐）
3. **环境变量**（系统设置）

### 方法1：配置文件（推荐）

编辑 `cc-api-keys.json` 文件，在对应服务商下填入 API Key：

```json
{
  "providers": [
    {
      "name": "OpenRouter",
      "apiKey": "sk-or-v1-你的key"
    },
    {
      "name": "DeepSeek Official",
      "apiKey": "sk-你的key"
    }
  ]
}
```

**⚠️ 安全提醒**：
- `cc-api-keys.json` 包含敏感信息，**不要提交到 Git**
- 已提供 `.gitignore` 文件，自动排除 API Key 文件
- 如需手动添加：
  ```
  cc-api-keys.json
  ```

### 方法2：环境变量

**PowerShell（永久）**
```powershell
[Environment]::SetEnvironmentVariable("OPENROUTER_API_KEY", "sk-or-你的key", "User")
[Environment]::SetEnvironmentVariable("DEEPSEEK_API_KEY", "sk-你的key", "User")
[Environment]::SetEnvironmentVariable("ANTHROPIC_API_KEY", "sk-ant-你的key", "User")
```

**CMD（临时）**
```cmd
set OPENROUTER_API_KEY=sk-or-你的key
```

**系统环境变量**
1. Win + R → 输入 `sysdm.cpl` → 回车
2. 高级 → 环境变量
3. 用户变量 → 新建
4. 变量名：`OPENROUTER_API_KEY`
5. 变量值：你的 API Key

### 环境变量冲突警告

如果系统环境变量已配置了 API Key，启动时会显示警告：

```
========================================
  WARNING: Environment Variable Found
========================================

Found API Key in environment variable: OPENROUTER_API_KEY

Options:
  1. Use environment variable value (keep existing)
  2. Use config file value (override environment)
  3. Enter a new API Key manually
```

选择：
- **1** - 使用环境变量中的 Key（保持现有设置）
- **2** - 使用配置文件中的 Key（覆盖环境变量）
- **3** - 手动输入新的 Key（临时使用）

---

## 🔧 高级配置

### 自定义环境变量前缀

你可以修改脚本使用不同的环境变量：

```json
{
  "authTokenEnv": "MY_CUSTOM_KEY"
}
```

### 支持本地部署

对于本地模型（如 Ollama、LM Studio）：

```json
{
  "name": "Local Ollama",
  "baseUrl": "http://localhost:11434/v1",
  "authType": "bearer",
  "authTokenEnv": "OLLAMA_API_KEY",
  "models": [
    {
      "name": "Llama 3.1",
      "model": "llama3.1",
      "fastModel": "llama3.1",
      "description": "本地 Llama"
    }
  ]
}
```

### 支持代理配置

在 PowerShell 中设置代理：
```powershell
$env:HTTPS_PROXY = "http://127.0.0.1:7890"
cc
```

---

## 📋 使用流程

1. **配置 API Key**：编辑 `cc-api-keys.json`，填入你的 API Key
2. **运行脚本**：`cc` 或 `.\cc.ps1`
3. **选择服务商**：输入数字选择 API 服务商
4. **处理 Key 冲突**（如有）：如果环境变量已设置，选择是否覆盖
5. **选择模型**：输入数字选择模型
6. **确认配置**：输入 Y 确认
7. **启动 Claude Code**

---

## 🔍 故障排除

### 1. 无法识别 `cc` 命令

- 确保已将函数添加到 `$PROFILE`
- 或直接使用 `.\cc.ps1`

### 2. 配置文件不存在

脚本会自动创建默认配置文件，或手动创建：
```powershell
Copy-Item cc-config.json $env:USERPROFILE\cc-config.json
```

### 3. API Key 无效

- 检查环境变量名是否与配置一致
- 确认 Key 格式正确
- 测试 Key：
  ```powershell
  $env:OPENROUTER_API_KEY = "你的key"
  cc
  ```

### 4. 模型响应错误

- 检查 `baseUrl` 是否正确
- 检查 `authType` 是否匹配服务商要求
- 查看服务商文档确认模型 ID

### 5. JSON 解析错误

使用在线 JSON 验证工具检查配置文件：
https://jsonlint.com/

---

## 🌐 获取 API Key

### OpenRouter
- 网站：https://openrouter.ai/
- 注册 → Settings → API Keys → Create Key
- 格式：`sk-or-v1-...`

### DeepSeek 官方
- 网站：https://platform.deepseek.com/
- 注册 → API Keys → 创建 Key
- 格式：`sk-...`

### Anthropic 官方
- 网站：https://console.anthropic.com/
- 注册 → Settings → API Keys
- 格式：`sk-ant-...`

### Z.ai (智谱)
- 网站：https://open.bigmodel.cn/
- 注册 → 查看 API Key

---

## 📝 示例配置

### OpenRouter 完整配置
```json
{
  "providers": [
    {
      "name": "OpenRouter",
      "description": "多模型聚合",
      "baseUrl": "https://openrouter.ai/api",
      "authType": "bearer",
      "authTokenEnv": "OPENROUTER_API_KEY",
      "models": [
        {
          "name": "DeepSeek V3",
          "model": "deepseek/deepseek-chat",
          "fastModel": "deepseek/deepseek-chat",
          "description": "性价比最高"
        },
        {
          "name": "Claude 3.7 Sonnet",
          "model": "anthropic/claude-3.7-sonnet",
          "fastModel": "anthropic/claude-3.5-haiku",
          "description": "Claude 最新"
        }
      ]
    }
  ]
}
```

### 多个服务商配置
```json
{
  "providers": [
    {
      "name": "OpenRouter",
      "baseUrl": "https://openrouter.ai/api",
      "authType": "bearer",
      "authTokenEnv": "OPENROUTER_API_KEY",
      "models": [...]
    },
    {
      "name": "DeepSeek",
      "baseUrl": "https://api.deepseek.com/anthropic",
      "authType": "bearer",
      "authTokenEnv": "DEEPSEEK_API_KEY",
      "models": [...]
    }
  ]
}
```

---

## 🤝 贡献

欢迎提交 Issue 或 PR 添加更多预设服务商！

---

## 📄 许可证

MIT License - 自由使用和修改
