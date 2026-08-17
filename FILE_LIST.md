# SKChatSwift 项目文件清单

## 项目根目录

| 文件/目录 | 说明 | 大小 |
|-----------|------|------|
| `README.md` | 项目说明文档 | 3.9K |
| `GUIDE.md` | 完整开发指南 | 9.7K |
| `QUICK_START.md` | 快速使用说明 | 2.6K |
| `PROJECT_SUMMARY.md` | 项目完成总结 | 8.5K |
| `start.sh` | 一键启动脚本 | 2.0K |
| `SKChatSwift/` | iOS 前端项目目录 | - |
| `SKChatSwift.xcodeproj/` | Xcode 项目文件 | - |
| `SKChatSwiftBackend/` | Python 后端项目目录 | - |

## iOS 前端 (SKChatSwift/)

### 应用入口
- `SKChatSwiftApp.swift` - 应用主入口

### Models (数据模型)
- `User.swift` - 用户模型
- `Group.swift` - 群聊模型
- `Message.swift` - 消息模型
- `APIResponse.swift` - API 响应模型

### Views (视图)
- `MainTabView.swift` - 主 Tab 视图
- `Login/LoginView.swift` - 登录/注册页面
- `GroupList/GroupListView.swift` - 群聊列表页面
- `Chat/ChatView.swift` - 聊天详情页面
- `CreateGroup/CreateGroupView.swift` - 创建群聊页面
- `Profile/ProfileView.swift` - 个人中心页面

### ViewModels (视图模型)
- `LoginViewModel.swift` - 登录视图模型
- `GroupListViewModel.swift` - 群聊列表视图模型
- `ChatViewModel.swift` - 聊天视图模型
- `CreateGroupViewModel.swift` - 创建群聊视图模型

### Services (服务层)
- `APIService.swift` - API 请求服务
- `WebSocketService.swift` - WebSocket 服务
- `UserService.swift` - 用户服务（单例）

### Utils (工具类)
- `Constants.swift` - 常量定义
- `Extensions.swift` - 扩展方法

### Resources (资源)
- `Assets.xcassets/` - 图片资源
- `Info.plist` - 应用配置

## Python 后端 (SKChatSwiftBackend/)

### 核心文件
- `app.py` - 主应用入口
- `config.py` - 配置文件
- `models.py` - 数据库模型（7个表）
- `init_db.py` - 数据库初始化脚本
- `requirements.txt` - Python 依赖列表
- `start.sh` - 后端启动脚本
- `chat.db` - SQLite 数据库文件（40K）

### Routes (API 路由)
- `routes/__init__.py` - 路由初始化
- `routes/user.py` - 用户相关接口
- `routes/group.py` - 群聊相关接口
- `routes/message.py` - 消息相关接口
- `routes/upload.py` - 文件上传接口

### WebSocket
- `websocket/__init__.py` - WebSocket 初始化
- `websocket/chat_ws.py` - 聊天 WebSocket 处理

### Utils (工具类)
- `utils/__init__.py` - 工具初始化
- `utils/response.py` - 统一响应格式
- `utils/file_helper.py` - 文件上传工具

### 文档
- `README.md` - 后端说明文档
- `DBEAVER_GUIDE.md` - DBeaver 连接指南

### 其他
- `uploads/` - 上传文件目录
- `venv/` - Python 虚拟环境（已创建）

## 文件统计

### 代码文件
- **Swift 文件**: 20 个
- **Python 文件**: 14 个（不含 venv）
- **总计**: 34 个代码文件

### 文档文件
- **Markdown 文档**: 8 个
- **配置文件**: 3 个（Info.plist, project.pbxproj, requirements.txt）

### 数据库
- **SQLite 数据库**: 1 个（chat.db, 40K）
- **数据库表**: 7 个

## 代码行数统计

### iOS 前端
- Models: ~300 行
- Views: ~800 行
- ViewModels: ~300 行
- Services: ~400 行
- Utils: ~150 行
- **小计**: ~1950 行

### Python 后端
- Models: ~210 行
- Routes: ~700 行
- WebSocket: ~130 行
- Utils: ~70 行
- 其他: ~150 行
- **小计**: ~1260 行

### 文档
- Markdown 文档: ~1500 行
- **总计代码+文档**: ~4710 行

## 功能模块

### 已实现 ✅
1. 用户注册/登录
2. 群聊列表（未读数、最新消息）
3. 创建群聊（名称、简介、规则）
4. 删除群聊（左滑）
5. 聊天消息（发送、接收、历史）
6. WebSocket 实时推送
7. 群成员列表
8. 消息删除
9. 标记已读
10. 个人中心

### 待实现 ⏳
1. 图片消息
2. 文件消息
3. 视频消息
4. @提醒功能
5. 私聊功能
6. 消息回复/评论
7. 消息搜索
8. 群公告
9. 消息撤回
10. 表情包

## 数据库表结构

1. **users** - 用户表（4条测试数据）
2. **groups** - 群聊表（3条测试数据）
3. **group_members** - 群成员表（8条测试数据）
4. **messages** - 消息表
5. **message_replies** - 消息回复表
6. **unread_messages** - 未读消息表
7. **system_notices** - 系统通知表

## API 接口

### 用户接口 (5个)
- POST `/api/user/register` - 用户注册
- POST `/api/user/login` - 用户登录
- GET `/api/user/info` - 获取用户信息
- POST `/api/user/update` - 更新用户信息
- GET `/api/user/list` - 获取用户列表

### 群聊接口 (7个)
- POST `/api/group/create` - 创建群聊
- POST `/api/group/delete` - 删除群聊
- GET `/api/group/list` - 获取群聊列表
- GET `/api/group/members` - 获取群成员
- POST `/api/group/add_member` - 添加成员
- POST `/api/group/remove_member` - 移除成员
- GET `/api/group/info` - 获取群信息

### 消息接口 (7个)
- POST `/api/message/send` - 发送消息
- GET `/api/message/history` - 获取历史消息
- POST `/api/message/delete` - 删除消息
- POST `/api/message/read` - 标记已读
- POST `/api/message/reply` - 回复消息
- POST `/api/message/disable_comment` - 开启/关闭评论
- GET `/api/message/unread_count` - 获取未读数

### 上传接口 (3个)
- POST `/api/upload/image` - 上传图片
- POST `/api/upload/file` - 上传文件
- POST `/api/upload/avatar` - 上传头像

### WebSocket (1个)
- WS `/socket.io/` - WebSocket 连接

**总计**: 23 个 API 接口

## 测试数据

### 测试用户 (4个)
| ID | 用户名 | 密码 | 昵称 | 实名认证 |
|----|--------|------|------|----------|
| 1 | admin | 123456 | 管理员 | ✅ |
| 2 | user1 | 123456 | 用户1 | ✅ |
| 3 | user2 | 123456 | 用户2 | ✅ |
| 4 | user3 | 123456 | 用户3 | ❌ |

### 测试群聊 (3个)
| ID | 群名称 | 类型 | 成员数 |
|----|--------|------|--------|
| 1 | 技术交流群 | 自建群 | 3 |
| 2 | 项目讨论群 | 项目群 | 2 |
| 3 | 闲聊群 | 自建群 | 3 |

## 技术栈

### iOS 前端
- SwiftUI
- Combine
- URLSession
- URLSessionWebSocketTask
- UserDefaults

### Python 后端
- Flask 3.0
- Flask-SQLAlchemy
- Flask-SocketIO
- Flask-CORS
- SQLite
- Werkzeug

## 开发工具

- **IDE**: Xcode 15.0+
- **数据库工具**: DBeaver
- **API 测试**: curl / Postman
- **版本控制**: Git

## 项目特点

1. ✅ 完整的参考实现
2. ✅ 现代化技术栈
3. ✅ 详细的中文文档
4. ✅ 一键启动脚本
5. ✅ 数据库可视化
6. ✅ 测试数据齐全
7. ✅ 代码规范清晰
8. ✅ 架构设计合理

## 使用说明

详见：`QUICK_START.md`

## 开发指南

详见：`GUIDE.md`

## 项目总结

详见：`PROJECT_SUMMARY.md`

---

**项目状态**: ✅ 已完成
**创建时间**: 2024-08-17
**文件总数**: 50+ 个
**代码行数**: 4700+ 行
