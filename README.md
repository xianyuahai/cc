# Claude Code 通用启动器 v3.0

支持多服务商的 Claude Code 启动脚本，支持 Windows、Linux 和 macOS。支持 OpenRouter、DeepSeek 官方、Z.ai、Anthropic 官方等多种 API 服务。

## 📁 文件说明

| 文件 | 说明 |
|------|------|
| `cc.bat` | Windows 批处理启动脚本 |
| `cc.sh` | Linux/macOS Bash 启动脚本 |
| `cc-config.json` | 服务商、模型配置文件（不含 API Key） |
| `install.bat` | Windows 安装脚本 |
| `uninstall.bat` | Windows 卸载脚本 |
| `install.sh` | Linux/macOS 安装脚本 |
| `uninstall.sh` | Linux/macOS 卸载脚本 |
| `demo-cc-config.json` | 示例配置模板 |
| `demo-cc-keys.json` | 密钥文件模板 |

**配置文件位置：**
- **Windows**: `%USERPROFILE%\.config\cc\cc-config.json`
- **Linux/macOS**: `~/.config/cc/cc-config.json`

**密钥文件位置：**
- **Windows**: `%USERPROFILE%\.config\cc\cc-keys.json`
- **Linux/macOS**: `~/.config/cc/cc-keys.json`
- 首次运行时自动创建，或从 `demo-cc-keys.json` 复制

**安全提示**: 密钥文件已添加到 `.gitignore`，不会被提交到 Git

---

## 🚀 安装与使用

### Windows

#### 首次安装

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

#### 使用

```cmd
# 安装后，在任意位置运行
cc

# 或直接运行 cc.bat
cc.bat
```

#### 卸载

```cmd
# 运行 uninstall.bat
uninstall.bat
```

---

### Linux / macOS

#### 安装（推荐）

```bash
# 方法1：使用安装脚本（推荐）
chmod +x install.sh
./install.sh

# 安装脚本会自动：
# 1. 创建 ~/.local/bin 目录（或 /usr/local/bin）
# 2. 复制 cc.sh 为 ~/.local/bin/cc
# 3. 创建 ~/.config/cc 目录
# 4. 复制配置文件到 ~/.config/cc/cc-config.json
# 5. 创建密钥文件 ~/.config/cc/cc-keys.json（从模板）
# 6. 添加到 PATH（修改 ~/.bashrc 或 ~/.zshrc）
```

#### 卸载

```bash
chmod +x uninstall.sh
./uninstall.sh
```

#### 手动安装

```bash
# 方法2：手动安装到系统 PATH
chmod +x cc.sh
sudo cp cc.sh /usr/local/bin/cc

# 创建配置目录
mkdir -p ~/.config/cc
cp demo-cc-config.json ~/.config/cc/cc-config.json
cp demo-cc-keys.json ~/.config/cc/cc-keys.json

# 然后可以直接使用
cc
```

#### 创建全局配置目录（手动）

```bash
mkdir -p ~/.config/cc
cp demo-cc-config.json ~/.config/cc/cc-config.json
cp demo-cc-keys.json ~/.config/cc/cc-keys.json
# 编辑密钥文件，添加你的 API Key
nano ~/.config/cc/cc-keys.json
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

### 密钥文件（推荐）

启动器使用独立的密钥文件存储 API Key，首次运行时会自动创建。

**密钥文件位置：**
- **Linux/macOS**: `~/.claude/cc-keys.json`
- **Windows**: `%USERPROFILE%\.claude\cc-keys.json`

**密钥文件格式：**
```json
{
  "OPENROUTER_API_KEY": "sk-or-v1-your-key-here",
  "DEEPSEEK_API_KEY": "sk-your-key-here",
  "ZAI_API_KEY": "your-zai-key-here",
  "ANTHROPIC_API_KEY": "sk-ant-your-key-here",
  "LOCAL_API_KEY": ""
}
```

**使用方式：**
1. 首次运行选择服务商后，会提示输入 API Key
2. 输入的 Key 会自动保存到密钥文件
3. 下次运行时自动从密钥文件读取

**⚠️ 安全提醒：**
- 密钥文件已添加到 `.gitignore`，不会被提交到 Git
- 密钥文件权限自动设置为 `600`（仅所有者可读写）

### 手动创建密钥文件

```bash
# 复制模板
cp demo-cc-keys.json ~/.claude/cc-keys.json

# 编辑填入你的 API Key
nano ~/.claude/cc-keys.json
```

### 环境变量（可选）

也可以使用环境变量，优先级高于密钥文件：

**Windows CMD（临时）**
```cmd
set OPENROUTER_API_KEY=sk-or-你的key
cc.bat
```

**Windows 系统环境变量（永久）**
1. Win + R → 输入 `sysdm.cpl` → 回车
2. 高级 → 环境变量
3. 用户变量 → 新建
4. 变量名：`OPENROUTER_API_KEY`
5. 变量值：你的 API Key

**Linux / macOS（临时）**
```bash
export OPENROUTER_API_KEY=sk-or-你的key
./cc.sh
```

**Linux / macOS（永久）**
添加到 `~/.bashrc` 或 `~/.zshrc`：
```bash
echo 'export OPENROUTER_API_KEY=sk-or-你的key' >> ~/.bashrc
source ~/.bashrc
```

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

### 交互式模式

1. **准备配置**：
   - Windows：`cc-config.json` 或 `%USERPROFILE%\.claude\cc-config.json`
   - Linux/macOS：`cc-config.json` 或 `$HOME/.claude/cc-config.json`

2. **配置 API Key**：在 `cc-config.json` 里填 `apiKey`（或设置环境变量）

3. **运行脚本**：
   - Windows：双击 `cc.bat` 或命令行运行 `cc`
   - Linux/macOS：`./cc.sh` 或 `cc`（如果已安装到 PATH）

4. **选择服务商**：输入数字选择 API 服务商
5. **选择模型**：输入数字选择模型
6. **启动 Claude Code**
7. Claude Code 退出后脚本直接结束

### 非交互式模式（自动化脚本）

通过环境变量指定服务商和模型：

**Windows:**
```cmd
set CC_PROVIDER=1
set CC_MODEL=1
cc.bat
```

**Linux/macOS:**
```bash
export CC_PROVIDER=1
export CC_MODEL=1
./cc.sh
```

或使用单行命令：
```bash
CC_PROVIDER=1 CC_MODEL=1 ./cc.sh
```

### 调试模式

设置 `CC_DIAG=1` 查看详细的配置信息：

**Windows:**
```cmd
set CC_DIAG=1
cc.bat
```

**Linux/macOS:**
```bash
CC_DIAG=1 ./cc.sh
```

---

## 🔍 故障排除

### 1. 配置文件不存在

确保配置文件位于：
- **Windows**: 当前目录 `cc-config.json`（优先）或 `%USERPROFILE%\.claude\cc-config.json`
- **Linux/macOS**: 当前目录 `cc-config.json`（优先）或 `$HOME/.claude/cc-config.json`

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

### 5. Linux/macOS 常见问题

**Python 未安装**
```bash
# Ubuntu/Debian
sudo apt-get install python3

# macOS
brew install python3

# CentOS/RHEL/Fedora
sudo dnf install python3
```

**权限被拒绝**
```bash
chmod +x cc.sh
```

**Claude Code 未安装**
```bash
npm install -g @anthropic-ai/claude-code
```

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
