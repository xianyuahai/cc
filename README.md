# Claude Code 通用启动器 v3.0

支持多服务商的 Claude Code 启动脚本，支持 OpenRouter、DeepSeek 官方、Z.ai、Anthropic 官方等多种 API 服务。

## 📁 文件说明

| 文件 | 说明 |
|------|------|
| `install.bat` | 安装脚本（将 cc.bat 安装到系统 PATH） |
| `uninstall.bat` | 卸载脚本 |
| `cc.bat` | Windows 批处理启动脚本 |
| `cc-config.json` | 服务商、模型、API Key 配置文件（可按项目/全局放置） |
| `demo-cc-config.json` | 示例配置（用于生成你的 cc-config.json） |

**安装后配置文件位置：**
- 配置目录：`%USERPROFILE%\.claude\`
- `cc-config.json`：全局配置（推荐把 API Key 放在这里，不要提交到 Git）

---

## 🚀 安装

### 首次安装

```cmd
# 以管理员身份运行 install.bat
# 或双击 install.bat 文件
install.bat
```

安装脚本会自动：
1. 创建 `%USERPROFILE%\.local\bin` 目录
2. 复制 `cc.bat` 到 `%USERPROFILE%\.local\bin\`
3. 创建 `%USERPROFILE%\.claude` 目录
4. 复制 `cc-config.json` 到 `%USERPROFILE%\.claude\cc-config.json`（若缺失则回退用 `demo-cc-config.json`）
5. 将 `%USERPROFILE%\.local\bin` 添加到用户 PATH

### 使用

```cmd
# 安装后，在任意位置运行
cc

# 或直接运行 cc.bat
cc
```

### 卸载

```cmd
# 运行 uninstall.bat
uninstall.bat
```

卸载时会：
1. 删除 `%USERPROFILE%\.local\bin\cc.bat`
2. 在删除 `%USERPROFILE%\.claude\cc-config.json` 前询问是否删除（默认不删）
3. 在从用户 PATH 移除 `%USERPROFILE%\.local\bin` 前询问是否移除（默认不移除）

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
      "apiKey": "（可选）API Key（建议只放在用户目录的全局配置里）",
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

1. **OpenRouter** - 多模型聚合服务（Kimi K2.5、GLM 4.7、MiniMax M2.1、Qwen3 Coder Next、Gemini 3 Pro、GPT-5.2、Claude Opus 4.6 等）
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
| `apiKey` | （可选）直接配置 API Key | "sk-..." |
| `models` | 模型列表数组 | 见下表 |

#### 模型配置参数

| 参数 | 说明 | 示例值 |
|------|------|--------|
| `name` | 模型显示名称 | "GLM 4.7" |
| `model` | 主模型 ID | "z-ai/glm-4.7" |
| `fastModel` | 轻量任务使用的模型 | "z-ai/glm-4.7" |
| `description` | 模型描述 | "智谱GLM模型" |

---

## 🔑 设置 API Key

API Key 优先级：
1. **配置文件**（优先）：
   - 项目目录下的 `cc-config.json`
   - 或 `%USERPROFILE%\.claude\cc-config.json`
2. **环境变量**（系统设置）
3. **手动输入**（临时）

### 方法1：配置文件（推荐）

在 `cc-config.json` 的对应 provider 中填写 `apiKey`：

**⚠️ 安全提醒**：
- `cc-config.json` 里如果包含 `apiKey`，属于敏感信息，**不要提交到 Git**
- 推荐：项目内只提交不含 `apiKey` 的配置；把 `apiKey` 放到 `%USERPROFILE%\.claude\cc-config.json`

### 方法2：环境变量

**CMD（临时）**
```cmd
set OPENROUTER_API_KEY=sk-or-你的key
cc.bat
```

**系统环境变量（永久）**
1. Win + R → 输入 `sysdm.cpl` → 回车
2. 高级 → 环境变量
3. 用户变量 → 新建
4. 变量名：`OPENROUTER_API_KEY`
5. 变量值：你的 API Key

---

## 🔧 高级配置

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

---

## 📋 使用流程

1. **准备配置**：项目放 `cc-config.json`（优先），或使用 `%USERPROFILE%\.claude\cc-config.json`
2. **配置 API Key**：在 `cc-config.json` 里填 `apiKey`（或设置环境变量）
3. **运行脚本**：双击 `cc.bat` 或命令行运行 `cc`
3. **选择服务商**：输入数字选择 API 服务商
4. **选择模型**：输入数字选择模型
5. **启动 Claude Code**
6. Claude Code 退出后脚本直接结束

---

## 🔍 故障排除

### 1. 配置文件不存在

确保配置文件位于：
- 当前目录：`cc-config.json`（优先）
- 或 `%USERPROFILE%\.claude\cc-config.json`
如果未安装，请运行 `install.bat`。

### 2. API Key 无效

- 检查 API Key 是否已添加到 `cc-config.json` 的对应 provider 的 `apiKey`
- 检查环境变量名是否与 `cc-config.json` 中的 `authTokenEnv` 一致
- 确认 Key 格式正确
- 验证 API Key 是否在对应服务商处有效

### 3. 模型响应错误

- 检查 `baseUrl` 是否正确
- 检查 `authType` 是否匹配服务商要求
- 查看服务商文档确认模型 ID

### 4. JSON 解析错误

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
          "name": "GLM 4.7",
          "model": "z-ai/glm-4.7",
          "fastModel": "z-ai/glm-4.7",
          "description": "智谱GLM模型"
        },
        {
          "name": "Claude Opus 4.6",
          "model": "anthropic/claude-opus-4.6",
          "fastModel": "anthropic/claude-opus-4.6",
          "description": "Claude Opus系列"
        }
      ]
    }
  ]
}
```

---

## 📄 许可证

MIT License - 自由使用和修改
