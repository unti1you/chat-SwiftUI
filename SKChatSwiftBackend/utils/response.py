from functools import wraps
from flask import jsonify


def success_response(data=None, message='success', code=200):
    """成功响应"""
    return jsonify({
        'code': code,
        'message': message,
        'data': data
    })


def error_response(message='error', code=400, data=None):
    """错误响应"""
    return jsonify({
        'code': code,
        'message': message,
        'data': data
    })


def token_required(f):
    """Token验证装饰器（简化版，实际项目应使用JWT）"""
    @wraps(f)
    def decorated(*args, **kwargs):
        # 简化处理，实际应从header获取token并验证
        return f(*args, **kwargs)
    return decorated
