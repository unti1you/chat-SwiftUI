# DBeaver 数据库连接配置指南

## 数据库信息

- **数据库类型**: SQLite
- **数据库文件**: `chat.db`
- **文件路径**: `/Users/wangwei/Desktop/k3-work/chat/SKChatSwift/SKChatSwiftBackend/chat.db`

## DBeaver 连接步骤

### 1. 打开 DBeaver

启动 DBeaver 应用程序

### 2. 创建新连接

1. 点击菜单栏 `数据库` -> `新建数据库连接`
2. 或点击工具栏的 `新建数据库连接` 图标

### 3. 选择数据库类型

1. 在连接类型列表中选择 `SQLite`
2. 点击 `下一步`

### 4. 配置连接参数

- **数据库文件**: 点击 `浏览` 按钮，选择以下路径：
  ```
  /Users/wangwei/Desktop/k3-work/chat/SKChatSwift/SKChatSwiftBackend/chat.db
  ```
- **用户名**: 留空（SQLite 不需要）
- **密码**: 留空（SQLite 不需要）

### 5. 测试连接

1. 点击 `测试连接` 按钮
2. 如果提示下载驱动，请点击 `下载` 自动下载 SQLite 驱动
3. 测试成功后点击 `完成`

### 6. 浏览数据库

连接成功后，您可以：

1. 展开数据库连接查看所有表
2. 双击表名查看表数据
3. 使用 SQL 编辑器执行查询

## 数据库表结构

### users 表（用户表）
| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER | 主键 |
| username | VARCHAR(80) | 用户名 |
| password | VARCHAR(120) | 密码（MD5加密） |
| nickname | VARCHAR(80) | 昵称 |
| avatar | VARCHAR(255) | 头像URL |
| phone | VARCHAR(20) | 手机号 |
| email | VARCHAR(120) | 邮箱 |
| is_real_name | INTEGER | 是否实名认证 |
| create_time | DATETIME | 创建时间 |
| update_time | DATETIME | 更新时间 |

### groups 表（群聊表）
| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER | 主键 |
| group_name | VARCHAR(100) | 群名称 |
| group_type | INTEGER | 群类型 1-自建群 2-项目群 |
| brief_introduction | TEXT | 群简介 |
| group_rule | TEXT | 群规则 |
| group_rule_setting | INTEGER | 是否开启群规则 |
| creator_id | INTEGER | 创建者ID |
| avatar | VARCHAR(255) | 群头像 |
| is_del | INTEGER | 是否删除 |
| create_time | DATETIME | 创建时间 |
| update_time | DATETIME | 更新时间 |

### group_members 表（群成员表）
| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER | 主键 |
| group_id | INTEGER | 群ID |
| user_id | INTEGER | 用户ID |
| role | INTEGER | 角色 0-普通成员 1-管理员 2-群主 |
| is_remove | INTEGER | 是否被移除 |
| join_time | DATETIME | 加入时间 |

### messages 表（消息表）
| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER | 主键 |
| record_id | INTEGER | 消息记录ID |
| group_id | INTEGER | 群ID |
| user_id | INTEGER | 发送者ID |
| message_type | INTEGER | 消息类型 |
| content_type | INTEGER | 内容类型 1-文本 2-图片 3-文件 4-视频 |
| message | TEXT | 消息内容 |
| file_src | TEXT | 文件URL |
| img_width | INTEGER | 图片宽度 |
| img_height | INTEGER | 图片高度 |
| original_id | INTEGER | 原消息ID |
| to_who | VARCHAR(255) | @的人 |
| private_user_id | INTEGER | 私聊用户ID |
| disable_comment | INTEGER | 是否关闭评论 |
| can_delete | INTEGER | 是否可删除 |
| create_time | DATETIME | 创建时间 |
| create_timestamp | BIGINT | 创建时间戳 |

### message_replies 表（消息回复表）
| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER | 主键 |
| message_id | INTEGER | 消息ID |
| user_id | INTEGER | 回复者ID |
| message | TEXT | 回复内容 |
| file_url | VARCHAR(255) | 附件URL |
| create_time | DATETIME | 创建时间 |

### unread_messages 表（未读消息表）
| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER | 主键 |
| group_id | INTEGER | 群ID |
| user_id | INTEGER | 用户ID |
| message_id | INTEGER | 消息ID |
| create_time | DATETIME | 创建时间 |

### system_notices 表（系统通知表）
| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER | 主键 |
| user_id | INTEGER | 用户ID |
| notice_type | INTEGER | 通知类型 |
| title | VARCHAR(200) | 通知标题 |
| content | TEXT | 通知内容 |
| group_id | INTEGER | 群ID |
| is_read | INTEGER | 是否已读 |
| create_time | DATETIME | 创建时间 |

## 常用 SQL 查询

### 查询所有用户
```sql
SELECT * FROM users;
```

### 查询所有群聊
```sql
SELECT * FROM groups WHERE is_del = 0;
```

### 查询群成员
```sql
SELECT gm.*, u.username, u.nickname 
FROM group_members gm
JOIN users u ON gm.user_id = u.id
WHERE gm.group_id = 1 AND gm.is_remove = 0;
```

### 查询群消息
```sql
SELECT m.*, u.username, u.nickname 
FROM messages m
JOIN users u ON m.user_id = u.id
WHERE m.group_id = 1
ORDER BY m.create_time DESC
LIMIT 50;
```

### 查询未读消息数
```sql
SELECT group_id, COUNT(*) as unread_count
FROM unread_messages
WHERE user_id = 1
GROUP BY group_id;
```

## 注意事项

1. 首次运行后端服务时会自动创建数据库和表
2. 数据库文件会在 `SKChatSwiftBackend` 目录下生成
3. 如果数据库文件不存在，请先运行后端服务或执行 `python init_db.py`
4. 修改数据库结构后，建议删除 `chat.db` 文件并重新初始化
