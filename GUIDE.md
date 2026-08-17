# SKChatSwift 项目完整指南

## 项目概述

SKChatSwift 是一个基于 SwiftUI 的聊天应用，参考了 SKConstructionSite 项目的聊天功能实现。项目包含 iOS 前端和 Python 后端两部分。

## 项目结构

```
SKChatSwift/
├── SKChatSwift/                    # iOS 前端项目
│   ├── SKChatSwiftApp.swift       # 应用入口
│   ├── Models/                     # 数据模型
│   │   ├── User.swift             # 用户模型
│   │   ├── Group.swift            # 群聊模型
│   │   ├── Message.swift          # 消息模型
│   │   └── APIResponse.swift      # API响应模型
│   ├── Views/                      # SwiftUI 视图
│   │   ├── Login/                 # 登录页面
│   │   ├── GroupList/             # 群聊列表
│   │   ├── Chat/                  # 聊天详情
│   │   ├── CreateGroup/           # 创建群聊
│   │   ├── Profile/               # 个人中心
│   │   └── MainTabView.swift      # 主Tab视图
│   ├── ViewModels/                # 视图模型
│   │   ├── LoginViewModel.swift
│   │   ├── GroupListViewModel.swift
│   │   ├── ChatViewModel.swift
│   │   └── CreateGroupViewModel.swift
│   ├── Services/                  # 服务层
│   │   ├── APIService.swift       # API服务
│   │   ├── WebSocketService.swift # WebSocket服务
│   │   └── UserService.swift      # 用户服务
│   ├── Utils/                     # 工具类
│   │   ├── Constants.swift        # 常量定义
│   │   └── Extensions.swift       # 扩展方法
│   └── Resources/                 # 资源文件
│       └── Assets.xcassets        # 图片资源
├── SKChatSwift.xcodeproj/         # Xcode 项目文件
├── SKChatSwiftBackend/            # Python 后端项目
│   ├── app.py                     # 主应用入口
│   ├── config.py                  # 配置文件
│   ├── models.py                  # 数据库模型
│   ├── routes/                    # API 路由
│   │   ├── user.py               # 用户路由
│   │   ├── group.py              # 群聊路由
│   │   ├── message.py            # 消息路由
│   │   └── upload.py             # 上传路由
│   ├── websocket/                 # WebSocket
│   │   └── chat_ws.py            # 聊天WebSocket
│   ├── utils/                     # 工具类
│   │   ├── response.py           # 响应工具
│   │   └── file_helper.py        # 文件工具
│   ├── uploads/                   # 上传文件目录
│   ├── requirements.txt           # Python 依赖
│   ├── init_db.py                # 数据库初始化脚本
│   ├── start.sh                  # 后端启动脚本
│   ├── README.md                 # 后端说明文档
│   └── DBEAVER_GUIDE.md          # DBeaver 连接指南
├── start.sh                      # 快速启动脚本
└── README.md                     # 项目说明文档
```

## 功能特性

### 已实现功能

#### 用户模块
- ✅ 用户注册
- ✅ 用户登录
- ✅ 用户信息管理
- ✅ 登录状态持久化

#### 群聊模块
- ✅ 群聊列表显示
- ✅ 创建群聊（群名称、简介、群规则）
- ✅ 删除群聊（左滑删除）
- ✅ 未读消息数显示
- ✅ 最新消息预览
- ✅ 群成员列表

#### 聊天模块
- ✅ 发送文本消息
- ✅ 接收消息（WebSocket 实时推送）
- ✅ 消息历史记录
- ✅ 消息时间显示
- ✅ 消息气泡样式（自己/对方）
- ✅ 删除消息
- ✅ 标记已读

#### 界面特性
- ✅ SwiftUI 声明式 UI
- ✅ 下拉刷新
- ✅ 加载状态提示
- ✅ 错误提示
- ✅ 空状态展示

### 待实现功能

- [ ] 图片消息（上传、显示、预览）
- [ ] 文件消息（上传、下载、预览）
- [ ] 视频消息
- [ ] @提醒功能
- [ ] 私聊功能
- [ ] 消息回复/评论
- [ ] 消息搜索
- [ ] 群公告
- [ ] 消息撤回
- [ ] 表情包
- [ ] 语音消息
- [ ] 视频通话

## 技术栈

### iOS 前端
- **UI 框架**: SwiftUI
- **网络请求**: URLSession
- **WebSocket**: URLSessionWebSocketTask
- **图片加载**: AsyncImage
- **本地存储**: UserDefaults
- **状态管理**: ObservableObject + @Published + Combine

### Python 后端
- **Web 框架**: Flask 3.0
- **数据库**: SQLite (SQLAlchemy ORM)
- **WebSocket**: Flask-SocketIO
- **跨域处理**: Flask-CORS
- **文件上传**: Werkzeug

## 快速开始

### 方式一：使用快速启动脚本（推荐）

```bash
cd /Users/wangwei/Desktop/k3-work/chat/SKChatSwift
./start.sh
```

此脚本会自动：
1. 启动 Python 后端服务
2. 打开 Xcode 项目

### 方式二：手动启动

#### 1. 启动后端服务

```bash
cd /Users/wangwei/Desktop/k3-work/chat/SKChatSwift/SKChatSwiftBackend

# 创建虚拟环境（首次运行）
python3 -m venv venv

# 激活虚拟环境
source venv/bin/activate

# 安装依赖
pip install -r requirements.txt

# 初始化数据库（首次运行）
python init_db.py

# 启动服务
python app.py
```

后端服务将在 http://localhost:5000 启动

#### 2. 打开 iOS 项目

```bash
cd /Users/wangwei/Desktop/k3-work/chat/SKChatSwift
open SKChatSwift.xcodeproj
```

在 Xcode 中：
1. 选择目标设备（iPhone 模拟器或真机）
2. 点击运行按钮（⌘ + R）

## 测试账号

后端初始化时会创建以下测试账号：

| 用户名 | 密码 | 昵称 | 说明 |
|--------|------|------|------|
| admin | 123456 | 管理员 | 已实名认证 |
| user1 | 123456 | 用户1 | 已实名认证 |
| user2 | 123456 | 用户2 | 已实名认证 |
| user3 | 123456 | 用户3 | 未实名认证 |

## 数据库

### 数据库信息

- **类型**: SQLite
- **文件**: `SKChatSwiftBackend/chat.db`
- **路径**: `/Users/wangwei/Desktop/k3-work/chat/SKChatSwift/SKChatSwiftBackend/chat.db`

### 使用 DBeaver 查看数据库

详细步骤请参考：`SKChatSwiftBackend/DBEAVER_GUIDE.md`

简要步骤：
1. 打开 DBeaver
2. 新建连接 -> 选择 SQLite
3. 选择数据库文件路径
4. 测试连接并完成

### 数据库表

- **users** - 用户表
- **groups** - 群聊表
- **group_members** - 群成员表
- **messages** - 消息表
- **message_replies** - 消息回复表
- **unread_messages** - 未读消息表
- **system_notices** - 系统通知表

## API 接口

### 基础信息

- **Base URL**: http://localhost:5000
- **WebSocket URL**: ws://localhost:5000

### 用户接口

#### 登录
```
POST /api/user/login
Content-Type: application/json

{
  "username": "admin",
  "password": "123456"
}
```

#### 注册
```
POST /api/user/register
Content-Type: application/json

{
  "username": "newuser",
  "password": "123456",
  "nickname": "新用户"
}
```

### 群聊接口

#### 获取群聊列表
```
GET /api/group/list?user_id=1
```

#### 创建群聊
```
POST /api/group/create
Content-Type: application/json

{
  "group_name": "测试群",
  "brief_introduction": "这是一个测试群",
  "group_rule": "群规则内容",
  "group_rule_setting": 1,
  "user_id": 1
}
```

### 消息接口

#### 发送消息
```
POST /api/message/send
Content-Type: application/json

{
  "group_id": 1,
  "user_id": 1,
  "message": "你好",
  "content_type": 1
}
```

#### 获取消息历史
```
GET /api/message/history?group_id=1&user_id=1&page_size=50
```

更多 API 接口请查看后端代码。

## 配置说明

### 修改后端地址

如果在真机上运行，需要修改后端地址为电脑的局域网 IP：

编辑 `SKChatSwift/Utils/Constants.swift`:

```swift
struct Constants {
    static let baseURL = "http://192.168.1.100:5000"  // 修改为你的电脑IP
    static let wsURL = "ws://192.168.1.100:5000"      // 修改为你的电脑IP
}
```

### 查看电脑 IP

```bash
# macOS
ifconfig | grep "inet " | grep -v 127.0.0.1
```

## 开发指南

### 添加新功能

1. **添加数据模型**: 在 `Models/` 目录下创建新的模型文件
2. **添加 API 接口**: 在 `Services/APIService.swift` 中添加新的请求方法
3. **添加视图模型**: 在 `ViewModels/` 目录下创建新的 ViewModel
4. **添加视图**: 在 `Views/` 目录下创建新的 SwiftUI 视图

### 代码规范

- 使用 SwiftUI 声明式语法
- 遵循 MVVM 架构模式
- 使用 Combine 处理异步事件
- 使用 Swift 命名规范

## 常见问题

### 1. 后端服务无法启动

**问题**: 运行 `python app.py` 报错

**解决方案**:
- 检查是否已安装 Python 3.8+
- 检查是否已安装所有依赖：`pip install -r requirements.txt`
- 检查端口 5000 是否被占用：`lsof -i :5000`

### 2. iOS 应用无法连接后端

**问题**: 登录时提示网络错误

**解决方案**:
- 确认后端服务已启动
- 检查 `Constants.swift` 中的 `baseURL` 是否正确
- 如果在真机上运行，确保手机和电脑在同一局域网
- 检查防火墙设置

### 3. WebSocket 连接失败

**问题**: 无法接收实时消息

**解决方案**:
- 检查后端 WebSocket 是否正常运行
- 查看 Xcode 控制台日志
- 确认 `wsURL` 配置正确

### 4. 数据库文件不存在

**问题**: DBeaver 无法找到数据库文件

**解决方案**:
- 先运行后端服务或执行 `python init_db.py`
- 数据库文件会自动创建在 `SKChatSwiftBackend/chat.db`

## 参考项目

本项目参考了 SKConstructionSite 项目的聊天功能实现，包括：
- 群聊列表展示
- 聊天消息展示
- 创建群聊流程
- 消息类型定义
- 未读消息统计

## 贡献指南

欢迎提交 Issue 和 Pull Request！

## 许可证

MIT License

## 联系方式

如有问题，请提交 Issue。

---

**最后更新时间**: 2024-01-17
