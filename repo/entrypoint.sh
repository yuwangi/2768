#!/bin/bash

# 启动 MySQL 服务
service mysql start

# 修改 MySQL 监听端口为 3368 (非标端口)
echo "[mysqld]" > /etc/mysql/mysql.conf.d/99-custom-port.cnf
echo "port = 3368" >> /etc/mysql/mysql.conf.d/99-custom-port.cnf
service mysql restart

# 等待 MySQL 启动并初始化数据库
until mysqladmin ping -h localhost --silent; do
    echo "Waiting for MySQL to start..."
    sleep 1
done
mysql -uroot -e "ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY 'root123456'; FLUSH PRIVILEGES;"
mysql -uroot -proot123456 < /app/backend/src/main/resources/init.sql

# 启动后端服务
# 通过环境变量覆盖 application.yml 中的数据库配置
export SPRING_DATASOURCE_URL="jdbc:mysql://localhost:3368/employee_db?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Shanghai&useSSL=false&allowPublicKeyRetrieval=true"
export SPRING_DATASOURCE_USERNAME="root"
export SPRING_DATASOURCE_PASSWORD="root123456"

cd /app/backend
java -jar target/employee-management-1.0.0.jar &

# 启动 Nginx
nginx -g 'daemon off;'
