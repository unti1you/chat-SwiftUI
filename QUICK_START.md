# 快速使用说明

## 一键启动（推荐）

```bash
cd /Users/wangwei/Desktop/k3-work/chat/SKChatSwift
./start.sh
```

这个脚本会自动：
1. ✅ 启动 Python 后端服务（http://localhost:5001）
2. ✅ 打开 Xcode 项目
3. ✅ 显示测试账号信息

## 手动启动

### 1. 启动后端服务

```bash
cd /Users/wangwei/Desktop/k3-work/chat/SKChatSwift/SKChatSwiftBackend
source venv/bin/activate
python app.py
```

看到以下输出表示启动成功：
```
* Running on http://0.0.0.0:5001
```

### 2. 打开 iOS 项目

```bash
cd /Users/wangwei/Desktop/k3-work/chat/SKChatSwift
open SKChatSwift.xcodeproj
```

在 Xcode 中：
1. 选择模拟器（推荐 iPhone 15 Pro）
2. 按 ⌘ + R 运行

## 测试账号

| 用户名 | 密码 |
|--------|------|
| admin  | 123456 |
| user1  | 123456 |
| user2  | 123456 |
| user3  | 123456 |

## 查看数据库

使用 DBeaver 连接 SQLite 数据库：

**数据库文件路径**:
```
/Users/wangwei/Desktop/k3-work/chat/SKChatSwift/SKChatSwiftBackend/chat.db
```

详细步骤请查看：`SKChatSwiftBackend/DBEAVER_GUIDE.md`

## 功能演示

### 1. 登录
- 打开应用，输入测试账号（admin / 123456）
- 点击"登录"按钮

### 2. 查看群聊列表
- 登录成功后进入群聊列表
- 可以看到 3 个测试群聊
- 每个群聊显示：头像、名称、最新消息、未读数

### 3. 创建群聊
- 点击右上角 "+" 按钮
- 输入群名称（必填）
- 输入群简介（可选）
- 开启/关闭群规则
- 点击"创建"按钮

### 4. 发送消息
- 点击任意群聊进入聊天页面
- 在底部输入框输入消息
- 点击发送按钮或按回车发送

### 5. 查看群成员
- 在聊天页面点击右上角成员图标
- 查看群成员列表

### 6. 删除群聊
- 在群聊列表左滑
- 点击"删除"按钮

### 7. 退出登录
- 点击底部"我的"标签
- 点击"退出登录"

## 常见问题

### Q: 后端服务启动失败？
A: 检查端口 5001 是否被占用：
```bash
lsof -i :5001
```

### Q: iOS 应用无法连接后端？
A: 确认后端服务已启动，并检查 `Constants.swift` 中的地址配置

### Q: 真机调试无法连接？
A: 修改 `Constants.swift` 中的 `baseURL` 为电脑局域网 IP

### Q: 数据库文件不存在？
A: 先运行后端服务，数据库会自动创建

## 项目文档

- 📖 [完整开发指南](GUIDE.md)
- 📊 [项目完成总结](PROJECT_SUMMARY.md)
- 🗄️ [DBeaver 连接指南](SKChatSwiftBackend/DBEAVER_GUIDE.md)
- 🔧 [后端 API 文档](SKChatSwiftBackend/README.md)

## 技术支持

如有问题，请查看项目文档或提交 Issue。

---

**享受使用 SKChatSwift！** 🎉
