from flask import Blueprint, jsonify, request
from models import db, User, Project, Task, Comment, Tag
from sqlalchemy import func

api = Blueprint('api', __name__)


@api.route('/health', methods=['GET'])
def health_check():
    return jsonify({'status': 'healthy', 'database': 'connected'})


# ============ USER ROUTES ============
@api.route('/users', methods=['GET'])
def get_users():
    users = User.query.all()
    return jsonify([u.to_dict() for u in users])


@api.route('/users/<int:user_id>', methods=['GET'])
def get_user(user_id):
    user = User.query.get_or_404(user_id)
    return jsonify(user.to_dict())


@api.route('/users/<int:user_id>/workload', methods=['GET'])
def get_user_workload(user_id):
    user = User.query.get_or_404(user_id)
    total = Task.query.filter_by(assignee_id=user_id).count()
    completed = Task.query.filter_by(assignee_id=user_id, status='done').count()
    in_progress = Task.query.filter_by(assignee_id=user_id, status='in_progress').count()
    return jsonify({
        'user': user.to_dict(),
        'total_tasks': total,
        'completed': completed,
        'in_progress': in_progress
    })


# ============ PROJECT ROUTES ============
@api.route('/projects', methods=['GET'])
def get_projects():
    projects = Project.query.all()
    return jsonify([p.to_dict() for p in projects])


@api.route('/projects', methods=['POST'])
def create_project():
    data = request.json
    project = Project(
        name=data['name'],
        description=data.get('description'),
        owner_id=data['owner_id']
    )
    db.session.add(project)
    db.session.commit()
    return jsonify(project.to_dict()), 201


@api.route('/projects/<int:project_id>', methods=['GET'])
def get_project(project_id):
    project = Project.query.get_or_404(project_id)
    tasks = Task.query.filter_by(project_id=project_id).all()
    return jsonify({
        'project': project.to_dict(),
        'tasks': [t.to_dict() for t in tasks]
    })


@api.route('/projects/<int:project_id>/stats', methods=['GET'])
def get_project_stats(project_id):
    project = Project.query.get_or_404(project_id)
    total = Task.query.filter_by(project_id=project_id).count()
    completed = Task.query.filter_by(project_id=project_id, status='done').count()
    in_progress = Task.query.filter_by(project_id=project_id, status='in_progress').count()
    overdue = Task.query.filter(
        Task.project_id == project_id,
        Task.due_date < func.current_date(),
        Task.status != 'done'
    ).count()
    completion_rate = (completed / total * 100) if total > 0 else 0
    return jsonify({
        'project_id': project_id,
        'total_tasks': total,
        'completed_tasks': completed,
        'in_progress_tasks': in_progress,
        'overdue_tasks': overdue,
        'completion_rate': round(completion_rate, 2)
    })


# ============ TASK ROUTES ============
@api.route('/tasks', methods=['GET'])
def get_tasks():
    query = Task.query
    if request.args.get('status'):
        query = query.filter_by(status=request.args.get('status'))
    if request.args.get('priority'):
        query = query.filter_by(priority=request.args.get('priority'))
    if request.args.get('assignee_id'):
        query = query.filter_by(assignee_id=request.args.get('assignee_id'))
    tasks = query.all()
    return jsonify([t.to_dict() for t in tasks])


@api.route('/tasks', methods=['POST'])
def create_task():
    data = request.json
    task = Task(
        title=data['title'],
        description=data.get('description'),
        priority=data.get('priority', 'medium'),
        project_id=data['project_id'],
        assignee_id=data.get('assignee_id'),
        due_date=data.get('due_date')
    )
    db.session.add(task)
    db.session.commit()
    return jsonify(task.to_dict()), 201


@api.route('/tasks/<int:task_id>', methods=['GET'])
def get_task(task_id):
    task = Task.query.get_or_404(task_id)
    return jsonify(task.to_dict())


@api.route('/tasks/<int:task_id>', methods=['PUT'])
def update_task(task_id):
    task = Task.query.get_or_404(task_id)
    data = request.json
    if 'title' in data:
        task.title = data['title']
    if 'description' in data:
        task.description = data['description']
    if 'priority' in data:
        task.priority = data['priority']
    if 'status' in data:
        task.status = data['status']
    if 'assignee_id' in data:
        task.assignee_id = data['assignee_id']
    if 'due_date' in data:
        task.due_date = data['due_date']
    db.session.commit()
    return jsonify(task.to_dict())


@api.route('/tasks/<int:task_id>', methods=['DELETE'])
def delete_task(task_id):
    task = Task.query.get_or_404(task_id)
    db.session.delete(task)
    db.session.commit()
    return jsonify({'message': 'Task deleted'}), 200


# ============ COMMENT ROUTES ============
@api.route('/tasks/<int:task_id>/comments', methods=['GET'])
def get_task_comments(task_id):
    comments = Comment.query.filter_by(task_id=task_id).all()
    return jsonify([c.to_dict() for c in comments])


@api.route('/tasks/<int:task_id>/comments', methods=['POST'])
def create_comment(task_id):
    data = request.json
    comment = Comment(
        content=data['content'],
        task_id=task_id,
        user_id=data['user_id']
    )
    db.session.add(comment)
    db.session.commit()
    return jsonify(comment.to_dict()), 201


# ============ ANALYTICS ROUTES ============
@api.route('/analytics/summary', methods=['GET'])
def get_analytics_summary():
    total_projects = Project.query.count()
    active_projects = Project.query.filter_by(status='active').count()
    total_tasks = Task.query.count()
    completed_tasks = Task.query.filter_by(status='done').count()
    overdue_tasks = Task.query.filter(
        Task.due_date < func.current_date(),
        Task.status != 'done'
    ).count()
    return jsonify({
        'total_projects': total_projects,
        'active_projects': active_projects,
        'total_tasks': total_tasks,
        'completed_tasks': completed_tasks,
        'pending_tasks': total_tasks - completed_tasks,
        'overdue_tasks': overdue_tasks,
        'overall_completion_rate': round((completed_tasks / total_tasks * 100) if total_tasks > 0 else 0, 2)
    })
