#!/usr/bin/env python3
"""
数据库初始化脚本
用于创建数据库表和初始数据
"""

from app import create_app
from models import db

def init_database():
    """初始化数据库"""
    app, _ = create_app()
    
    with app.app_context():
        # 删除所有表
        db.drop_all()
        print('已删除所有表')
        
        # 创建所有表
        db.create_all()
        print('已创建所有表')
        
        # 初始化测试数据
        from app import init_test_data
        init_test_data()
        
        print('数据库初始化完成！')

if __name__ == '__main__':
    init_database()
