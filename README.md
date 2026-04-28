# SQL Resume Project - Task Management System

A full-stack task management system built with **MySQL**, **Flask**, and **SQLAlchemy** demonstrating advanced SQL skills for resume portfolios.

## Features

- **Database Design**: Normalized schema with users, projects, tasks, comments, and tags
- **Complex Queries**: Aggregations, JOINs, subqueries, and views
- **Stored Procedures**: Reusable database logic
- **REST API**: Full CRUD operations with Flask
- **Analytics**: Project stats, task completion rates, overdue tracking

## Project Structure

```
sql-resume-project/
├── schema/
│   ├── schema.sql      # Database tables & views
│   └── procedures.sql # Stored procedures
├── data/
│   └── sample_data.sql # Sample data
├── app/
│   ├── app.py         # Flask application
│   ├── models.py      # SQLAlchemy models
│   ├── routes.py      # API endpoints
│   ├── config.py      # Configuration
│   └── requirements.txt
├── setup.sql           # Combined setup script
└── README.md
```

## Setup

### 1. Database Setup (MySQL)

```sql
-- Create database
CREATE DATABASE taskmgr;
USE taskmgr;

-- Run schema
SOURCE schema/schema.sql;

-- Load sample data
SOURCE data/sample_data.sql;

-- Create stored procedures
SOURCE schema/procedures.sql;
```

### 2. Python Environment

```bash
cd app
pip install -r requirements.txt
```

### 3. Configure Environment

Create a `.env` file or set environment variables:

```bash
export DATABASE_URL="mysql+pymysql://root:your_password@localhost/taskmgr"
```

### 4. Run the Application

```bash
cd app
python app.py
```

The API will be available at `http://localhost:5000`

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/health` | Health check |
| GET | `/api/users` | List all users |
| GET | `/api/projects` | List all projects |
| GET | `/api/projects/<id>/stats` | Project statistics |
| GET | `/api/tasks` | List tasks (filterable) |
| POST | `/api/tasks` | Create task |
| GET | `/api/tasks/<id>` | Get task details |
| PUT | `/api/tasks/<id>` | Update task |
| DELETE | `/api/tasks/<id>` | Delete task |
| GET | `/api/tasks/<id>/comments` | Task comments |
| POST | `/api/tasks/<id>/comments` | Add comment |
| GET | `/api/analytics/summary` | Overall analytics |

## SQL Concepts Demonstrated

- **Normalization**: 3NF database design with proper foreign keys
- **Indexes**: Optimized queries with strategic indexing
- **Views**: Virtual tables for reporting (`v_task_summary`, `v_project_stats`)
- **Stored Procedures**: Encapsulated business logic
- **JOINs**: Multi-table queries with INNER/LEFT joins
- **Aggregations**: COUNT, SUM, AVG with GROUP BY
- **Constraints**: NOT NULL, UNIQUE, ENUM, CHECK
- **Transactions**: ACID-compliant operations via SQLAlchemy

## Sample Queries

```sql
-- Task completion rate by project
SELECT p.name, COUNT(t.id) AS total,
       SUM(t.status = 'done') AS completed,
       AVG(t.status = 'done') * 100 AS completion_rate
FROM projects p
LEFT JOIN tasks t ON p.id = t.project_id
GROUP BY p.id;

-- Overdue tasks with assignee
SELECT t.title, t.due_date, u.username
FROM tasks t
LEFT JOIN users u ON t.assignee_id = u.id
WHERE t.due_date < CURDATE() AND t.status != 'done';

-- User workload summary
SELECT u.username,
       COUNT(t.id) AS total_tasks,
       SUM(t.status = 'done') AS completed,
       SUM(t.status = 'in_progress') AS in_progress
FROM users u
LEFT JOIN tasks t ON u.id = t.assignee_id
GROUP BY u.id;
```

## Ready for Resume

This project demonstrates:
- Database design & normalization
- SQL proficiency (DML, DDL, DQL)
- Stored procedures & functions
- Query optimization with indexes
- Full-stack development skills
- RESTful API design
