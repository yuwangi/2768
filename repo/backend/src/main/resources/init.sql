SET NAMES utf8mb4;

-- 创建数据库
CREATE DATABASE IF NOT EXISTS employee_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE employee_db;

-- 创建管理员用户表
CREATE TABLE IF NOT EXISTS admin_user (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '用户ID',
    username VARCHAR(50) NOT NULL UNIQUE COMMENT '用户名',
    password VARCHAR(100) NOT NULL COMMENT '密码',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='管理员用户表';

-- 创建员工表
CREATE TABLE IF NOT EXISTS employee (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '员工ID',
    name VARCHAR(50) NOT NULL COMMENT '姓名',
    email VARCHAR(100) NOT NULL UNIQUE COMMENT '邮箱',
    phone VARCHAR(20) NOT NULL UNIQUE COMMENT '手机号',
    department VARCHAR(50) NOT NULL COMMENT '部门',
    position VARCHAR(50) NOT NULL COMMENT '职位',
    hire_date DATE NOT NULL COMMENT '入职日期',
    status TINYINT DEFAULT 1 COMMENT '状态: 1=在职, 0=离职',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='员工表';

-- 插入管理员账号 (用户名: admin, 密码: 123456, BCrypt加密)
INSERT INTO admin_user (username, password) VALUES ('admin', '$2a$10$dkilqkZsW9ZIi5OvuwpEYOtLQmO9EeqRH9zMeeTJ4q46g3xGh8m4e');

-- 插入员工示例数据
INSERT INTO employee (name, email, phone, department, position, hire_date, status) VALUES
('张伟', 'zhangwei@company.com', '13800138001', '技术部', 'Java开发工程师', '2022-03-15', 1),
('李娜', 'lina@company.com', '13800138002', '产品部', '产品经理', '2021-08-20', 1),
('王强', 'wangqiang@company.com', '13800138003', '技术部', '前端开发工程师', '2023-01-10', 1),
('赵敏', 'zhaomin@company.com', '13800138004', '市场部', '市场专员', '2022-11-05', 1),
('刘洋', 'liuyang@company.com', '13800138005', '人力资源部', '人力资源经理', '2020-06-15', 1),
('陈静', 'chenjing@company.com', '13800138006', '财务部', '财务主管', '2021-04-20', 1),
('杨帆', 'yangfan@company.com', '13800138007', '技术部', '测试工程师', '2023-05-08', 1),
('黄磊', 'huanglei@company.com', '13800138008', '设计部', 'UI设计师', '2022-09-12', 1),
('周芳', 'zhoufang@company.com', '13800138009', '运营部', '运营专员', '2023-02-28', 1),
('吴涛', 'wutao@company.com', '13800138010', '技术部', '架构师', '2019-12-01', 1);
