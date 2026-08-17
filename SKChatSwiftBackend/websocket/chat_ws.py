from flask_socketio import SocketIO, emit, join_room, leave_room
from flask import request

socketio = SocketIO()

# 存储在线用户 {user_id: sid}
online_users = {}
# 存储群组连接 {group_id: [user_ids]}
group_connections = {}


def init_socketio(app):
    """初始化SocketIO"""
    socketio.init_app(app, cors_allowed_origins="*", async_mode='threading')
    return socketio


@socketio.on('connect')
def handle_connect():
    """客户端连接"""
    print(f'Client connected: {request.sid}')
    emit('connected', {'message': 'Connected successfully'})


@socketio.on('disconnect')
def handle_disconnect():
    """客户端断开连接"""
    print(f'Client disconnected: {request.sid}')

    # 从在线用户中移除
    user_id = None
    for uid, sid in online_users.items():
        if sid == request.sid:
            user_id = uid
            break

    if user_id:
        del online_users[user_id]

        # 从群组连接中移除
        for group_id, user_ids in group_connections.items():
            if user_id in user_ids:
                user_ids.remove(user_id)


@socketio.on('join')
def handle_join(data):
    """加入群组"""
    user_id = data.get('user_id')
    group_id = data.get('group_id')

    if not user_id:
        emit('error', {'message': '参数不完整'})
        return

    # 记录用户ID和sid的映射
    online_users[user_id] = request.sid

    # 如果group_id为0，表示监听所有群组（用于群聊列表）
    if group_id == 0:
        # 加入一个特殊的全局房间
        room = f'user_{user_id}'
        join_room(room)
        print(f'User {user_id} joined global room for all groups')
        emit('joined', {'message': 'Joined global room', 'group_id': 0})
        return

    # 加入指定群组房间
    room = f'group_{group_id}'
    join_room(room)

    # 记录群组连接
    if group_id not in group_connections:
        group_connections[group_id] = []
    if user_id not in group_connections[group_id]:
        group_connections[group_id].append(user_id)

    print(f'User {user_id} joined group {group_id}')
    emit('joined', {'message': f'Joined group {group_id}',
         'group_id': group_id})


@socketio.on('leave')
def handle_leave(data):
    """离开群组"""
    user_id = data.get('user_id')
    group_id = data.get('group_id')

    if not user_id or not group_id:
        emit('error', {'message': '参数不完整'})
        return

    # 离开房间
    room = f'group_{group_id}'
    leave_room(room)

    # 从群组连接中移除
    if group_id in group_connections and user_id in group_connections[group_id]:
        group_connections[group_id].remove(user_id)

    print(f'User {user_id} left group {group_id}')
    emit('left', {'message': f'Left group {group_id}', 'group_id': group_id})


@socketio.on('send_message')
def handle_send_message(data):
    """发送消息"""
    group_id = data.get('group_id')
    user_id = data.get('user_id')
    message = data.get('message')

    if not group_id or not user_id:
        emit('error', {'message': '参数不完整'})
        return

    # 广播消息到群组
    room = f'group_{group_id}'
    emit('new_message', data, room=room, include_self=False)

    print(f'Message sent to group {group_id} by user {user_id}')


@socketio.on('typing')
def handle_typing(data):
    """正在输入"""
    group_id = data.get('group_id')
    user_id = data.get('user_id')
    is_typing = data.get('is_typing', False)

    if not group_id or not user_id:
        return

    # 广播正在输入状态
    room = f'group_{group_id}'
    emit('user_typing', {
        'user_id': user_id,
        'is_typing': is_typing
    }, room=room, include_self=False)


def broadcast_message(group_id, message_data):
    """广播消息到群组（供外部调用）"""
    # 发送到群组房间
    room = f'group_{group_id}'
    socketio.emit('new_message', message_data, room=room)

    # 同时发送到群组所有成员的个人房间（用于群聊列表实时更新）
    from models import GroupMember
    members = GroupMember.query.filter_by(group_id=group_id, is_remove=0).all()
    for member in members:
        user_room = f'user_{member.user_id}'
        socketio.emit('new_message', message_data, room=user_room)

    print(f'消息已广播到群组 {group_id} 及其所有成员')


def send_notification(user_id, notification_data):
    """发送通知给特定用户"""
    if user_id in online_users:
        sid = online_users[user_id]
        socketio.emit('notification', notification_data, room=sid)
