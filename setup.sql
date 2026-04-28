-- ============================================================
-- Complete Setup Script for Task Management System
-- Run this file to set up the entire database
-- ============================================================

-- Create database
CREATE DATABASE IF NOT EXISTS taskmgr;
USE taskmgr;

-- Drop existing tables if they exist (for clean setup)
DROP TABLE IF EXISTS task_tags;
DROP TABLE IF EXISTS comments;
DROP TABLE IF EXISTS tasks;
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS tags;
DROP TABLE IF EXISTS users;

-- ============================================================
-- USERS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('admin', 'member') DEFAULT 'member',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_username (username)
);

-- ============================================================
-- PROJECTS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS projects (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    status ENUM('active', 'completed', 'archived') DEFAULT 'active',
    owner_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_owner (owner_id),
    INDEX idx_status (status)
);

-- ============================================================
-- TASKS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS tasks (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    priority ENUM('low', 'medium', 'high', 'urgent') DEFAULT 'medium',
    status ENUM('todo', 'in_progress', 'review', 'done') DEFAULT 'todo',
    project_id INT NOT NULL,
    assignee_id INT,
    due_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
    FOREIGN KEY (assignee_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_project (project_id),
    INDEX idx_assignee (assignee_id),
    INDEX idx_status (status),
    INDEX idx_priority (priority),
    INDEX idx_due_date (due_date)
);

-- ============================================================
-- COMMENTS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS comments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    content TEXT NOT NULL,
    task_id INT NOT NULL,
    user_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_task (task_id),
    INDEX idx_user (user_id)
);

-- ============================================================
-- TAGS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS tags (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL UNIQUE,
    color VARCHAR(7) DEFAULT '#6b7280'
);

-- ============================================================
-- TASK_TAGS JUNCTION TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS task_tags (
    task_id INT NOT NULL,
    tag_id INT NOT NULL,
    PRIMARY KEY (task_id, tag_id),
    FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
);

-- ============================================================
-- VIEWS
-- ============================================================
CREATE OR REPLACE VIEW v_task_summary AS
SELECT
    t.id AS task_id,
    t.title,
    t.priority,
    t.status,
    t.due_date,
    p.name AS project_name,
    u.username AS assignee,
    COUNT(c.id) AS comment_count
FROM tasks t
LEFT JOIN projects p ON t.project_id = p.id
LEFT JOIN users u ON t.assignee_id = u.id
LEFT JOIN comments c ON t.id = c.task_id
GROUP BY t.id;

CREATE OR REPLACE VIEW v_project_stats AS
SELECT
    p.id AS project_id,
    p.name AS project_name,
    p.status,
    COUNT(t.id) AS total_tasks,
    SUM(CASE WHEN t.status = 'done' THEN 1 ELSE 0 END) AS completed_tasks,
    SUM(CASE WHEN t.status = 'in_progress' THEN 1 ELSE 0 END) AS in_progress_tasks,
    AVG(CASE WHEN t.status = 'done' THEN 1 ELSE 0 END) * 100 AS completion_rate
FROM projects p
LEFT JOIN tasks t ON p.id = t.project_id
GROUP BY p.id;

-- ============================================================
-- SAMPLE DATA
-- ============================================================

INSERT INTO users (username, email, password_hash, role) VALUES
('admin', 'admin@taskmgr.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4bJdF5XDsAJ7VHXy', 'admin'),
('john_doe', 'john@example.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4bJdF5XDsAJ7VHXy', 'member'),
('jane_smith', 'jane@example.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4bJdF5XDsAJ7VHXy', 'member'),
('bob_wilson', 'bob@example.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4bJdF5XDsAJ7VHXy', 'member');

INSERT INTO projects (name, description, status, owner_id) VALUES
('Website Redesign', 'Complete redesign of company website', 'active', 1),
('Mobile App v2', 'Major update to mobile application', 'active', 2),
('API Migration', 'Migrate legacy API to new platform', 'active', 3),
('Q4 Marketing', 'Q4 marketing campaigns', 'completed', 1);

INSERT INTO tasks (title, description, priority, status, project_id, assignee_id, due_date) VALUES
('Design homepage mockup', 'Create initial design concepts', 'high', 'done', 1, 2, '2026-04-15'),
('Implement responsive header', 'Build mobile-friendly navigation', 'medium', 'in_progress', 1, 2, '2026-05-01'),
('Write API documentation', 'Document all REST endpoints', 'high', 'todo', 1, 3, '2026-05-10'),
('Setup CI/CD pipeline', 'Configure GitHub Actions', 'urgent', 'review', 2, 4, '2026-04-20'),
('User authentication flow', 'Implement login/signup', 'high', 'in_progress', 2, 4, '2026-04-25'),
('Database schema migration', 'Migrate to PostgreSQL', 'medium', 'todo', 3, 3, '2026-05-15'),
('Performance optimization', 'Optimize slow queries', 'high', 'todo', 3, NULL, '2026-05-20'),
('Email campaign setup', 'Configure email templates', 'low', 'done', 4, 2, '2026-03-30');

INSERT INTO comments (content, task_id, user_id) VALUES
('Initial mockup ready for review', 1, 1),
('I have added some new ideas to the design', 1, 3),
('CI/CD pipeline configured, needs testing', 4, 4),
('Authentication flow is working, need final review', 5, 4);

INSERT INTO tags (name, color) VALUES
('frontend', '#3b82f6'),
('backend', '#10b981'),
('urgent', '#ef4444'),
('feature', '#8b5cf6'),
('bug', '#f59e0b');

INSERT INTO task_tags (task_id, tag_id) VALUES
(1, 1), (2, 1), (3, 2), (3, 4),
(4, 2), (4, 3), (5, 2), (5, 3), (5, 4),
(6, 2), (7, 2), (8, 1);

-- ============================================================
-- STORED PROCEDURES
-- ============================================================

DELIMITER //
CREATE PROCEDURE sp_create_task(
    IN p_title VARCHAR(200),
    IN p_description TEXT,
    IN p_priority ENUM('low', 'medium', 'high', 'urgent'),
    IN p_project_id INT,
    IN p_assignee_id INT,
    IN p_due_date DATE
)
BEGIN
    INSERT INTO tasks (title, description, priority, project_id, assignee_id, due_date)
    VALUES (p_title, p_description, p_priority, p_project_id, p_assignee_id, p_due_date);
    SELECT LAST_INSERT_ID() AS task_id;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_get_task_details(IN p_task_id INT)
BEGIN
    SELECT
        t.id, t.title, t.description, t.priority, t.status, t.due_date,
        p.name AS project_name,
        u.username AS assignee,
        GROUP_CONCAT(g.name) AS tags
    FROM tasks t
    LEFT JOIN projects p ON t.project_id = p.id
    LEFT JOIN users u ON t.assignee_id = u.id
    LEFT JOIN task_tags tg ON t.id = tg.task_id
    LEFT JOIN tags g ON tg.tag_id = g.id
    WHERE t.id = p_task_id
    GROUP BY t.id;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_update_task_status(IN p_task_id INT, IN p_status ENUM('todo', 'in_progress', 'review', 'done'))
BEGIN
    UPDATE tasks SET status = p_status WHERE id = p_task_id;
    SELECT * FROM tasks WHERE id = p_task_id;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_get_user_workload(IN p_user_id INT)
BEGIN
    SELECT
        u.username,
        COUNT(t.id) AS total_tasks,
        SUM(CASE WHEN t.status = 'done' THEN 1 ELSE 0 END) AS completed,
        SUM(CASE WHEN t.status = 'in_progress' THEN 1 ELSE 0 END) AS in_progress,
        SUM(CASE WHEN t.status = 'todo' THEN 1 ELSE 0 END) AS todo
    FROM users u
    LEFT JOIN tasks t ON u.id = t.assignee_id
    WHERE u.id = p_user_id OR p_user_id IS NULL
    GROUP BY u.id;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_get_project_report(IN p_project_id INT)
BEGIN
    SELECT
        p.name AS project,
        p.status,
        COUNT(t.id) AS total_tasks,
        SUM(CASE WHEN t.status = 'done' THEN 1 ELSE 0 END) AS completed,
        SUM(CASE WHEN t.due_date < CURDATE() AND t.status != 'done' THEN 1 ELSE 0 END) AS overdue,
        AVG(CASE WHEN t.status = 'done' THEN 100 ELSE 0 END) AS completion_pct
    FROM projects p
    LEFT JOIN tasks t ON p.id = t.project_id
    WHERE p.id = p_project_id
    GROUP BY p.id;
END //
DELIMITER ;

SELECT 'Database setup complete!' AS status;
