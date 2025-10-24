# 🚀 URACE - Laravel + Django Docker Setup

A complete full-stack application combining Laravel (frontend) and Django (backend) with MySQL database, all containerized with Docker.

## 📋 Table of Contents

- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Project Structure](#project-structure)
- [Configuration](#configuration)
- [Development](#development)
- [Production Deployment](#production-deployment)
- [Troubleshooting](#troubleshooting)
- [API Documentation](#api-documentation)
- [Contributing](#contributing)

## 🔧 Prerequisites

Before you begin, ensure you have the following installed:

### Required Software
- **Docker** (v20.10 or higher) - [Install Docker](https://docs.docker.com/get-docker/)
- **Docker Compose** (v2.0 or higher) - [Install Docker Compose](https://docs.docker.com/compose/install/)
- **Git** - [Install Git](https://git-scm.com/downloads)

### System Requirements
- **OS**: Linux, macOS, or Windows with WSL2
- **RAM**: Minimum 4GB, Recommended 8GB+
- **Storage**: At least 2GB free space
- **Ports**: 8000, 9000, and 3307 should be available

### Verify Installation
```bash
docker --version          # Should show v20.10+
docker compose version    # Should show v2.0+
git --version            # Any recent version
```

## 🚀 Quick Start

### 1. Clone the Repository
```bash
git clone <your-repository-url>
cd urace-project
```

### 2. Run the Setup Script
```bash
./setup.sh
```

### 3. Choose Setup Option
The script will present you with options:
- **Option 1**: Full setup (recommended for first time)
- **Option 2**: Start containers only
- **Option 3**: Stop containers
- **Option 4**: Restart frontend & backend
- **Option 5**: Production deployment checklist
- **Option 6**: Troubleshooting guide

### 4. Access Your Application
- **Frontend (Laravel)**: http://localhost:9000
- **Backend (Django)**: http://localhost:8000
- **Database**: localhost:3307 (MySQL)

## 📁 Project Structure

```
urace_full/
├── setup.sh                 # Main setup script
├── docker-compose.yml       # Docker services configuration
├── README.md                # This file
├── frontend/                # Laravel application
│   ├── .env                 # Laravel environment config
│   ├── .env.example         # Laravel environment template
│   ├── composer.json        # PHP dependencies
│   ├── package.json         # Node.js dependencies
│   └── ...                  # Laravel files
├── backend/                 # Django application
│   ├── manage.py           # Django management script
│   ├── requirements.txt    # Python dependencies
│   ├── settings.py         # Django settings
│   └── ...                 # Django files
└── database/               # Database files and backups
```

## ⚙️ Configuration

### Critical Configuration Files

#### 1. Laravel Configuration (`frontend/.env`)
```env
# Application
APP_NAME=URACE
APP_ENV=local
APP_DEBUG=true
APP_URL=http://localhost:9000

# 🚨 CRITICAL: Backend Connection
PYTHON_BACKEND_URL=http://backend:8000/api/process/

#### 2. Django Configuration (`backend/settings.py`)
```python
# 🚨 CRITICAL: Allowed Hosts
ALLOWED_HOSTS = ['localhost', '127.0.0.1', 'backend']

# CORS Settings
CORS_ALLOWED_ORIGINS = [
    "http://localhost:9000",
    "http://127.0.0.1:9000",
]
CORS_ALLOW_CREDENTIALS = True

# Database
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.mysql',
        'NAME': 'urace_db',
        'USER': 'user',
        'PASSWORD': 'password',
        'HOST': 'db',
        'PORT': '3306',
    }
}
```

### Environment-Specific URLs

| Environment | Laravel PYTHON_BACKEND_URL | Django ALLOWED_HOSTS |
|-------------|---------------------------|---------------------|
| **Development** | `http://backend:8000/api/process/` | `['localhost', '127.0.0.1', 'backend']` |
| **Production** | `https://api.yourdomain.com/api/process/` | `['yourdomain.com', 'www.yourdomain.com']` |

## 🛠️ Development

### Common Commands

#### Docker Management
```bash
# Start all services
docker compose up -d

# Stop all services
docker compose down

# View logs
docker compose logs -f                # All services
docker compose logs -f backend        # Django only
docker compose logs -f frontend       # Laravel only

# Restart specific service
docker compose restart backend
docker compose restart frontend

# Access container shell
docker compose exec backend bash
docker compose exec frontend bash
```

#### Laravel Commands
```bash
# Generate application key
docker compose exec frontend php artisan key:generate

# Run migrations
docker compose exec frontend php artisan migrate

# Clear caches
docker compose exec frontend php artisan config:clear
docker compose exec frontend php artisan route:clear
docker compose exec frontend php artisan view:clear

# Install dependencies
docker compose exec frontend composer install
docker compose exec frontend npm install
```

#### Django Commands
```bash
# Run migrations
docker compose exec backend python manage.py migrate

# Create superuser
docker compose exec backend python manage.py createsuperuser

# Collect static files (production)
docker compose exec backend python manage.py collectstatic

# Django shell
docker compose exec backend python manage.py shell
```

### Development Workflow

1. **Make code changes** in your preferred editor
2. **Changes are automatically reflected** (volumes are mounted)
3. **For dependency changes**:
   - PHP: `docker compose exec frontend composer install`
   - Node.js: `docker compose exec frontend npm install`
   - Python: `docker compose restart backend`
4. **For database changes**: Run migrations in respective frameworks

## 🏭 Production Deployment

### Pre-Deployment Checklist

Run the setup script with option 5 for a complete checklist, or manually verify:

#### 🔐 Security Settings
- [ ] Laravel: `APP_ENV=production`, `APP_DEBUG=false`
- [ ] Django: `DEBUG = False`
- [ ] Strong passwords and API keys
- [ ] SSL certificates configured

#### 🌐 Network Configuration
- [ ] Django `ALLOWED_HOSTS` updated with production domains
- [ ] Laravel `PYTHON_BACKEND_URL` updated with production backend URL
- [ ] CORS settings configured for production domains
- [ ] Firewall rules configured (ports 80, 443)

#### 🗄️ Database & Storage
- [ ] Production database configured (PostgreSQL/MySQL)
- [ ] Database backups automated
- [ ] File storage permissions set
- [ ] Static files properly served

#### ⚡ Performance Optimization
- [ ] Laravel caches: `config:cache`, `route:cache`, `view:cache`
- [ ] Django: `collectstatic` run
- [ ] Assets compiled and minified
- [ ] Database indexes optimized

### Production Environment Variables

#### Laravel Production `.env`
```env
APP_ENV=production
APP_DEBUG=false
APP_URL=https://yourdomain.com
PYTHON_BACKEND_URL=https://api.yourdomain.com/api/process/

# Production Database
DB_HOST=your-production-db-host
DB_PASSWORD=strong-secure-password
```

#### Django Production Settings
```python
DEBUG = False
ALLOWED_HOSTS = ['yourdomain.com', 'api.yourdomain.com']

# Production Database
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': 'production_db',
        'USER': 'production_user',
        'PASSWORD': 'strong-secure-password',
        'HOST': 'production-db-host',
        'PORT': '5432',
    }
}
```

## 🐛 Troubleshooting

### Quick Diagnostic Commands

```bash
# Check container status
docker compose ps

# View recent logs
docker compose logs --tail=50 backend
docker compose logs --tail=50 frontend

# Follow real-time logs
docker compose logs -f backend
```

### Common Issues & Solutions

#### ❌ Frontend Can't Connect to Backend
**Symptoms**: API calls fail, "Connection refused" errors

**Debug**:
```bash
docker compose logs -f frontend
docker compose exec frontend cat .env | grep PYTHON_BACKEND_URL
```

**Solutions**:
```bash
# Fix .env file
echo 'PYTHON_BACKEND_URL=http://backend:8000/api/process/' >> frontend/.env
docker compose restart frontend
```

#### ❌ Django ALLOWED_HOSTS Error
**Symptoms**: "DisallowedHost" error in Django logs

**Debug**:
```bash
docker compose logs -f backend
```

**Solution**: Edit `backend/settings.py`:
```python
ALLOWED_HOSTS = ['localhost', '127.0.0.1', 'backend', '*']  # Add '*' for testing only
```

#### ❌ Database Connection Failed
**Symptoms**: Database connection errors in logs

**Debug**:
```bash
docker compose logs -f db
docker compose exec db mysql -uuser -ppassword -e 'SELECT 1'
```

**Solutions**:
```bash
docker compose restart db
# Wait 30 seconds, then:
docker compose restart frontend backend
```

#### ❌ Permission Denied Errors
**Symptoms**: File permission errors in logs

**Solutions**:
```bash
sudo chown -R $(id -u):$(id -g) backend/ frontend/
chmod -R 755 backend/ frontend/
docker compose restart frontend backend
```

#### ❌ Port Already in Use
**Symptoms**: "Port is already allocated" error

**Debug**:
```bash
sudo netstat -tulpn | grep :9000
sudo netstat -tulpn | grep :8000
```

**Solutions**:
```bash
docker compose down
sudo kill -9 [PID]  # Kill process using the port
# Or change ports in docker-compose.yml
```

### Nuclear Reset (Last Resort)
```bash
docker compose down -v --remove-orphans
docker system prune -af
docker volume prune -f
# Then re-run setup.sh
```

### Health Check Script
Create `health-check.sh`:
```bash
#!/bin/bash
echo "🏥 URACE Health Check"
echo "Containers:" && docker compose ps
echo -n "Frontend: " && curl -s -o /dev/null -w '%{http_code}' http://localhost:9000
echo -n "Backend: " && curl -s -o /dev/null -w '%{http_code}' http://localhost:8000
echo -n "Database: " && docker compose exec -T db mysql -uuser -ppassword -e 'SELECT 1' &>/dev/null && echo 'OK' || echo 'FAIL'
```

## 📚 API Documentation

### Backend Endpoints (Django)
- **Base URL**: http://localhost:8000 (development)
- **Admin Panel**: http://localhost:8000/admin
- **API Base**: http://localhost:8000/api/

### Frontend Routes (Laravel)
- **Base URL**: http://localhost:9000 (development)
- **Dashboard**: http://localhost:9000/dashboard
- **API Routes**: http://localhost:9000/api/

### Testing API Communication
```bash
# Test Django backend directly
curl -X GET http://localhost:8000/api/process/

# Test Laravel frontend
curl -X GET http://localhost:9000/

# Test Laravel to Django communication
docker compose exec frontend php artisan tinker
# Then in tinker:
# $response = Http::get('http://backend:8000/api/process/');
# echo $response->body();
```

## 🤝 Contributing

### Development Setup
1. Fork the repository
2. Create a feature branch: `git checkout -b feature-name`
3. Run `./setup.sh` for development environment
4. Make your changes
5. Test thoroughly using the troubleshooting guide
6. Submit a pull request

### Code Style
- **Laravel**: Follow PSR-12 standards
- **Django**: Follow PEP 8 guidelines
- **JavaScript**: Use ESLint configuration
- **Docker**: Use multi-stage builds for optimization

### Testing
```bash
# Laravel tests
docker compose exec frontend php artisan test

# Django tests
docker compose exec backend python manage.py test
```

## 📞 Support

### Getting Help
1. **Check this README** for common solutions
2. **Run troubleshooting**: `./setup.sh` → Option 6
3. **Check logs**: `docker compose logs -f [service]`
4. **Review configuration** files for typos
5. **Search issues** in the repository

### Reporting Issues
When reporting issues, please include:
- Operating system and version
- Docker and Docker Compose versions
- Full error logs: `docker compose logs`
- Steps to reproduce the issue
- Configuration files (remove sensitive data)

### Resources
- [Docker Documentation](https://docs.docker.com/)
- [Laravel Documentation](https://laravel.com/docs)
- [Django Documentation](https://docs.djangoproject.com/)
- [MySQL Documentation](https://dev.mysql.com/doc/)

---

## 📝 License

[Add your license information here]

## 🎉 Acknowledgments

- Laravel Framework
- Django Framework
- Docker Community
- Contributors and maintainers

---

**Happy coding! 🚀**

> **Pro Tip**: Keep the setup script and this README handy - they contain everything you need for smooth development and deployment!