-- ============================================================
-- Stored Procedures for Task Management System
-- ============================================================

USE taskmgr;

-- Procedure: Create a new task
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

-- Procedure: Get task with details
DELIMITER //
CREATE PROCEDURE sp_get_task_details(IN p_task_id INT)
BEGIN
    SELECT
        t.id,
        t.title,
        t.description,
        t.priority,
        t.status,
        t.due_date,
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

-- Procedure: Update task status
DELIMITER //
CREATE PROCEDURE sp_update_task_status(IN p_task_id INT, IN p_status ENUM('todo', 'in_progress', 'review', 'done'))
BEGIN
    UPDATE tasks SET status = p_status WHERE id = p_task_id;
    SELECT * FROM tasks WHERE id = p_task_id;
END //
DELIMITER ;

-- Procedure: Get user workload summary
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

-- Procedure: Get project completion report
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
