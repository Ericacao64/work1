# Azure Portal 最小成本部署指南

> 本指南使用 Azure Portal 图形界面进行部署，选择最经济的配置选项

## 成本说明

**最小成本配置**（每月约 $5-15）：
- Storage Account: Standard LRS (~$0.02/GB)
- SQL Database: Basic 或 Serverless (~$5/月起)
- Function App: Consumption Plan (按使用付费，免费额度内免费)

---

## 部署步骤

### 步骤 1: 创建资源组

1. 在 [Azure Portal](https://portal.azure.com/) 点击 **"创建资源"** → 搜索 **"资源组"**
2. 点击 **"创建"**
3. 填写：
   - **资源组名称**: `work4-rg`
   - **区域**: 选择离你最近的区域（如 `East US`）
4. 点击 **"查看 + 创建"** → **"创建"**

---

### 步骤 2: 创建 Storage Account（存储账户）

1. 点击 **"创建资源"** → 搜索 **"存储账户"** → **"创建"**
2. **基本信息**：
   - **资源组**: 选择 `work4-rg`
   - **存储账户名称**: `work4storage` + 随机数字（必须全局唯一）
   - **区域**: 与资源组相同
   - **性能**: **标准**
   - **冗余**: **本地冗余存储(LRS)** ⚠️ 最便宜选项
3. 点击 **"下一步: 高级"**
   - **需要安全传输**: 保持启用
4. 点击 **"下一步: 网络"** → **"下一步: 数据保护"** → **"下一步: 标记"** → **"查看 + 创建"** → **"创建"**

**等待创建完成后**：
1. 进入创建的存储账户
2. 左侧菜单 → **"数据管理"** → **"静态网站"**
3. 启用静态网站，设置：
   - **索引文档名称**: `index.html`
   - **错误文档路径**: `index.html`
4. 点击 **"保存"**
5. 记录 **主终结点 URL**（稍后需要）

**创建容器**：
1. 左侧菜单 → **"容器"** → **"+ 容器"**
2. 名称: `assets`
3. 公共访问级别: **专用（无匿名访问）**
4. 点击 **"创建"**

**获取连接字符串**：
1. 左侧菜单 → **"访问密钥"**
2. 复制 **连接字符串**（key1 或 key2，稍后需要）

---

### 步骤 3: 创建 SQL Database

1. 点击 **"创建资源"** → 搜索 **"SQL 数据库"** → **"创建"**

2. **基本信息**：
   - **资源组**: `work4-rg`
   - **数据库名称**: `media_platform`
   - **服务器**: 点击 **"新建"**
     - **服务器名称**: `work4-sql-server` + 随机数字
     - **位置**: 与资源组相同
     - **身份验证方法**: **使用 SQL 身份验证**
     - **服务器管理员登录名**: `sqladmin`（或自定义）
     - **密码**: 设置强密码 ⚠️ **记录此密码**
     - 点击 **"确定"**
   - **想要使用 SQL 弹性池吗?**: **否**
   - **计算 + 存储**: 点击 **"配置数据库"**
     - 选择 **"基本"** 或 **"无服务器"** ⚠️ 最便宜选项
     - 点击 **"应用"**

3. 点击 **"下一步: 网络"**
   - **网络连接**: **公共终结点**
   - **防火墙规则**: 
     - ✅ **允许 Azure 服务和资源访问此服务器**（必须勾选）
     - ✅ **添加当前客户端 IP 地址**（可选，用于手动连接）

4. 点击 **"下一步: 安全"** → **"下一步: 其他设置"** → **"查看 + 创建"** → **"创建"**

**初始化数据库**：
1. 等待创建完成后，进入 SQL 数据库
2. 左侧菜单 → **"查询编辑器"**
3. 使用 SQL 管理员登录
4. 打开项目中的 `db/init.sql` 文件，复制所有内容
5. 粘贴到查询编辑器，点击 **"运行"**
6. 确认表创建成功

**记录信息**：
- 服务器名称: `work4-sql-server-xxx.database.windows.net`
- 数据库名: `media_platform`
- 用户名: `sqladmin`（或你设置的）
- 密码: （你设置的密码）

---

### 步骤 4: 创建 Function App

1. 点击 **"创建资源"** → 搜索 **"函数应用"** → **"创建"**

2. **基本信息**：
   - **资源组**: `work4-rg`
   - **函数应用名称**: `work4-functions` + 随机数字
   - **发布**: **代码**
   - **运行时堆栈**: **Python**
   - **版本**: **3.11**
   - **区域**: 与资源组相同

3. **托管**：
   - **操作系统**: **Linux** ⚠️ 通常比 Windows 便宜
   - **计划类型**: **使用量(无服务器)** ⚠️ 最便宜，按使用付费

4. 点击 **"下一步: 存储"**
   - **存储账户**: 选择步骤 2 创建的存储账户
   - **启用 Application Insights**: **否**（可选，会产生额外费用）

5. 点击 **"查看 + 创建"** → **"创建"**

---

### 步骤 5: 配置 Function App 环境变量

1. 等待 Function App 创建完成后，进入 Function App

2. 左侧菜单 → **"配置"** → **"应用程序设置"** → **"+ 新建应用程序设置"**

3. 逐个添加以下设置（点击 **"确定"** 保存每个设置）：

   ```
   FUNCTIONS_WORKER_RUNTIME = python
   ```
   
   ```
   API_KEY = <生成一个强随机密钥，例如: a1b2c3d4e5f6g7h8i9j0>
   ```
   ⚠️ **记录此 API_KEY，稍后前端需要**
   
   ```
   AZURE_STORAGE_ACCOUNT = <步骤2的存储账户名称>
   ```
   
   ```
   AZURE_STORAGE_CONNECTION_STRING = <步骤2复制的连接字符串>
   ```
   
   ```
   AZURE_STORAGE_CONTAINER = assets
   ```
   
   ```
   SQL_SERVER = <步骤3的服务器名称>.database.windows.net
   ```
   例如: `work4-sql-server-123.database.windows.net`
   
   ```
   SQL_DATABASE = media_platform
   ```
   
   ```
   SQL_USERNAME = <步骤3设置的用户名>
   ```
   例如: `sqladmin`
   
   ```
   SQL_PASSWORD = <步骤3设置的密码>
   ```
   
   ```
   SQL_ENCRYPT = true
   ```
   
   ```
   SQL_DRIVER = ODBC Driver 18 for SQL Server
   ```

4. 添加完所有设置后，点击顶部的 **"保存"**

5. 点击 **"继续"** 确认保存（可能需要重启应用）

---

### 步骤 6: 部署后端代码

**方法 A: 使用 VS Code（推荐）**

1. 安装扩展：
   - Azure Functions
   - Python

2. 打开项目 `backend` 文件夹

3. 按 `F1` → 输入 `Azure Functions: Deploy to Function App`
4. 选择步骤 4 创建的 Function App
5. 等待部署完成

**方法 B: 使用 Azure Portal 上传**

1. 在 Function App 中，左侧菜单 → **"部署中心"**
2. 选择 **"外部 Git"** 或 **"本地 Git"**
3. 按照向导完成设置

**方法 C: 使用 Azure CLI（如果已安装）**

```bash
cd backend
func azure functionapp publish <function-app-name>
```

---

### 步骤 7: 部署前端

1. 在存储账户中，左侧菜单 → **"容器"** → 点击 **"$web"** 容器（静态网站会自动创建）

2. 点击 **"上传"**

3. 上传 `frontend` 文件夹中的所有文件：
   - `index.html`
   - `app.js`
   - `styles.css`

4. 等待上传完成

5. 访问步骤 2 记录的 **主终结点 URL**（静态网站 URL）

---

### 步骤 8: 配置前端 API 端点

1. 访问前端静态网站 URL

2. 点击右上角的 **⚙️ 设置** 按钮

3. 填写：
   - **API Base URL**: `https://<function-app-name>.azurewebsites.net`
     例如: `https://work4-functions-123.azurewebsites.net`
   - **API Key**: 步骤 5 中设置的 `API_KEY`

4. 点击 **"保存"**

---

### 步骤 9: 配置 CORS（解决跨域问题）

1. 在 Function App 中，左侧菜单 → **"CORS"**

2. 在 **"允许的源"** 中添加：
   - 步骤 2 记录的静态网站 URL（例如: `https://work4storage123.z13.web.core.windows.net`）

3. 取消勾选 **"启用 Access-Control-Allow-Credentials"**（如果不需要）

4. 点击 **"保存"**

---

## 验证部署

1. **测试前端**: 访问静态网站 URL，应该能看到页面
2. **测试 API**: 在前端尝试上传文件或查看列表
3. **检查日志**: Function App → **"日志流"** 查看是否有错误

---

## 成本优化提示

- ✅ SQL Database 使用 **Basic** 或 **Serverless** 层级
- ✅ Function App 使用 **Consumption Plan**（按使用付费）
- ✅ Storage Account 使用 **LRS**（本地冗余）
- ❌ 不要启用 Application Insights（除非需要）
- ❌ 不使用 Cosmos DB（如果代码支持，可以移除相关配置）
- ❌ 不使用 Logic Apps（可选功能）

---

## 常见问题

**Q: SQL 连接失败？**
- 检查 SQL Server 防火墙规则中是否勾选了"允许 Azure 服务访问"
- 验证用户名、密码、服务器名称是否正确

**Q: 前端无法调用 API？**
- 检查 CORS 配置（步骤 9）
- 验证 API Key 是否正确

**Q: 文件上传失败？**
- 检查存储账户连接字符串是否正确
- 确认 `assets` 容器已创建

