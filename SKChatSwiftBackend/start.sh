#!/bin/bash

# SKChatSwift Backend 启动脚本

echo "==================================="
echo "SKChatSwift Backend 启动脚本"
echo "==================================="

# 检查 Python 是否安装
if ! command -v python3 &> /dev/null; then
    echo "错误: 未找到 Python3，请先安装 Python3"
    exit 1
fi

echo "Python 版本:"
python3 --version

# 检查 pip 是否安装
if ! command -v pip3 &> /dev/null; then
    echo "错误: 未找到 pip3，请先安装 pip3"
    exit 1
fi

# 进入后端目录
cd "$(dirname "$0")"

echo ""
echo "==================================="
echo "检查依赖..."
echo "==================================="

# 检查是否已安装依赖
if [ ! -d "venv" ]; then
    echo "创建虚拟环境..."
    python3 -m venv venv
fi

# 激活虚拟环境
source venv/bin/activate

# 安装依赖
echo "安装依赖..."
pip install -r requirements.txt

echo ""
echo "==================================="
echo "初始化数据库..."
echo "==================================="

# 初始化数据库
if [ ! -f "chat.db" ]; then
    echo "首次运行，初始化数据库..."
    python init_db.py
else
    echo "数据库已存在，跳过初始化"
fi

echo ""
echo "==================================="
echo "启动服务..."
echo "==================================="
echo "服务地址: http://localhost:5000"
echo "WebSocket: ws://localhost:5000"
echo "数据库文件: $(pwd)/chat.db"
echo ""
echo "按 Ctrl+C 停止服务"
echo "==================================="
echo ""

# 启动服务
python app.py
