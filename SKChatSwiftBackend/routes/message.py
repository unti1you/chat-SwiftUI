from flask import Blueprint, request
from models import db, Message, MessageReply, UnreadMessage, GroupMember, User
from utils.response import success_response, error_response
from datetime import datetime
import time

# 导入WebSocket广播函数
from websocket.chat_ws import broadcast_message

message_bp = Blueprint('message', __name__, url_prefix='/api/message')


@message_bp.route('/send', methods=['POST'])
def send_message():
    """发送消息"""
    data = request.get_json()

    group_id = data.get('group_id')
    user_id = data.get('user_id')
    message = data.get('message', '').strip()
    content_type = data.get('content_type', 1)  # 1-文本 2-图片 3-文件 4-视频
    file_src = data.get('file_src', '')
    img_width = data.get('img_width', 0)
    img_height = data.get('img_height', 0)
    to_who = data.get('to_who', '')
    private_user_id = data.get('private_user_id', 0)
    original_id = data.get('original_id', 0)

    if not group_id or not user_id:
        return error_response('参数不完整')

    if not message and not file_src:
        return error_response('消息内容不能为空')

    # 检查用户是否在群中
    member = GroupMember.query.filter_by(
        group_id=group_id, user_id=user_id, is_remove=0).first()
    if not member:
        return error_response('您不在该群中')

    try:
        # 生成record_id
        record_id = int(time.time() * 1000)

        # 创建消息
        msg = Message(
            record_id=record_id,
            group_id=group_id,
            user_id=user_id,
            message=message,
            content_type=content_type,
            file_src=file_src,
            img_width=img_width,
            img_height=img_height,
            to_who=to_who,
            private_user_id=private_user_id,
            original_id=original_id,
            message_type=1 if not to_who else 8,  # 8-@消息
            create_timestamp=int(time.time() * 1000)
        )

        db.session.add(msg)
        db.session.flush()

        # 为群内其他成员添加未读消息
        members = GroupMember.query.filter_by(
            group_id=group_id, is_remove=0).all()
        for m in members:
            if m.user_id != user_id:
                unread = UnreadMessage(
                    group_id=group_id,
                    user_id=m.user_id,
                    message_id=msg.id
                )
                db.session.add(unread)

        db.session.commit()

        # 通过WebSocket广播新消息
        message_dict = msg.to_dict()
        broadcast_message(group_id, message_dict)
        print(f'消息已通过WebSocket广播到群组 {group_id}')

        return success_response(message_dict, '发送成功')
    except Exception as e:
        db.session.rollback()
        return error_response(f'发送失败: {str(e)}')


@message_bp.route('/history', methods=['GET'])
def get_message_history():
    """获取历史消息"""
    group_id = request.args.get('group_id', type=int)
    user_id = request.args.get('user_id', type=int)
    last_time = request.args.get('last_time', '')
    page_size = request.args.get('page_size', 50, type=int)

    if not group_id or not user_id:
        return error_response('参数不完整')

    # 检查用户是否在群中
    member = GroupMember.query.filter_by(
        group_id=group_id, user_id=user_id, is_remove=0).first()
    if not member:
        return error_response('您不在该群中', code=457)

    # 构建查询
    query = Message.query.filter_by(group_id=group_id)

    if last_time:
        try:
            last_timestamp = int(last_time)
            query = query.filter(Message.create_timestamp < last_timestamp)
        except:
            pass

    # 按时间倒序查询
    messages = query.order_by(
        Message.create_time.desc()).limit(page_size).all()

    # 反转列表，使其按时间正序
    messages.reverse()

    result = []
    for msg in messages:
        msg_dict = msg.to_dict()

        # 获取回复
        replies = MessageReply.query.filter_by(message_id=msg.id).order_by(
            MessageReply.create_time.desc()).limit(3).all()
        msg_dict['reply'] = [r.to_dict() for r in replies]
        msg_dict['reply_count'] = MessageReply.query.filter_by(
            message_id=msg.id).count()

        result.append(msg_dict)

    # 获取最早和最晚时间
    last_time_str = ''
    next_time_str = ''
    if messages:
        last_time_str = str(messages[0].create_timestamp)
        next_time_str = str(messages[-1].create_timestamp)

    return success_response({
        'item': result,
        'last_time': last_time_str,
        'next_time': next_time_str,
        'is_del': 0,
        'is_remove': 0
    })


@message_bp.route('/delete', methods=['POST'])
def delete_message():
    """删除消息"""
    data = request.get_json()

    record_id = data.get('record_id')
    user_id = data.get('user_id')

    if not record_id or not user_id:
        return error_response('参数不完整')

    msg = Message.query.filter_by(record_id=record_id).first()
    if not msg:
        return error_response('消息不存在')

    # 检查是否是消息发送者
    if msg.user_id != user_id:
        return error_response('只能删除自己的消息')

    try:
        # 删除相关的未读消息
        UnreadMessage.query.filter_by(message_id=msg.id).delete()

        # 删除回复
        MessageReply.query.filter_by(message_id=msg.id).delete()

        # 删除消息
        db.session.delete(msg)
        db.session.commit()

        return success_response(None, '删除成功')
    except Exception as e:
        db.session.rollback()
        return error_response(f'删除失败: {str(e)}')


@message_bp.route('/read', methods=['POST'])
def mark_message_read():
    """标记消息已读"""
    data = request.get_json()

    group_id = data.get('group_id')
    user_id = data.get('user_id')

    if not group_id or not user_id:
        return error_response('参数不完整')

    try:
        # 删除该用户在该群的未读消息
        UnreadMessage.query.filter_by(
            group_id=group_id, user_id=user_id).delete()
        db.session.commit()

        return success_response(None, '标记成功')
    except Exception as e:
        db.session.rollback()
        return error_response(f'标记失败: {str(e)}')


@message_bp.route('/reply', methods=['POST'])
def reply_message():
    """回复消息"""
    data = request.get_json()

    message_id = data.get('message_id')
    user_id = data.get('user_id')
    message = data.get('message', '').strip()
    file_url = data.get('file_url', '')

    if not message_id or not user_id:
        return error_response('参数不完整')

    if not message and not file_url:
        return error_response('回复内容不能为空')

    # 检查原消息是否存在
    original_msg = Message.query.get(message_id)
    if not original_msg:
        return error_response('原消息不存在')

    # 检查是否关闭评论
    if original_msg.disable_comment == 1:
        return error_response('该消息已关闭评论')

    try:
        reply = MessageReply(
            message_id=message_id,
            user_id=user_id,
            message=message,
            file_url=file_url
        )

        db.session.add(reply)
        db.session.commit()

        return success_response(reply.to_dict(), '回复成功')
    except Exception as e:
        db.session.rollback()
        return error_response(f'回复失败: {str(e)}')


@message_bp.route('/disable_comment', methods=['POST'])
def disable_comment():
    """开启/关闭评论"""
    data = request.get_json()

    record_id = data.get('record_id')
    user_id = data.get('user_id')
    disable_comment = data.get('disable_comment', 0)

    if not record_id or not user_id:
        return error_response('参数不完整')

    msg = Message.query.filter_by(record_id=record_id).first()
    if not msg:
        return error_response('消息不存在')

    # 检查是否是消息发送者
    if msg.user_id != user_id:
        return error_response('只有消息发送者才能操作')

    try:
        msg.disable_comment = disable_comment
        db.session.commit()

        return success_response(None, '操作成功')
    except Exception as e:
        db.session.rollback()
        return error_response(f'操作失败: {str(e)}')


@message_bp.route('/unread_count', methods=['GET'])
def get_unread_count():
    """获取未读消息数"""
    user_id = request.args.get('user_id', type=int)
    group_id = request.args.get('group_id', type=int)

    if not user_id:
        return error_response('用户ID不能为空')

    if group_id:
        count = UnreadMessage.query.filter_by(
            group_id=group_id, user_id=user_id).count()
    else:
        count = UnreadMessage.query.filter_by(user_id=user_id).count()

    return success_response({'count': count})
