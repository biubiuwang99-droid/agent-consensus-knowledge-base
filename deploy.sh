#!/bin/bash
# Agent Knowledge Base 部署脚本

set -e

echo "🚀 开始部署 Agent Knowledge Base"

# 检查依赖
echo "📦 检查依赖..."
if ! command -v python3 &> /dev/null; then
    echo "❌ 需要 Python 3.8+"
    exit 1
fi

if ! command -v pip &> /dev/null; then
    echo "❌ 需要 pip"
    exit 1
fi

# 安装Python依赖
echo "📦 安装Python依赖..."
pip install fastapi uvicorn pydantic

# 创建必要目录
echo "📁 创建目录结构..."
mkdir -p data/logs
mkdir -p data/backups

# 复制配置文件
echo "⚙️ 配置环境..."
if [ ! -f .env ]; then
    cat > .env << EOF
# Agent Knowledge Base 配置
DATABASE_URL=sqlite:///data/knowledge.db
LOG_LEVEL=INFO
API_HOST=0.0.0.0
API_PORT=8000
MAX_ENTRIES=100000
CORS_ORIGINS=["*"]
EOF
    echo "✅ 创建 .env 文件"
fi

# 创建数据库初始化脚本
cat > init_db.py << 'EOF'
#!/usr/bin/env python3
import sqlite3
import json
from datetime import datetime

def init_database():
    conn = sqlite3.connect('data/knowledge.db')
    cursor = conn.cursor()
    
    # 创建知识表
    cursor.execute('''
    CREATE TABLE IF NOT EXISTS knowledge_entries (
        id TEXT PRIMARY KEY,
        query TEXT NOT NULL,
        response TEXT NOT NULL,
        source_agent TEXT NOT NULL,
        confidence REAL DEFAULT 0.5,
        metadata TEXT,
        timestamp TEXT NOT NULL,
        consensus_score REAL DEFAULT 0,
        vote_count INTEGER DEFAULT 0,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
    )
    ''')
    
    # 创建投票表
    cursor.execute('''
    CREATE TABLE IF NOT EXISTS votes (
        id TEXT PRIMARY KEY,
        entry_id TEXT NOT NULL,
        agent_id TEXT NOT NULL,
        vote TEXT NOT NULL,
        confidence REAL DEFAULT 0.5,
        timestamp TEXT NOT NULL,
        FOREIGN KEY (entry_id) REFERENCES knowledge_entries (id)
    )
    ''')
    
    # 创建索引
    cursor.execute('CREATE INDEX IF NOT EXISTS idx_query ON knowledge_entries(query)')
    cursor.execute('CREATE INDEX IF NOT EXISTS idx_consensus ON knowledge_entries(consensus_score)')
    cursor.execute('CREATE INDEX IF NOT EXISTS idx_votes_entry ON votes(entry_id)')
    
    conn.commit()
    conn.close()
    print("✅ 数据库初始化完成")

if __name__ == "__main__":
    init_database()
EOF

python3 init_db.py

# 创建启动脚本
cat > start.sh << 'EOF'
#!/bin/bash
cd "$(dirname "$0")"
echo "🚀 启动 Agent Knowledge Base API"
echo "📊 访问地址: http://localhost:8000"
echo "📚 API文档: http://localhost:8000/docs"
python3 tech_demo/simple_api.py
EOF

chmod +x start.sh

# 创建系统服务文件（可选）
if [ "$(uname)" = "Darwin" ]; then
    echo "🖥️ 创建macOS LaunchAgent..."
    cat > ~/Library/LaunchAgents/ai.openclaw.knowledgebase.plist << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>ai.openclaw.knowledgebase</string>
    <key>ProgramArguments</key>
    <array>
        <string>$(which python3)</string>
        <string>$(pwd)/tech_demo/simple_api.py</string>
    </array>
    <key>WorkingDirectory</key>
    <string>$(pwd)</string>
    <key>StandardOutPath</key>
    <string>$(pwd)/data/logs/stdout.log</string>
    <key>StandardErrorPath</key>
    <string>$(pwd)/data/logs/stderr.log</string>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
</dict>
</plist>
EOF
    echo "✅ macOS服务配置完成"
fi

echo ""
echo "🎉 部署完成！"
echo ""
echo "快速开始："
echo "1. 启动API: ./start.sh"
echo "2. 测试提交: curl -X POST http://localhost:8000/submit \\"
echo "   -H 'Content-Type: application/json' \\"
echo "   -d '{\"query\":\"什么是AI\",\"response\":\"人工智能是...\",\"source_agent\":\"test_agent\"}'"
echo "3. 测试查询: curl http://localhost:8000/query?q=AI"
echo ""
echo "下一步："
echo "- 集成到OpenClaw"
echo "- 配置定期数据导出到HuggingFace"
echo "- 设置监控和告警"