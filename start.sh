#!/bin/bash

# SKChatSwift 快速启动脚本

echo "==================================="
echo "SKChatSwift 快速启动脚本"
echo "==================================="
echo ""

# 检查是否在正确的目录
if [ ! -d "SKChatSwiftBackend" ]; then
    echo "错误: 请在 SKChatSwift 项目根目录下运行此脚本"
    exit 1
fi

echo "步骤 1: 启动后端服务"
echo "==================================="

# 启动后端服务
cd SKChatSwiftBackend

# 检查 Python 是否安装
if ! command -v python3 &> /dev/null; then
    echo "错误: 未找到 Python3，请先安装 Python3"
    exit 1
fi

# 检查是否已安装依赖
if [ ! -d "venv" ]; then
    echo "创建 Python 虚拟环境..."
    python3 -m venv venv
fi

# 激活虚拟环境
source venv/bin/activate

# 安装依赖
echo "安装 Python 依赖..."
pip install -q -r requirements.txt

# 初始化数据库
if [ ! -f "chat.db" ]; then
    echo "初始化数据库..."
    python init_db.py
fi

# 启动后端服务（后台运行）
echo "启动后端服务..."
python app.py &
BACKEND_PID=$!

echo "后端服务已启动 (PID: $BACKEND_PID)"
echo "服务地址: http://localhost:5000"
echo ""

# 等待后端服务启动
sleep 3

echo "步骤 2: 打开 Xcode 项目"
echo "==================================="

cd ..

# 打开 Xcode 项目
if [ -d "SKChatSwift.xcodeproj" ]; then
    echo "打开 Xcode 项目..."
    open SKChatSwift.xcodeproj
    echo ""
    echo "==================================="
    echo "启动完成！"
    echo "==================================="
    echo ""
    echo "后端服务: http://localhost:5000"
    echo "数据库文件: $(pwd)/SKChatSwiftBackend/chat.db"
    echo ""
    echo "测试账号:"
    echo "  用户名: admin  密码: 123456"
    echo "  用户名: user1  密码: 123456"
    echo ""
    echo "按 Ctrl+C 停止后端服务"
    echo "==================================="
    
    # 等待用户中断
    wait $BACKEND_PID
else
    echo "错误: 未找到 Xcode 项目文件"
    kill $BACKEND_PID
    exit 1
fi
