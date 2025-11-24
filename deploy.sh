#!/bin/bash

set -e

echo "🚀 开始部署 WeChat 应用..."

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 函数定义
check_docker() {
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}❌ Docker 未安装${NC}"
        exit 1
    fi

    if ! command -v docker-compose &> /dev/null; then
        echo -e "${RED}❌ Docker Compose 未安装${NC}"
        exit 1
    fi

    echo -e "${GREEN}✅ Docker 和 Docker Compose 已安装${NC}"
}

deploy_app() {
    echo -e "${YELLOW}📦 构建并启动服务...${NC}"
    docker-compose up -d --build

    echo -e "${YELLOW}⏳ 等待服务启动...${NC}"
    sleep 10

    # 检查服务状态
    if docker-compose ps | grep -q "Up"; then
        echo -e "${GREEN}✅ 服务启动成功！${NC}"
        echo -e "${GREEN}🌐 应用地址: http://服务器IP:5002${NC}"
        if [ -f "nginx/nginx.conf" ]; then
            echo -e "${GREEN}🌐 Nginx 地址: http://服务器IP:80${NC}"
        fi
    else
        echo -e "${RED}❌ 服务启动失败，请检查日志${NC}"
        docker-compose logs
        exit 1
    fi
}

stop_app() {
    echo -e "${YELLOW}🛑 停止服务...${NC}"
    docker-compose down
}

restart_app() {
    echo -e "${YELLOW}🔄 重启服务...${NC}"
    docker-compose restart
}

view_logs() {
    echo -e "${YELLOW}📋 查看日志...${NC}"
    docker-compose logs -f
}

update_app() {
    echo -e "${YELLOW}🔄 更新应用...${NC}"
    git pull origin main
    docker-compose up -d --build
    echo -e "${GREEN}✅ 应用更新完成！${NC}"
}

# 主程序
case "$1" in
    "start")
        check_docker
        deploy_app
        ;;
    "stop")
        stop_app
        ;;
    "restart")
        restart_app
        ;;
    "logs")
        view_logs
        ;;
    "update")
        update_app
        ;;
    "status")
        docker-compose ps
        ;;
    *)
        echo "用法: $0 {start|stop|restart|logs|update|status}"
        echo ""
        echo "命令说明:"
        echo "  start    - 启动服务"
        echo "  stop     - 停止服务"
        echo "  restart  - 重启服务"
        echo "  logs     - 查看日志"
        echo "  update   - 更新应用"
        echo "  status   - 查看状态"
        exit 1
        ;;
esac