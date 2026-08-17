from flask_sqlalchemy import SQLAlchemy
from datetime import datetime
import json

db = SQLAlchemy()


class User(db.Model):
    """用户表"""
    __tablename__ = 'users'

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    username = db.Column(db.String(80), unique=True,
                         nullable=False, comment='用户名')
    password = db.Column(db.String(120), nullable=False, comment='密码')
    nickname = db.Column(db.String(80), comment='昵称')
    avatar = db.Column(db.String(255), default='', comment='头像')
    phone = db.Column(db.String(20), comment='手机号')
    email = db.Column(db.String(120), comment='邮箱')
    is_real_name = db.Column(db.Integer, default=0,
                             comment='是否实名认证 0-未认证 1-已认证')
    create_time = db.Column(db.DateTime, default=datetime.now, comment='创建时间')
    update_time = db.Column(db.DateTime, default=datetime.now,
                            onupdate=datetime.now, comment='更新时间')

    def to_dict(self):
        return {
            'id': self.id,
            'username': self.username,
            'nickname': self.nickname or self.username,
            'avatar': self.avatar,
            'phone': self.phone,
            'email': self.email,
            'is_real_name': self.is_real_name,
            'create_time': self.create_time.strftime('%Y-%m-%d %H:%M:%S') if self.create_time else None
        }


class Group(db.Model):
    """群聊表"""
    __tablename__ = 'groups'

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    group_name = db.Column(db.String(100), nullable=False, comment='群名称')
    group_type = db.Column(db.Integer, default=1, comment='群类型 1-自建群 2-项目群')
    brief_introduction = db.Column(db.Text, comment='群简介')
    group_rule = db.Column(db.Text, comment='群规则')
    group_rule_setting = db.Column(
        db.Integer, default=1, comment='是否开启群规则 0-关闭 1-开启')
    creator_id = db.Column(
        db.Integer, db.ForeignKey('users.id'), comment='创建者ID')
    avatar = db.Column(db.String(255), default='', comment='群头像')
    is_del = db.Column(db.Integer, default=0, comment='是否删除 0-未删除 1-已删除 2-已解散')
    create_time = db.Column(db.DateTime, default=datetime.now, comment='创建时间')
    update_time = db.Column(db.DateTime, default=datetime.now,
                            onupdate=datetime.now, comment='更新时间')

    def to_dict(self):
        return {
            'id': self.id,
            'group_name': self.group_name,
            'group_type': self.group_type,
            'brief_introduction': self.brief_introduction,
            'group_rule': self.group_rule,
            'group_rule_setting': self.group_rule_setting,
            'creator_id': self.creator_id,
            'avatar': self.avatar,
            'is_del': self.is_del,
            'create_time': self.create_time.strftime('%Y-%m-%d %H:%M:%S') if self.create_time else None
        }


class GroupMember(db.Model):
    """群成员表"""
    __tablename__ = 'group_members'

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    group_id = db.Column(db.Integer, db.ForeignKey(
        'groups.id'), nullable=False, comment='群ID')
    user_id = db.Column(db.Integer, db.ForeignKey(
        'users.id'), nullable=False, comment='用户ID')
    role = db.Column(db.Integer, default=0, comment='角色 0-普通成员 1-管理员 2-群主')
    is_remove = db.Column(db.Integer, default=0, comment='是否被移除 0-未移除 1-已移除')
    join_time = db.Column(db.DateTime, default=datetime.now, comment='加入时间')

    # 关联
    user = db.relationship('User', backref='group_members')

    def to_dict(self):
        return {
            'id': self.id,
            'group_id': self.group_id,
            'user_id': self.user_id,
            'role': self.role,
            'is_remove': self.is_remove,
            'join_time': self.join_time.strftime('%Y-%m-%d %H:%M:%S') if self.join_time else None,
            'user': self.user.to_dict() if self.user else None
        }


class Message(db.Model):
    """消息表"""
    __tablename__ = 'messages'

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    record_id = db.Column(db.Integer, unique=True, comment='消息记录ID')
    group_id = db.Column(db.Integer, db.ForeignKey(
        'groups.id'), nullable=False, comment='群ID')
    user_id = db.Column(db.Integer, db.ForeignKey(
        'users.id'), nullable=False, comment='发送者ID')
    message_type = db.Column(db.Integer, default=1,
                             comment='消息类型 1-普通消息 2-系统消息 8-@消息 10-私聊 12-评论')
    content_type = db.Column(db.Integer, default=1,
                             comment='内容类型 1-文本 2-图片 3-文件 4-视频')
    message = db.Column(db.Text, comment='消息内容')
    file_src = db.Column(db.Text, comment='文件URL')
    img_width = db.Column(db.Integer, default=0, comment='图片宽度')
    img_height = db.Column(db.Integer, default=0, comment='图片高度')
    original_id = db.Column(db.Integer, default=0, comment='原消息ID')
    to_who = db.Column(db.String(255), default='', comment='@的人，逗号分隔')
    private_user_id = db.Column(db.Integer, default=0, comment='私聊用户ID')
    disable_comment = db.Column(
        db.Integer, default=0, comment='是否关闭评论 0-否 1-是')
    can_delete = db.Column(db.Integer, default=1, comment='是否可删除 0-否 1-是')
    create_time = db.Column(db.DateTime, default=datetime.now, comment='创建时间')
    create_timestamp = db.Column(db.BigInteger, comment='创建时间戳')

    # 关联
    user = db.relationship('User', backref='messages')
    group = db.relationship('Group', backref='messages')

    def to_dict(self):
        return {
            'id': self.id,
            'record_id': self.record_id,
            'group_id': self.group_id,
            'user_id': self.user_id,
            'message_type': self.message_type,
            'content_type': self.content_type,
            'message': self.message,
            'file_src': self.file_src,
            'img_width': self.img_width,
            'img_height': self.img_height,
            'original_id': self.original_id,
            'to_who': self.to_who,
            'private_user_id': self.private_user_id,
            'disable_comment': self.disable_comment,
            'can_delete': self.can_delete,
            'create_time': self.create_time.strftime('%Y-%m-%d %H:%M:%S') if self.create_time else None,
            'create_timestamp': self.create_timestamp,
            'user': self.user.to_dict() if self.user else None
        }


class MessageReply(db.Model):
    """消息回复表"""
    __tablename__ = 'message_replies'

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    message_id = db.Column(db.Integer, db.ForeignKey(
        'messages.id'), nullable=False, comment='消息ID')
    user_id = db.Column(db.Integer, db.ForeignKey(
        'users.id'), nullable=False, comment='回复者ID')
    message = db.Column(db.Text, comment='回复内容')
    file_url = db.Column(db.String(255), default='', comment='附件URL')
    create_time = db.Column(db.DateTime, default=datetime.now, comment='创建时间')

    # 关联
    user = db.relationship('User', backref='message_replies')

    def to_dict(self):
        return {
            'id': self.id,
            'message_id': self.message_id,
            'user_id': self.user_id,
            'message': self.message,
            'file_url': self.file_url,
            'create_time': self.create_time.strftime('%Y-%m-%d %H:%M:%S') if self.create_time else None,
            'user': self.user.to_dict() if self.user else None
        }


class UnreadMessage(db.Model):
    """未读消息表"""
    __tablename__ = 'unread_messages'

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    group_id = db.Column(db.Integer, db.ForeignKey(
        'groups.id'), nullable=False, comment='群ID')
    user_id = db.Column(db.Integer, db.ForeignKey(
        'users.id'), nullable=False, comment='用户ID')
    message_id = db.Column(db.Integer, db.ForeignKey(
        'messages.id'), nullable=False, comment='消息ID')
    create_time = db.Column(db.DateTime, default=datetime.now, comment='创建时间')

    def to_dict(self):
        return {
            'id': self.id,
            'group_id': self.group_id,
            'user_id': self.user_id,
            'message_id': self.message_id,
            'create_time': self.create_time.strftime('%Y-%m-%d %H:%M:%S') if self.create_time else None
        }


class SystemNotice(db.Model):
    """系统通知表"""
    __tablename__ = 'system_notices'

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    user_id = db.Column(db.Integer, db.ForeignKey(
        'users.id'), nullable=False, comment='用户ID')
    notice_type = db.Column(db.Integer, default=1,
                            comment='通知类型 1-群聊通知 2-系统通知')
    title = db.Column(db.String(200), comment='通知标题')
    content = db.Column(db.Text, comment='通知内容')
    group_id = db.Column(db.Integer, default=0, comment='群ID')
    is_read = db.Column(db.Integer, default=0, comment='是否已读 0-未读 1-已读')
    create_time = db.Column(db.DateTime, default=datetime.now, comment='创建时间')

    def to_dict(self):
        return {
            'id': self.id,
            'user_id': self.user_id,
            'notice_type': self.notice_type,
            'title': self.title,
            'content': self.content,
            'group_id': self.group_id,
            'is_read': self.is_read,
            'create_time': self.create_time.strftime('%Y-%m-%d %H:%M:%S') if self.create_time else None
        }
