import os


class Config:
    # 基础配置
    SECRET_KEY = os.environ.get(
        'SECRET_KEY') or 'sk-chat-swift-secret-key-2024'
    DEBUG = False  # 禁用 debug 模式避免重载问题

    # 数据库配置
    BASE_DIR = os.path.abspath(os.path.dirname(__file__))
    SQLALCHEMY_DATABASE_URI = f'sqlite:///{os.path.join(BASE_DIR, "chat.db")}'
    SQLALCHEMY_TRACK_MODIFICATIONS = False

    # 上传文件配置
    UPLOAD_FOLDER = os.path.join(BASE_DIR, 'uploads')
    MAX_CONTENT_LENGTH = 50 * 1024 * 1024  # 50MB
    ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif', 'pdf',
                          'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt'}

    # 服务器配置
    HOST = '0.0.0.0'
    PORT = 5001  # 避免与 AirPlay 冲突
