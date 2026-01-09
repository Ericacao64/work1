# API Key 配置和调试指南

## 问题分析

如果遇到 401 Unauthorized 错误，可能的原因包括：

1. **API Key 未设置**：Azure Functions 环境变量中没有设置 `API_KEY`
2. **API Key 不匹配**：请求中的 API Key 与环境中配置的不一致
3. **Header 名称问题**：请求头名称大小写不匹配
4. **空格问题**：API Key 前后可能有空格

## 已修复的问题

### 1. Header 大小写支持
所有函数现在支持以下 header 名称变体：
- `x-api-key` (小写)
- `X-Api-Key` (混合大小写)
- `X-API-Key` (全大写)

### 2. 空格处理
认证逻辑会自动去除 API Key 前后的空格。

### 3. 详细日志
所有函数现在都会记录：
- 请求方法
- API Key 是否存在
- API Key 的实际值（用于调试）
- 认证失败的原因

## 配置步骤

### 1. 在 Azure Functions 中设置 API Key

#### 方法 1：通过 Azure 门户
1. 登录 Azure 门户
2. 导航到你的 Function App
3. 进入 **Configuration** → **Application settings**
4. 添加新的应用设置：
   - **Name**: `API_KEY`
   - **Value**: `zxcvbnm9876Aa` (你的实际 API Key)
5. 点击 **Save**

#### 方法 2：通过 Azure CLI
```bash
az functionapp config appsettings set \
  --name <your-function-app-name> \
  --resource-group <your-resource-group> \
  --settings API_KEY=zxcvbnm9876Aa
```

#### 方法 3：通过 local.settings.json (仅本地开发)
```json
{
  "Values": {
    "API_KEY": "zxcvbnm9876Aa"
  }
}
```

### 2. 在前端配置 API Key

1. 打开前端应用
2. 点击右上角的 ⚙️ 设置按钮
3. 在 "API Key" 输入框中输入：`zxcvbnm9876Aa`
4. 点击 "Save"

## 调试步骤

### 1. 检查日志
查看 Azure Functions 的日志输出，应该能看到：
```
Request method: GET, API Key present: True, API Key value: zxcvbnm9876Aa
INFO: API key validation successful
```

如果认证失败，会看到：
```
ERROR: Invalid API key provided.
  Provided key length: 14, First 3 chars: zxc
  Expected key length: 14, First 3 chars: zxc
  Keys match: False
```

### 2. 验证环境变量
在 Azure Functions 中，可以通过以下方式验证：
- 在 Function App 的 **Configuration** 中查看 `API_KEY` 是否存在
- 在函数代码中添加临时日志：`print(f"API_KEY from env: {os.getenv('API_KEY')}")`

### 3. 测试 API Key
使用 curl 或 Postman 测试：
```bash
curl -X GET \
  https://workfunction867-hbhuh4h4dpapcgay.uksouth-01.azurewebsites.net/api/assets \
  -H "x-api-key: zxcvbnm9876Aa"
```

## 常见问题

### Q: 为什么还是 401？
A: 检查以下几点：
1. 确保 Azure Functions 中设置了 `API_KEY` 环境变量
2. 确保环境变量的值与请求中的 API Key 完全一致（包括大小写和空格）
3. 检查请求头名称是否正确（`x-api-key`）
4. 查看函数日志，确认 API Key 是否被正确接收

### Q: 如何确认 API Key 被正确传递？
A: 查看函数日志，应该能看到：
```
Request method: GET, API Key present: True, API Key value: zxcvbnm9876Aa
```

如果看到 `API Key value: None`，说明请求头没有被正确传递。

### Q: 本地开发时如何跳过认证？
A: 在 `local.settings.json` 中不设置 `API_KEY`，或者设置为空字符串。函数会检测到环境变量未设置并跳过认证。

## 安全建议

1. **使用强密码**：API Key 应该足够复杂，包含大小写字母、数字和特殊字符
2. **定期轮换**：定期更换 API Key
3. **不要提交到代码库**：`local.settings.json` 应该添加到 `.gitignore`
4. **使用 Azure Key Vault**：对于生产环境，考虑使用 Azure Key Vault 存储敏感信息

