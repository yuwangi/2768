# 使用 Ubuntu 22.04 作为基础镜像
FROM ubuntu:22.04

# 设置环境变量，避免安装过程中的交互提示
ENV DEBIAN_FRONTEND=noninteractive

# 安装必要的依赖：MySQL, Java 17, Maven, Node.js, npm, Nginx
RUN apt-get update && apt-get install -y \
    mysql-server \
    openjdk-17-jdk \
    maven \
    curl \
    nginx \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# 设置工作目录
WORKDIR /app

# 复制项目文件（从宿主机的 repo/ 目录复制到容器的 /app 目录）
# 这样容器内的 /app 目录就等同于项目的根目录
COPY repo/ .

# 构建前端
RUN cd frontend && \
    npm install && \
    npm run build

# 构建后端
RUN cd backend && \
    mvn clean package -DskipTests

# 配置 Nginx
# 确保 nginx.conf 和 entrypoint.sh 都在 repo/ 目录下
RUN cp nginx.conf /etc/nginx/sites-available/default
RUN chmod +x entrypoint.sh

# 暴露端口 (前端: 3268, 后端: 8268, MySQL: 3368)
EXPOSE 3268 8268 3368

# 设置启动命令
ENTRYPOINT ["/app/entrypoint.sh"]
