from flask import Flask, send_from_directory
from flask_cors import CORS
from config import Config
from models import db
from websocket.chat_ws import init_socketio
import os


def create_app():
    """创建Flask应用"""
    app = Flask(__name__)
    app.config.from_object(Config)

    # 初始化扩展
    CORS(app)
    db.init_app(app)

    # 注册蓝图
    from routes.user import user_bp
    from routes.group import group_bp
    from routes.message import message_bp
    from routes.upload import upload_bp

    app.register_blueprint(user_bp)
    app.register_blueprint(group_bp)
    app.register_blueprint(message_bp)
    app.register_blueprint(upload_bp)

    # 初始化WebSocket
    socketio = init_socketio(app)

    # 创建上传目录
    os.makedirs(Config.UPLOAD_FOLDER, exist_ok=True)

    # 静态文件服务 - 提供上传文件访问
    @app.route('/uploads/<path:filename>')
    def serve_uploads(filename):
        """提供上传文件的访问"""
        return send_from_directory(Config.UPLOAD_FOLDER, filename)

    # 创建数据库表
    with app.app_context():
        db.create_all()

        # 初始化测试数据
        init_test_data()

    return app, socketio


def init_test_data():
    """初始化测试数据"""
    from models import User, Group, GroupMember
    import hashlib

    # 检查是否已有数据
    if User.query.first():
        return

    # 创建测试用户
    users = [
        User(username='admin', password=hashlib.md5(
            '123456'.encode()).hexdigest(), nickname='管理员', is_real_name=1),
        User(username='user1', password=hashlib.md5(
            '123456'.encode()).hexdigest(), nickname='用户1', is_real_name=1),
        User(username='user2', password=hashlib.md5(
            '123456'.encode()).hexdigest(), nickname='用户2', is_real_name=1),
        User(username='user3', password=hashlib.md5(
            '123456'.encode()).hexdigest(), nickname='用户3', is_real_name=0),
    ]

    for user in users:
        db.session.add(user)

    db.session.flush()

    # 创建测试群聊
    groups = [
        Group(group_name='技术交流群', brief_introduction='讨论技术问题',
              creator_id=1, group_type=1),
        Group(group_name='项目讨论群', brief_introduction='项目相关讨论',
              creator_id=1, group_type=2),
        Group(group_name='闲聊群', brief_introduction='随便聊聊',
              creator_id=2, group_type=1),
    ]

    for group in groups:
        db.session.add(group)

    db.session.flush()

    # 添加群成员
    members = [
        GroupMember(group_id=1, user_id=1, role=2),  # 群主
        GroupMember(group_id=1, user_id=2, role=0),
        GroupMember(group_id=1, user_id=3, role=0),
        GroupMember(group_id=2, user_id=1, role=2),
        GroupMember(group_id=2, user_id=2, role=1),  # 管理员
        GroupMember(group_id=3, user_id=2, role=2),
        GroupMember(group_id=3, user_id=3, role=0),
        GroupMember(group_id=3, user_id=4, role=0),
    ]

    for member in members:
        db.session.add(member)

    db.session.commit()
    print('测试数据初始化完成')


if __name__ == '__main__':
    app, socketio = create_app()
    socketio.run(app, host=Config.HOST, port=Config.PORT, debug=Config.DEBUG)
