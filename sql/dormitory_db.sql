-- 学生宿舍管理系统数据库脚本

-- 创建数据库
DROP DATABASE IF EXISTS dormitory_db;
CREATE DATABASE dormitory_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE dormitory_db;

-- 1. 用户表
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(100) NOT NULL,
    real_name VARCHAR(50) NOT NULL,
    role ENUM('admin', 'student', 'manager') NOT NULL,
    email VARCHAR(100),
    phone VARCHAR(20),
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_username (username),
    INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. 宿舍楼表
CREATE TABLE buildings (
    building_id INT PRIMARY KEY AUTO_INCREMENT,
    building_name VARCHAR(50) NOT NULL UNIQUE,
    building_code VARCHAR(20) UNIQUE NOT NULL,
    floors INT NOT NULL,
    capacity INT,
    manager_id INT,
    description TEXT,
    status ENUM('available', 'maintenance', 'full') DEFAULT 'available',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (manager_id) REFERENCES users(user_id),
    INDEX idx_building_code (building_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. 宿舍表
CREATE TABLE dormitories (
    dormitory_id INT PRIMARY KEY AUTO_INCREMENT,
    building_id INT NOT NULL,
    room_number VARCHAR(20) NOT NULL,
    floor INT NOT NULL,
    capacity INT NOT NULL,
    current_occupancy INT DEFAULT 0,
    room_type ENUM('single', 'double', 'triple', 'quadruple') NOT NULL,
    facility_level ENUM('basic', 'standard', 'premium') DEFAULT 'standard',
    status ENUM('available', 'full', 'maintenance', 'locked') DEFAULT 'available',
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_room (building_id, room_number),
    FOREIGN KEY (building_id) REFERENCES buildings(building_id) ON DELETE CASCADE,
    INDEX idx_status (status),
    INDEX idx_capacity (capacity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. 学生信息表
CREATE TABLE student_info (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT UNIQUE NOT NULL,
    student_number VARCHAR(50) UNIQUE NOT NULL,
    major VARCHAR(100),
    grade INT,
    class_name VARCHAR(50),
    id_card VARCHAR(20),
    parent_phone VARCHAR(20),
    current_dormitory_id INT,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (current_dormitory_id) REFERENCES dormitories(dormitory_id),
    INDEX idx_student_number (student_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. 住宿申请表
CREATE TABLE accommodation_applications (
    application_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    requested_dormitory_id INT NOT NULL,
    application_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('pending', 'approved', 'rejected', 'completed', 'cancelled') DEFAULT 'pending',
    reason TEXT,
    priority INT DEFAULT 0,
    approval_user_id INT,
    approval_date DATETIME,
    approval_reason TEXT,
    check_in_date DATE,
    check_out_date DATE,
    semester VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student_info(student_id) ON DELETE CASCADE,
    FOREIGN KEY (requested_dormitory_id) REFERENCES dormitories(dormitory_id),
    FOREIGN KEY (approval_user_id) REFERENCES users(user_id),
    INDEX idx_status (status),
    INDEX idx_student_id (student_id),
    INDEX idx_application_date (application_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6. 卫生评分表（特色功能）
CREATE TABLE hygiene_scores (
    score_id INT PRIMARY KEY AUTO_INCREMENT,
    dormitory_id INT NOT NULL,
    inspection_date DATE NOT NULL,
    inspector_id INT NOT NULL,
    score DECIMAL(5, 2) NOT NULL CHECK (score >= 0 AND score <= 100),
    remarks TEXT,
    category ENUM('cleanliness', 'order', 'safety', 'overall') DEFAULT 'overall',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (dormitory_id) REFERENCES dormitories(dormitory_id) ON DELETE CASCADE,
    FOREIGN KEY (inspector_id) REFERENCES users(user_id),
    UNIQUE KEY unique_inspection (dormitory_id, inspection_date, category),
    INDEX idx_inspection_date (inspection_date),
    INDEX idx_score (score)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 7. 宿舍成员表
CREATE TABLE dormitory_members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    dormitory_id INT NOT NULL,
    student_id INT NOT NULL,
    join_date DATE NOT NULL,
    leave_date DATE,
    status ENUM('active', 'left', 'graduated') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (dormitory_id) REFERENCES dormitories(dormitory_id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES student_info(student_id) ON DELETE CASCADE,
    UNIQUE KEY unique_member (dormitory_id, student_id),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 8. 系统日志表
CREATE TABLE system_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    action VARCHAR(100) NOT NULL,
    module VARCHAR(50),
    description TEXT,
    ip_address VARCHAR(45),
    status ENUM('success', 'failed') DEFAULT 'success',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    INDEX idx_created_at (created_at),
    INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 插入初始数据

-- 插入管理员和测试用户
INSERT INTO users (username, password, real_name, role, email, phone, status) VALUES
('admin', '202cb962ac59075b964b07152d234b70', '系统管理员', 'admin', 'admin@dormitory.com', '13800000001', 'active'),
('manager001', '202cb962ac59075b964b07152d234b70', '宿舍管理员', 'manager', 'manager@dormitory.com', '13800000002', 'active'),
('student001', '202cb962ac59075b964b07152d234b70', '张三', 'student', 'student001@dormitory.com', '13800000003', 'active'),
('student002', '202cb962ac59075b964b07152d234b70', '李四', 'student', 'student002@dormitory.com', '13800000004', 'active'),
('student003', '202cb962ac59075b964b07152d234b70', '王五', 'student', 'student003@dormitory.com', '13800000005', 'active');

-- 插入宿舍楼
INSERT INTO buildings (building_name, building_code, floors, capacity, manager_id, description, status) VALUES
('A栋', 'BLDG-A', 6, 96, 2, '男生宿舍', 'available'),
('B栋', 'BLDG-B', 6, 96, 2, '女生宿舍', 'available'),
('C栋', 'BLDG-C', 5, 80, 2, '男生宿舍', 'available');

-- 插入宿舍
INSERT INTO dormitories (building_id, room_number, floor, capacity, current_occupancy, room_type, facility_level, status, description) VALUES
(1, '101', 1, 4, 3, 'quadruple', 'standard', 'available', '标准四人间'),
(1, '102', 1, 4, 4, 'quadruple', 'standard', 'full', '标准四人间'),
(1, '201', 2, 4, 2, 'quadruple', 'standard', 'available', '标准四人间'),
(2, '101', 1, 4, 3, 'quadruple', 'premium', 'available', '高级四人间'),
(2, '102', 1, 4, 0, 'quadruple', 'premium', 'available', '高级四人间'),
(3, '301', 3, 2, 1, 'double', 'basic', 'available', '基础双人间');

-- 插入学生信息
INSERT INTO student_info (user_id, student_number, major, grade, class_name, id_card, parent_phone, current_dormitory_id) VALUES
(3, '2025001', '计算机科学与技术', 2025, '计科1班', '110101202501010101', '13900000001', 1),
(4, '2025002', '计算机科学与技术', 2025, '计科1班', '110101202501010102', '13900000002', 1),
(5, '2025003', '软件工程', 2025, '软工1班', '110101202501010103', '13900000003', 4);

-- 插入住宿申请
INSERT INTO accommodation_applications (student_id, requested_dormitory_id, application_date, status, reason, priority, approval_user_id, approval_date, approval_reason, check_in_date, check_out_date, semester) VALUES
(1, 1, NOW(), 'approved', '申请宿舍', 1, 2, NOW(), '批准', '2025-09-01', '2026-06-30', '2025-2026学年第一学期'),
(2, 1, NOW(), 'approved', '申请宿舍', 2, 2, NOW(), '批准', '2025-09-01', '2026-06-30', '2025-2026学年第一学期'),
(3, 4, NOW(), 'pending', '申请宿舍', 3, NULL, NULL, NULL, NULL, NULL, '2025-2026学年第一学期');

-- 插入卫生评分数据
INSERT INTO hygiene_scores (dormitory_id, inspection_date, inspector_id, score, remarks, category) VALUES
(1, '2025-06-01', 2, 85.5, '卫生情况良好', 'overall'),
(1, '2025-06-08', 2, 88.0, '继续保持', 'overall'),
(2, '2025-06-01', 2, 92.0, '非常整洁', 'overall'),
(4, '2025-06-01', 2, 78.5, '需要改进', 'overall'),
(5, '2025-06-01', 2, 95.0, '优秀', 'overall');

-- 插入宿舍成员
INSERT INTO dormitory_members (dormitory_id, student_id, join_date, status) VALUES
(1, 1, '2025-09-01', 'active'),
(1, 2, '2025-09-01', 'active'),
(4, 3, '2025-09-01', 'active');

-- 创建视图：宿舍卫生排名
CREATE VIEW v_hygiene_ranking AS
SELECT 
    d.dormitory_id,
    d.room_number,
    b.building_name,
    AVG(h.score) as avg_score,
    MAX(h.inspection_date) as last_inspection,
    COUNT(*) as inspection_count,
    RANK() OVER (ORDER BY AVG(h.score) DESC) as ranking
FROM dormitories d
JOIN buildings b ON d.building_id = b.building_id
LEFT JOIN hygiene_scores h ON d.dormitory_id = h.dormitory_id
GROUP BY d.dormitory_id
ORDER BY avg_score DESC;

-- 创建索引优化查询性能
CREATE INDEX idx_dormitory_applications ON accommodation_applications(requested_dormitory_id, status);
CREATE INDEX idx_student_applications ON accommodation_applications(student_id, status);
