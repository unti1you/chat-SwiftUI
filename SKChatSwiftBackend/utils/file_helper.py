import os
import time
from werkzeug.utils import secure_filename
from config import Config


def allowed_file(filename):
    """检查文件扩展名是否允许"""
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in Config.ALLOWED_EXTENSIONS


def save_upload_file(file, subfolder=''):
    """保存上传文件"""
    if not file or file.filename == '':
        return None, '文件为空'

    if not allowed_file(file.filename):
        return None, '不支持的文件类型'

    # 生成唯一文件名
    timestamp = int(time.time() * 1000)
    filename = secure_filename(file.filename)
    ext = filename.rsplit('.', 1)[1].lower() if '.' in filename else ''
    new_filename = f"{timestamp}_{filename}"

    # 创建目录
    upload_dir = Config.UPLOAD_FOLDER
    if subfolder:
        upload_dir = os.path.join(upload_dir, subfolder)
    os.makedirs(upload_dir, exist_ok=True)

    # 保存文件
    file_path = os.path.join(upload_dir, new_filename)
    file.save(file_path)

    # 返回相对路径
    relative_path = f"/uploads/{subfolder}/{new_filename}" if subfolder else f"/uploads/{new_filename}"
    return relative_path, None


def get_file_url(file_path):
    """获取文件完整URL"""
    if not file_path:
        return ''
    if file_path.startswith('http'):
        return file_path
    from config import Config
    return f"http://localhost:{Config.PORT}{file_path}"
