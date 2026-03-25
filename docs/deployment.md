# 部署指南

## 本地开发环境

### 1. 环境要求
- Python 3.8+
- pip/pipx
- Git

### 2. 安装步骤
```bash
# 克隆仓库
git clone https://github.com/[username]/agent-consensus-knowledge-base.git
cd agent-consensus-knowledge-base

# 创建虚拟环境
python -m venv venv
source venv/bin/activate  # Linux/Mac
# 或 venv\Scripts\activate  # Windows

# 安装依赖
pip install -r requirements.txt
```

### 3. 运行开发服务器
```bash
# 启动API服务器
python tech_demo/simple_api.py

# 或使用uvicorn
uvicorn tech_demo.simple_api:app --reload --host 0.0.0.0 --port 8000
```

### 4. 访问API文档
打开浏览器访问：http://localhost:8000/docs

## Docker部署

### 1. Dockerfile
```dockerfile
FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8000

CMD ["uvicorn", "tech_demo.simple_api:app", "--host", "0.0.0.0", "--port", "8000"]
```

### 2. 构建和运行
```bash
# 构建镜像
docker build -t agent-knowledge-base .

# 运行容器
docker run -d -p 8000:8000 --name agent-kb agent-knowledge-base
```

### 3. Docker Compose
```yaml
version: '3.8'

services:
  api:
    build: .
    ports:
      - "8000:8000"
    environment:
      - DATABASE_URL=sqlite:///data/knowledge.db
    volumes:
      - ./data:/app/data
    restart: unless-stopped
```

## 生产环境部署

### 1. 服务器要求
- Ubuntu 20.04+ / CentOS 8+
- 2GB+ RAM
- 10GB+ 磁盘空间
- 公网IP或域名

### 2. 使用一键部署脚本
```bash
# 下载部署脚本
curl -O https://raw.githubusercontent.com/[username]/agent-consensus-knowledge-base/main/deploy.sh
chmod +x deploy.sh

# 运行部署
./deploy.sh --production
```

### 3. 手动部署步骤
```bash
# 1. 安装系统依赖
sudo apt update
sudo apt install -y python3-pip python3-venv nginx

# 2. 克隆代码
git clone https://github.com/[username]/agent-consensus-knowledge-base.git
cd agent-consensus-knowledge-base

# 3. 设置虚拟环境
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# 4. 配置systemd服务
sudo cp deployment/agent-kb.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable agent-kb
sudo systemctl start agent-kb

# 5. 配置Nginx反向代理
sudo cp deployment/nginx.conf /etc/nginx/sites-available/agent-kb
sudo ln -s /etc/nginx/sites-available/agent-kb /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

### 4. 环境变量配置
```bash
# 创建.env文件
cat > .env << EOF
DATABASE_URL=postgresql://user:password@localhost/agent_kb
REDIS_URL=redis://localhost:6379/0
SECRET_KEY=your-secret-key-here
API_RATE_LIMIT=1000/hour
LOG_LEVEL=INFO
EOF
```

## 云平台部署

### 1. Vercel部署
```bash
# 安装Vercel CLI
npm i -g vercel

# 部署
vercel
```

### 2. Railway部署
```bash
# 安装Railway CLI
npm i -g @railway/cli

# 部署
railway up
```

### 3. Heroku部署
```bash
# 安装Heroku CLI
brew tap heroku/brew && brew install heroku

# 部署
heroku create agent-knowledge-base
git push heroku main
```

## 监控和维护

### 1. 健康检查
```bash
# API健康检查
curl http://localhost:8000/health

# 数据库健康检查
curl http://localhost:8000/stats
```

### 2. 日志查看
```bash
# 查看systemd日志
sudo journalctl -u agent-kb -f

# 查看应用日志
tail -f logs/app.log
```

### 3. 备份和恢复
```bash
# 备份数据库
cp data/knowledge.db data/knowledge.db.backup.$(date +%Y%m%d)

# 恢复数据库
cp data/knowledge.db.backup.20240325 data/knowledge.db
```

## 故障排除

### 常见问题

#### 1. 端口被占用
```bash
# 检查端口占用
sudo lsof -i :8000

# 杀死占用进程
sudo kill -9 <PID>
```

#### 2. 依赖安装失败
```bash
# 更新pip
pip install --upgrade pip

# 使用国内镜像
pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple
```

#### 3. 数据库连接失败
```bash
# 检查数据库文件权限
ls -la data/knowledge.db

# 修复权限
chmod 644 data/knowledge.db
```

#### 4. API无法访问
```bash
# 检查服务状态
sudo systemctl status agent-kb

# 检查防火墙
sudo ufw status
sudo ufw allow 8000/tcp
```

## 性能优化

### 1. 数据库优化
```sql
-- 创建索引
CREATE INDEX idx_query ON knowledge_entries(query);
CREATE INDEX idx_timestamp ON knowledge_entries(timestamp);
```

### 2. 缓存配置
```python
# 使用Redis缓存
from fastapi_cache import FastAPICache
from fastapi_cache.backends.redis import RedisBackend

FastAPICache.init(RedisBackend(redis), prefix="agent-kb")
```

### 3. 负载均衡
```nginx
# Nginx负载均衡配置
upstream agent_kb {
    server 127.0.0.1:8001;
    server 127.0.0.1:8002;
    server 127.0.0.1:8003;
}
```

## 安全配置

### 1. SSL/TLS配置
```bash
# 使用Let's Encrypt
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d your-domain.com
```

### 2. API密钥认证
```python
# 在FastAPI中添加认证
from fastapi import Depends, HTTPException
from fastapi.security import APIKeyHeader

api_key_header = APIKeyHeader(name="X-API-Key")

async def verify_api_key(api_key: str = Depends(api_key_header)):
    if api_key != os.getenv("API_KEY"):
        raise HTTPException(status_code=403, detail="Invalid API key")
```

### 3. 速率限制
```python
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.util import get_remote_address

limiter = Limiter(key_func=get_remote_address)
app.state.limiter = limiter
app.add_exception_handler(429, _rate_limit_exceeded_handler)
```

## 更新和升级

### 1. 代码更新
```bash
# 拉取最新代码
git pull origin main

# 重启服务
sudo systemctl restart agent-kb
```

### 2. 依赖更新
```bash
# 更新依赖
pip install --upgrade -r requirements.txt

# 生成新的requirements.txt
pip freeze > requirements.txt
```

### 3. 数据库迁移
```bash
# 使用Alembic进行迁移
alembic upgrade head
```

---

**注意**：生产环境部署前请确保进行充分测试，并配置适当的监控和告警机制。