-- ============================================================
-- Sample Data for Task Management System
-- ============================================================

USE taskmgr;

-- Insert users
INSERT INTO users (username, email, password_hash, role) VALUES
('admin', 'admin@taskmgr.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4bJdF5XDsAJ7VHXy', 'admin'),
('john_doe', 'john@example.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4bJdF5XDsAJ7VHXy', 'member'),
('jane_smith', 'jane@example.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4bJdF5XDsAJ7VHXy', 'member'),
('bob_wilson', 'bob@example.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4bJdF5XDsAJ7VHXy', 'member');

-- Insert projects
INSERT INTO projects (name, description, status, owner_id) VALUES
('Website Redesign', 'Complete redesign of company website', 'active', 1),
('Mobile App v2', 'Major update to mobile application', 'active', 2),
('API Migration', 'Migrate legacy API to new platform', 'active', 3),
('Q4 Marketing', 'Q4 marketing campaigns', 'completed', 1);

-- Insert tasks
INSERT INTO tasks (title, description, priority, status, project_id, assignee_id, due_date) VALUES
('Design homepage mockup', 'Create initial design concepts', 'high', 'done', 1, 2, '2026-04-15'),
('Implement responsive header', 'Build mobile-friendly navigation', 'medium', 'in_progress', 1, 2, '2026-05-01'),
('Write API documentation', 'Document all REST endpoints', 'high', 'todo', 1, 3, '2026-05-10'),
('Setup CI/CD pipeline', 'Configure GitHub Actions', 'urgent', 'review', 2, 4, '2026-04-20'),
('User authentication flow', 'Implement login/signup', 'high', 'in_progress', 2, 4, '2026-04-25'),
('Database schema migration', 'Migrate to PostgreSQL', 'medium', 'todo', 3, 3, '2026-05-15'),
('Performance optimization', 'Optimize slow queries', 'high', 'todo', 3, NULL, '2026-05-20'),
('Email campaign setup', 'Configure email templates', 'low', 'done', 4, 2, '2026-03-30');

-- Insert comments
INSERT INTO comments (content, task_id, user_id) VALUES
('Initial mockup ready for review', 1, 1),
('I have added some new ideas to the design', 1, 3),
('CI/CD pipeline configured, needs testing', 4, 4),
('Authentication flow is working, need final review', 5, 4);

-- Insert tags
INSERT INTO tags (name, color) VALUES
('frontend', '#3b82f6'),
('backend', '#10b981'),
('urgent', '#ef4444'),
('feature', '#8b5cf6'),
('bug', '#f59e0b');

-- Assign tags to tasks
INSERT INTO task_tags (task_id, tag_id) VALUES
(1, 1), (2, 1), (3, 2), (3, 4),
(4, 2), (4, 3), (5, 2), (5, 3), (5, 4),
(6, 2), (7, 2), (8, 1);
