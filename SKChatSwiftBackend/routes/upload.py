from flask import Blueprint, request, send_from_directory
from utils.response import success_response, error_response
from utils.file_helper import save_upload_file, get_file_url
from config import Config
import os

upload_bp = Blueprint('upload', __name__, url_prefix='/api/upload')

@upload_bp.route('/image', methods=['POST'])
def upload_image():
    """上传图片"""
    if 'file' not in request.files:
        return error_response('没有文件')
    
    file = request.files['file']
    
    file_path, error = save_upload_file(file, 'images')
    if error:
        return error_response(error)
    
    return success_response({
        'file_path': file_path,
        'file_url': get_file_url(file_path)
    }, '上传成功')


@upload_bp.route('/file', methods=['POST'])
def upload_file():
    """上传文件"""
    if 'file' not in request.files:
        return error_response('没有文件')
    
    file = request.files['file']
    
    file_path, error = save_upload_file(file, 'files')
    if error:
        return error_response(error)
    
    return success_response({
        'file_path': file_path,
        'file_url': get_file_url(file_path),
        'file_name': file.filename
    }, '上传成功')


@upload_bp.route('/avatar', methods=['POST'])
def upload_avatar():
    """上传头像"""
    if 'file' not in request.files:
        return error_response('没有文件')
    
    file = request.files['file']
    
    file_path, error = save_upload_file(file, 'avatars')
    if error:
        return error_response(error)
    
    return success_response({
        'file_path': file_path,
        'file_url': get_file_url(file_path)
    }, '上传成功')


# 静态文件访问
@upload_bp.route('/uploads/<path:filename>')
def serve_upload(filename):
    """提供上传文件访问"""
    return send_from_directory(Config.UPLOAD_FOLDER, filename)
