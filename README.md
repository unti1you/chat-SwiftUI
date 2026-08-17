# SKChatSwift

一个基于 SwiftUI + Flask 的即时通讯应用，支持群聊、私聊、图片、文件等功能。

## 功能特性

- ✅ 用户登录/登出
- ✅ 群聊列表（实时更新未读数和最新消息）
- ✅ 创建/删除群聊
- ✅ 群聊消息（文本、图片、文件）
- ✅ 私聊功能
- ✅ @提醒功能
- ✅ 多图发送（最多9张，九宫格显示）
- ✅ 图片缓存和压缩
- ✅ WebSocket 实时消息推送
- ✅ 消息已读/未读状态
- ✅ 群成员管理

## 技术栈

### iOS 前端
- **框架**: SwiftUI
- **架构**: MVVM
- **网络**: URLSession
- **实时通信**: WebSocket (Socket.IO 协议)
- **图片选择**: PHPickerViewController
- **图片缓存**: NSCache
- **响应式**: Combine

### Python 后端
- **框架**: Flask 3.0
- **数据库**: SQLite + SQLAlchemy
- **实时通信**: Flask-SocketIO
- **跨域**: Flask-CORS
- **文件上传**: Werkzeug

## 项目结构

```
SKChatSwift/
├── SKChatSwift/                 # iOS 前端
│   ├── Models/                  # 数据模型
│   ├── Views/                   # 视图
│   │   ├── Auth/               # 登录
│   │   ├── GroupList/          # 群聊列表
│   │   ├── Chat/               # 聊天界面
│   │   └── CreateGroup/        # 创建群聊
│   ├── ViewModels/             # 视图模型
│   ├── Services/               # 服务层
│   │   ├── APIService.swift    # HTTP API
│   │   ├── WebSocketService.swift  # WebSocket
│   │   └── UserService.swift   # 用户服务
│   ├── Utils/                  # 工具类
│   └── Constants/              # 常量配置
│
└── SKChatSwiftBackend/         # Python 后端
    ├── models/                 # 数据库模型
    ├── routes/                 # API 路由
    │   ├── user.py            # 用户接口
    │   ├── group.py           # 群聊接口
    │   ├── message.py         # 消息接口
    │   └── upload.py          # 文件上传
    ├── websocket/             # WebSocket
    ├── utils/                 # 工具函数
    └── app.py                 # 应用入口
```

## 快速开始

### 后端启动

```bash
cd SKChatSwiftBackend

# 创建虚拟环境
python3 -m venv venv
source venv/bin/activate

# 安装依赖
pip install -r requirements.txt

# 启动服务（端口 5001）
python app.py
```

### iOS 前端

1. 使用 Xcode 打开 `SKChatSwift.xcodeproj`
2. 选择目标设备或模拟器
3. 点击运行（Cmd + R）

### 测试账号

- 用户名: `admin`，密码: `123456`
- 用户名: `user1`，密码: `123456`
- 用户名: `user2`，密码: `123456`

## API 文档

### 用户接口
- `POST /api/user/login` - 用户登录
- `GET /api/user/list` - 获取用户列表

### 群聊接口
- `GET /api/group/list` - 获取群聊列表
- `POST /api/group/create` - 创建群聊
- `POST /api/group/delete` - 删除群聊
- `GET /api/group/members` - 获取群成员

### 消息接口
- `POST /api/message/send` - 发送消息
- `GET /api/message/history` - 获取历史消息
- `POST /api/message/mark_read` - 标记已读

### 文件上传
- `POST /api/upload/image` - 上传图片
- `POST /api/upload/file` - 上传文件
- `GET /uploads/<path>` - 访问上传的文件

## WebSocket 事件

### 客户端发送
- `join` - 加入群组
- `leave` - 离开群组
- `send_message` - 发送消息
- `typing` - 正在输入

### 服务端推送
- `connected` - 连接成功
- `joined` - 加入成功
- `new_message` - 新消息
- `user_typing` - 用户正在输入

## 核心功能说明

### 1. 实时消息
- 使用 Socket.IO 协议进行 WebSocket 通信
- 支持心跳机制保持连接
- 自动重连机制

### 2. 图片发送
- 支持多图选择（最多9张）
- 自动压缩（最大1MB）
- 九宫格显示（1张大图、2/4张2列、3/5-9张3列）
- 图片缓存机制

### 3. 未读消息
- 实时更新未读数
- 进入聊天自动标记已读
- 群聊列表实时刷新

### 4. @提醒
- 输入 @ 自动弹出成员列表
- 支持多选
- 高亮显示被@的消息

## 开发规范

### Swift 代码规范
- 使用 SwiftUI 声明式语法
- 遵循 MVVM 架构模式
- 使用 Combine 处理响应式编程
- 避免与系统组件命名冲突

### Python 代码规范
- 使用蓝图组织路由
- 统一的响应格式
- 完善的错误处理
- 数据库事务管理

## 注意事项

1. **端口配置**: 后端使用 5001 端口（避免 macOS AirPlay 占用 5000）
2. **Debug 模式**: 生产环境请禁用 Flask debug 模式
3. **文件上传**: 默认最大 50MB，可在配置中修改
4. **数据库**: 首次启动自动创建 SQLite 数据库和测试数据

## 常见问题

### Q: WebSocket 连接失败？
A: 检查后端服务是否启动，端口是否正确，防火墙是否允许连接。

### Q: 图片上传失败？
A: 检查 uploads 目录是否存在，文件大小是否超过限制，文件类型是否支持。

### Q: 未读数不更新？
A: 确保 WebSocket 连接正常，检查是否加入了正确的房间。

## 贡献

欢迎提交 Issue 和 Pull Request！

## 许可证

MIT License

## 作者

unti1you

## 更新日志

### v1.0.0 (2026-08-17)
- ✨ 初始版本发布
- ✅ 实现基础聊天功能
- ✅ 支持图片和文件发送
- ✅ WebSocket 实时通信
- ✅ 群聊和私聊功能
