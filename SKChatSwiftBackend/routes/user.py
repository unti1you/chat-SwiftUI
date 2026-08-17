from flask import Blueprint, request
from models import db, User
from utils.response import success_response, error_response
import hashlib

user_bp = Blueprint('user', __name__, url_prefix='/api/user')

@user_bp.route('/register', methods=['POST'])
def register():
    """用户注册"""
    data = request.get_json()
    
    username = data.get('username', '').strip()
    password = data.get('password', '').strip()
    nickname = data.get('nickname', '').strip()
    phone = data.get('phone', '').strip()
    email = data.get('email', '').strip()
    
    if not username or not password:
        return error_response('用户名和密码不能为空')
    
    # 检查用户名是否已存在
    existing_user = User.query.filter_by(username=username).first()
    if existing_user:
        return error_response('用户名已存在')
    
    # 创建新用户
    user = User(
        username=username,
        password=hashlib.md5(password.encode()).hexdigest(),
        nickname=nickname or username,
        phone=phone,
        email=email
    )
    
    try:
        db.session.add(user)
        db.session.commit()
        return success_response(user.to_dict(), '注册成功')
    except Exception as e:
        db.session.rollback()
        return error_response(f'注册失败: {str(e)}')


@user_bp.route('/login', methods=['POST'])
def login():
    """用户登录"""
    data = request.get_json()
    
    username = data.get('username', '').strip()
    password = data.get('password', '').strip()
    
    if not username or not password:
        return error_response('用户名和密码不能为空')
    
    # 查询用户
    user = User.query.filter_by(username=username).first()
    if not user:
        return error_response('用户不存在')
    
    # 验证密码
    if user.password != hashlib.md5(password.encode()).hexdigest():
        return error_response('密码错误')
    
    return success_response(user.to_dict(), '登录成功')


@user_bp.route('/info', methods=['GET'])
def get_user_info():
    """获取用户信息"""
    user_id = request.args.get('user_id', type=int)
    
    if not user_id:
        return error_response('用户ID不能为空')
    
    user = User.query.get(user_id)
    if not user:
        return error_response('用户不存在')
    
    return success_response(user.to_dict())


@user_bp.route('/update', methods=['POST'])
def update_user():
    """更新用户信息"""
    data = request.get_json()
    
    user_id = data.get('user_id')
    nickname = data.get('nickname')
    avatar = data.get('avatar')
    phone = data.get('phone')
    email = data.get('email')
    
    if not user_id:
        return error_response('用户ID不能为空')
    
    user = User.query.get(user_id)
    if not user:
        return error_response('用户不存在')
    
    if nickname:
        user.nickname = nickname
    if avatar:
        user.avatar = avatar
    if phone:
        user.phone = phone
    if email:
        user.email = email
    
    try:
        db.session.commit()
        return success_response(user.to_dict(), '更新成功')
    except Exception as e:
        db.session.rollback()
        return error_response(f'更新失败: {str(e)}')


@user_bp.route('/list', methods=['GET'])
def get_user_list():
    """获取用户列表"""
    users = User.query.all()
    return success_response([user.to_dict() for user in users])
