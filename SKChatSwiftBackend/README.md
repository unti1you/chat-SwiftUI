# SKChatSwift Backend

Python Flask + SQLite 聊天后台服务

## 功能特性

- 用户管理（注册、登录）
- 群聊管理（创建、删除、列表）
- 消息管理（发送、接收、历史记录）
- WebSocket 实时消息推送
- 文件上传（图片、文件）
- 未读消息统计

## 安装依赖

```bash
pip install -r requirements.txt
```

## 运行服务

```bash
python app.py
```

服务将在 http://localhost:5000 启动

## 数据库

使用 SQLite 本地数据库，数据库文件：`chat.db`

可以使用 DBeaver 连接查看数据库：
- 数据库类型：SQLite
- 数据库文件路径：`/Users/wangwei/Desktop/k3-work/chat/SKChatSwift/SKChatSwiftBackend/chat.db`

## API 文档

### 用户接口

- POST /api/user/register - 用户注册
- POST /api/user/login - 用户登录
- GET /api/user/info - 获取用户信息

### 群聊接口

- POST /api/group/create - 创建群聊
- POST /api/group/delete - 删除群聊
- GET /api/group/list - 获取群聊列表
- GET /api/group/members - 获取群成员

### 消息接口

- POST /api/message/send - 发送消息
- GET /api/message/history - 获取历史消息
- POST /api/message/delete - 删除消息
- POST /api/message/read - 标记已读

### WebSocket

- WS /ws/chat/<group_id> - 聊天WebSocket连接

## 项目结构

```
SKChatSwiftBackend/
├── app.py              # 主应用入口
├── config.py           # 配置文件
├── models.py           # 数据库模型
├── routes/             # 路由
│   ├── __init__.py
│   ├── user.py         # 用户路由
│   ├── group.py        # 群聊路由
│   └── message.py      # 消息路由
├── websocket/          # WebSocket
│   ├── __init__.py
│   └── chat_ws.py      # 聊天WebSocket
├── utils/              # 工具类
│   ├── __init__.py
│   ├── db.py           # 数据库工具
│   └── response.py     # 响应工具
└── uploads/            # 上传文件目录
```
