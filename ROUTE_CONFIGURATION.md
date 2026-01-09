# Azure Functions 路由配置验证

## 路由配置总结

### host.json 配置
- `routePrefix`: 未设置（使用默认值 `"api"`）
- 完整路径 = `routePrefix` + `route`

### 函数路由映射表

| 函数名称 | HTTP 方法 | Route 配置 | 完整路径 | 前端调用 | 状态 |
|---------|----------|-----------|---------|---------|------|
| assets_list | GET, OPTIONS | `assets` | `/api/assets` | `GET /api/assets` | ✅ |
| assets_create | POST, OPTIONS | `assets` | `/api/assets` | `POST /api/assets` | ✅ |
| assets_get | GET, OPTIONS | `assets/{id}` | `/api/assets/{id}` | `GET /api/assets/{id}` | ✅ |
| assets_update | PUT, OPTIONS | `assets/{id}` | `/api/assets/{id}` | `PUT /api/assets/{id}` | ✅ |
| assets_delete | DELETE, OPTIONS | `assets/{id}` | `/api/assets/{id}` | `DELETE /api/assets/{id}` | ✅ |

## 前端 API 调用路径

1. **创建资产**: `POST /api/assets` → `assets_create` 函数
2. **获取资产列表**: `GET /api/assets` → `assets_list` 函数
3. **获取单个资产**: `GET /api/assets/{id}` → `assets_get` 函数
4. **更新资产**: `PUT /api/assets/{id}` → `assets_update` 函数
5. **删除资产**: `DELETE /api/assets/{id}` → `assets_delete` 函数

## CORS 配置

所有函数都支持：
- OPTIONS 方法（CORS preflight）
- CORS 头：`Access-Control-Allow-Origin: https://mystorage867.z33.web.core.windows.net`

## 验证检查清单

- [x] host.json 配置正确（使用默认 routePrefix）
- [x] 所有 function.json 路由配置正确
- [x] 前端 API 调用路径与后端路由匹配
- [x] 所有函数都支持 OPTIONS 方法
- [x] 所有函数都包含 CORS 头
- [x] HTTP 方法配置正确（GET/POST/PUT/DELETE/OPTIONS）

## 注意事项

1. **路由冲突**: `assets_list` (GET) 和 `assets_create` (POST) 使用相同路由 `assets`，但通过 HTTP 方法区分，这是正确的配置。

2. **参数路由**: `assets_get`, `assets_update`, `assets_delete` 使用 `assets/{id}` 路由，需要提供 `id` 参数。

3. **部署要求**: 修改配置后需要重新部署 Azure Functions 才能生效。

4. **测试建议**: 
   - 测试所有 HTTP 方法（GET, POST, PUT, DELETE）
   - 测试 OPTIONS 请求（CORS preflight）
   - 测试带参数的路由（`/api/assets/{id}`）
   - 测试不带参数的路由（`/api/assets`）

