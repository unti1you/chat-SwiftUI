from flask import Blueprint, request
from models import db, Group, GroupMember, User, Message, UnreadMessage
from utils.response import success_response, error_response
from datetime import datetime

group_bp = Blueprint('group', __name__, url_prefix='/api/group')


@group_bp.route('/create', methods=['POST'])
def create_group():
    """创建群聊"""
    data = request.get_json()

    group_name = data.get('group_name', '').strip()
    brief_introduction = data.get('brief_introduction', '').strip()
    group_rule = data.get('group_rule', '').strip()
    group_rule_setting = data.get('group_rule_setting', 1)
    user_id = data.get('user_id')

    if not group_name:
        return error_response('群名称不能为空')

    if not user_id:
        return error_response('用户ID不能为空')

    # 创建群聊
    group = Group(
        group_name=group_name,
        brief_introduction=brief_introduction,
        group_rule=group_rule,
        group_rule_setting=group_rule_setting,
        creator_id=user_id
    )

    try:
        db.session.add(group)
        db.session.flush()

        # 添加创建者为群主
        member = GroupMember(
            group_id=group.id,
            user_id=user_id,
            role=2  # 群主
        )
        db.session.add(member)
        db.session.commit()

        return success_response(group.to_dict(), '创建成功')
    except Exception as e:
        db.session.rollback()
        return error_response(f'创建失败: {str(e)}')


@group_bp.route('/delete', methods=['POST'])
def delete_group():
    """删除群聊"""
    data = request.get_json()

    group_id = data.get('group_id')
    user_id = data.get('user_id')

    if not group_id or not user_id:
        return error_response('参数不完整')

    group = Group.query.get(group_id)
    if not group:
        return error_response('群聊不存在')

    # 检查是否是群主
    member = GroupMember.query.filter_by(
        group_id=group_id, user_id=user_id).first()
    if not member or member.role != 2:
        return error_response('只有群主才能删除群聊')

    try:
        group.is_del = 1
        db.session.commit()
        return success_response(None, '删除成功')
    except Exception as e:
        db.session.rollback()
        return error_response(f'删除失败: {str(e)}')


@group_bp.route('/list', methods=['GET'])
def get_group_list():
    """获取群聊列表"""
    try:
        user_id = request.args.get('user_id', type=int)

        if not user_id:
            return error_response('用户ID不能为空')

        # 查询用户所在的群
        members = GroupMember.query.filter_by(
            user_id=user_id, is_remove=0).all()
        group_ids = [m.group_id for m in members]

        if not group_ids:
            return success_response({
                'items': [],
                'total_record': 0,
                'total_unread_count': 0
            })

        groups = Group.query.filter(Group.id.in_(
            group_ids), Group.is_del == 0).all()

        result = []
        for group in groups:
            try:
                group_dict = group.to_dict()

                # 获取最新消息
                latest_message = Message.query.filter_by(
                    group_id=group.id).order_by(Message.create_time.desc()).first()
                if latest_message:
                    group_dict['latest_message'] = latest_message.message or ''
                    group_dict['latest_message_time'] = latest_message.create_time.strftime(
                        '%Y-%m-%d %H:%M:%S') if latest_message.create_time else ''
                    group_dict['latest_message_timestamp'] = latest_message.create_timestamp or 0
                else:
                    group_dict['latest_message'] = ''
                    group_dict['latest_message_time'] = ''
                    group_dict['latest_message_timestamp'] = 0

                # 获取未读消息数
                unread_count = UnreadMessage.query.filter_by(
                    group_id=group.id, user_id=user_id).count()
                group_dict['unread_count'] = unread_count

                # 获取成员数
                member_count = GroupMember.query.filter_by(
                    group_id=group.id, is_remove=0).count()
                group_dict['member_count'] = member_count

                result.append(group_dict)
            except Exception as e:
                print(f'处理群聊 {group.id} 时出错: {str(e)}')
                continue

        # 按最新消息时间排序
        result.sort(key=lambda x: x.get(
            'latest_message_timestamp', 0), reverse=True)

        return success_response({
            'items': result,
            'total_record': len(result),
            'total_unread_count': sum([g.get('unread_count', 0) for g in result])
        })
    except Exception as e:
        print(f'获取群聊列表失败: {str(e)}')
        import traceback
        traceback.print_exc()
        return error_response(f'获取群聊列表失败: {str(e)}')


@group_bp.route('/members', methods=['GET'])
def get_group_members():
    """获取群成员"""
    group_id = request.args.get('group_id', type=int)

    if not group_id:
        return error_response('群ID不能为空')

    members = GroupMember.query.filter_by(group_id=group_id, is_remove=0).all()

    result = []
    for member in members:
        member_dict = member.to_dict()
        result.append(member_dict)

    return success_response(result)


@group_bp.route('/add_member', methods=['POST'])
def add_member():
    """添加群成员"""
    data = request.get_json()

    group_id = data.get('group_id')
    user_id = data.get('user_id')
    member_ids = data.get('member_ids', [])

    if not group_id or not user_id or not member_ids:
        return error_response('参数不完整')

    # 检查是否是群主或管理员
    member = GroupMember.query.filter_by(
        group_id=group_id, user_id=user_id).first()
    if not member or member.role < 1:
        return error_response('没有权限')

    try:
        for member_id in member_ids:
            # 检查是否已在群中
            existing = GroupMember.query.filter_by(
                group_id=group_id, user_id=member_id).first()
            if existing:
                if existing.is_remove == 1:
                    existing.is_remove = 0
            else:
                new_member = GroupMember(
                    group_id=group_id,
                    user_id=member_id,
                    role=0
                )
                db.session.add(new_member)

        db.session.commit()
        return success_response(None, '添加成功')
    except Exception as e:
        db.session.rollback()
        return error_response(f'添加失败: {str(e)}')


@group_bp.route('/remove_member', methods=['POST'])
def remove_member():
    """移除群成员"""
    data = request.get_json()

    group_id = data.get('group_id')
    user_id = data.get('user_id')
    member_id = data.get('member_id')

    if not group_id or not user_id or not member_id:
        return error_response('参数不完整')

    # 检查是否是群主或管理员
    member = GroupMember.query.filter_by(
        group_id=group_id, user_id=user_id).first()
    if not member or member.role < 1:
        return error_response('没有权限')

    try:
        target_member = GroupMember.query.filter_by(
            group_id=group_id, user_id=member_id).first()
        if target_member:
            target_member.is_remove = 1
            db.session.commit()

        return success_response(None, '移除成功')
    except Exception as e:
        db.session.rollback()
        return error_response(f'移除失败: {str(e)}')


@group_bp.route('/info', methods=['GET'])
def get_group_info():
    """获取群信息"""
    group_id = request.args.get('group_id', type=int)

    if not group_id:
        return error_response('群ID不能为空')

    group = Group.query.get(group_id)
    if not group:
        return error_response('群聊不存在')

    group_dict = group.to_dict()

    # 获取成员数
    member_count = GroupMember.query.filter_by(
        group_id=group_id, is_remove=0).count()
    group_dict['member_count'] = member_count

    return success_response(group_dict)
