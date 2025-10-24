#!/bin/bash
set -e
set -o pipefail

echo "🚀 URACE Docker Tool"

echo ""
echo "🚨 ================================== PRODUCTION DEPLOYMENT NOTICE ================================== 🚨"
echo "📢 CRITICAL: Before deploying to production, ensure you have configured:"
echo ""
echo "🔐 SECURITY & AUTHENTICATION:"
echo "   • Laravel .env: APP_DEBUG=false, APP_ENV=production"
echo "   • Django settings.py: DEBUG = False"
echo "   • Strong APP_KEY in Laravel .env (run: php artisan key:generate)"
echo "   • Secure database passwords"
echo "   • JWT secrets and API keys"
echo ""
echo "🌐 NETWORK & CONNECTIVITY:"
echo "   • Django ALLOWED_HOSTS = ['your-domain.com', 'your-server-ip', 'backend']"
echo "   • Laravel PYTHON_BACKEND_URL = 'https://your-backend-domain.com/api/process/'"
echo "   • CORS settings in Django for your frontend domain"
echo "   • Proper SSL certificates (Let's Encrypt recommended)"
echo ""
echo "📊 DATABASE & STORAGE:"
echo "   • Production database configuration (MySQL recommended)"
echo "   • Database backups and migration strategy"
echo "   • File storage permissions and backup strategy"
echo "   • Redis/cache configuration for performance"
echo ""
echo "🛡️ SERVER & INFRASTRUCTURE:"
echo "   • Reverse proxy (Nginx/Apache) configuration"
echo "   • Firewall rules (only necessary ports open)"
echo "   • Resource limits and monitoring"
echo "   • Log rotation and error tracking"
echo ""
echo "⚡ PERFORMANCE & OPTIMIZATION:"
echo "   • Laravel config:cache, route:cache, view:cache"
echo "   • Django static files collection (collectstatic)"
echo "   • Asset compilation and minification"
echo "   • Database indexing and query optimization"
echo ""
echo "🚨 ================================================================================================= 🚨"
echo ""

install_docker() {
  echo "🔧 Installing Docker and Docker Compose..."
  # Update packages
  sudo apt-get update -y
  # Install prerequisites
  sudo apt-get install -y ca-certificates curl gnupg lsb-release
  # Add Docker's official GPG key
  sudo mkdir -p /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
  # Set up the repository
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
  # Update and install Docker
  sudo apt-get update -y
  sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin
  # Install Docker Compose plugin if not available
  sudo apt-get install -y docker-compose-plugin
  # Start and enable Docker service
  sudo systemctl start docker
  sudo systemctl enable docker
  # Add current user to docker group (requires relogin)
  sudo usermod -aG docker $USER
  echo "✅ Docker installed. Please log out and log back in for group changes to take effect, then rerun this script."
  echo "   (Alternatively, run 'newgrp docker' in this terminal for immediate effect.)"
  exit 0  # Exit to allow relogin
}

# Ensure Docker & Compose are installed
if ! command -v docker &> /dev/null; then
  echo "❌ Docker not found."
  read -p "Install Docker automatically (Ubuntu/Debian only)? (Y/n): " install_choice
  if [[ "$install_choice" =~ ^[Yy]$ ]] || [[ -z "$install_choice" ]]; then
    install_docker
  else
    echo "❌ Docker is required. Please install manually: https://docs.docker.com/engine/install/ubuntu/"
    exit 1
  fi
fi

if ! docker compose version &> /dev/null; then
  echo "❌ Docker Compose v2 not found."
  read -p "Install Docker Compose plugin automatically? (Y/n): " install_choice
  if [[ "$install_choice" =~ ^[Yy]$ ]] || [[ -z "$install_choice" ]]; then
    sudo apt-get update -y
    sudo apt-get install -y docker-compose-plugin
    if ! docker compose version &> /dev/null; then
      echo "❌ Installation failed. Please install manually."
      exit 1
    fi
    echo "✅ Docker Compose installed."
  else
    echo "❌ Docker Compose is required. Please install manually: https://docs.docker.com/compose/install/linux/"
    exit 1
  fi
fi

# Function to show status
show_status() {
  echo "📊 Container Status:"
  docker compose ps
  echo ""
}

# Function to show logs
show_logs() {
  echo "📋 Available services: frontend, backend, db, adminer"
  read -p "Which service logs to view? (all/frontend/backend/db/adminer): " log_service
  case $log_service in
    "all"|"")
      echo "📋 Showing logs for all services..."
      docker compose logs --tail=50 -f
      ;;
    "frontend"|"backend"|"db"|"adminer")
      echo "📋 Showing logs for $log_service..."
      docker compose logs --tail=50 -f $log_service
      ;;
    *)
      echo "❌ Invalid service. Available: frontend, backend, db, adminer"
      ;;
  esac
}

# Function to access shell
shell_access() {
  echo "🐚 Available services: frontend, backend, db"
  read -p "Which container to access? (frontend/backend/db): " shell_service
  case $shell_service in
    "frontend"|"backend")
      echo "🐚 Accessing $shell_service container..."
      docker compose exec $shell_service bash
      ;;
    "db")
      echo "🐚 Accessing MySQL database..."
      docker compose exec db mysql -u${MYSQL_USER:-user} -p${MYSQL_PASSWORD:-password}
      ;;
    *)
      echo "❌ Invalid service. Available: frontend, backend, db"
      ;;
  esac
}

# Main menu function
show_menu() {
  echo "📋 Choose your Docker operation:"
  echo ""
  echo "🔄 SETUP OPTIONS:"
  echo "   1. Fresh Setup    - Complete first-time setup (directories, .env, migrations)"
  echo "   6. Clean & Rebuild - Nuclear option: Remove everything and start fresh"
  echo ""
  echo "🎛️ CONTROL OPTIONS:"
  echo "   2. Start          - Start all Docker containers"
  echo "   3. Stop           - Stop all Docker containers"
  echo "   4. Restart        - Restart all services"
  echo "   5. Restart App    - Restart only frontend & backend"
  echo "   10. Rebuild Frontend - Rebuild frontend container"
  echo "   11. Rebuild Backend  - Rebuild backend container"
  echo ""
  echo "🔧 MAINTENANCE OPTIONS:"
  echo "   7. View Logs      - Show container logs"
  echo "   8. Status         - Check container status"
  echo "   9. Shell Access   - Access container shell"
  echo "   0. Exit           - Exit this script"
  echo ""
}

# Main execution loop
while true; do
  show_menu
  read -p "Choose an option [0-11]: " main_choice

  case $main_choice in
    "2")
      echo "🔼 Starting Docker containers..."
      docker compose up -d
      echo "✅ Containers started."
      show_status
      ;;
    "3")
      echo "⏹️ Stopping Docker containers..."
      docker compose down
      echo "✅ Containers stopped."
      ;;
    "4")
      echo "🔁 Restarting all services..."
      docker compose restart
      echo "✅ All services restarted."
      show_status
      ;;
    "5")
      echo "🔁 Restarting frontend & backend only..."
      docker compose restart frontend backend
      echo "✅ Frontend and backend containers restarted (DB untouched)."
      show_status
      ;;
    "6")
      echo "🧨 WARNING: This will remove ALL containers, volumes, and images!"
      read -p "⚠️ Type 'CONFIRM' to continue: " confirmation
      if [[ "$confirmation" == "CONFIRM" ]]; then
        echo "🧨 Removing containers, volumes, images..."
        docker compose down -v --remove-orphans
        docker image prune -af
        docker volume prune -f
        echo "✅ Docker environment completely cleaned."
        echo "💡 You can now run option 1 for fresh setup."
      else
        echo "❌ Operation cancelled."
      fi
      ;;
    "7")
      show_logs
      ;;
    "8")
      show_status
      ;;
    "9")
      shell_access
      ;;
    "10")
      echo "🏗️ Rebuilding frontend container..."
      docker compose up -d --build --no-deps frontend
      echo "✅ Frontend container rebuilt."
      show_status
      ;;
    "11")
      echo "🏗️ Rebuilding backend container..."
      docker compose up -d --build --no-deps backend
      echo "✅ Backend container rebuilt."
      show_status
      ;;
    "0")
      echo "👋 Goodbye!"
      exit 0
      ;;
    "1")
      break  # Continue to full setup
      ;;
    *)
      echo "❌ Invalid choice. Please select 0-11."
      continue
      ;;
  esac
  
  echo ""
  read -p "Press Enter to return to main menu..."
  echo ""
done

echo "🧼 Proceeding with fresh setup..."

# === Fresh setup starts here ===

# Ask about Docker reset for fresh setup
clear_all="N"
confirmation=""
if [ -f docker-compose.yml ] && docker compose ps -q &> /dev/null; then
  echo "⚠️ Docker containers already exist."
  read -p "Clear all containers, volumes, and images? (y/N): " clear_all
  if [[ "$clear_all" =~ ^[Yy]$ ]]; then
    read -p "⚠️ Type 'CONFIRM' to continue: " confirmation
  fi
fi

# Laravel-specific choices
generate_key="Y"
link_storage="Y"
run_migrations="Y"
seed_laravel="N"

echo ""
echo "🔧 Laravel Configuration:"
read -p "Generate Laravel app key? (Y/n): " generate_key
read -p "Run Laravel storage:link? (Y/n): " link_storage
read -p "Run Laravel migrations? (Y/n): " run_migrations
if [[ "$run_migrations" =~ ^[Yy]$ ]]; then
  read -p "Seed Laravel DB after migration? (y/N): " seed_laravel
fi

# Confirm summary
echo -e "\n📝 Setup Summary:"
[[ "$clear_all" =~ ^[Yy]$ ]] && echo "- Docker: RESET (confirmation = $confirmation)" || echo "- Docker: Keep existing containers"
echo "- Laravel: Key = $generate_key | Storage link = $link_storage | Migrate = $run_migrations | Seed = $seed_laravel"
read -p "Proceed with fresh setup? (y/N): " proceed
[[ ! "$proceed" =~ ^[Yy]$ ]] && echo "❌ Setup aborted." && exit 1

# Validate confirmation
if [[ "$clear_all" =~ ^[Yy]$ ]] && [[ "$confirmation" != "CONFIRM" ]]; then
  echo "⚠️ Reset skipped — invalid confirmation."
  clear_all="N"
fi

# Docker reset
if [[ "$clear_all" =~ ^[Yy]$ ]]; then
  echo "🧨 Removing containers, volumes, images..."
  docker compose down -v --remove-orphans
  docker image prune -af
  echo "✅ Docker environment cleaned."
fi

# Create dirs (only if not guaranteed by Dockerfile)
echo "📁 Ensuring directories..."
mkdir -p frontend/storage/app/public frontend/storage/framework/{cache,sessions,views} frontend/bootstrap/cache

# Laravel .env
if [ ! -f frontend/.env ]; then
  echo "📝 Creating Laravel .env"
  [ -f frontend/.env.example ] && cp frontend/.env.example frontend/.env || echo "⚠️ .env.example missing!"
else
  echo "✅ Laravel .env exists"
fi

# Permissions
chown -R "$(id -u):$(id -g)" frontend/ || true
chmod -R 755 frontend/

# Start Docker
echo "🚀 Starting Docker containers..."
docker compose up -d --build

# Rely on Docker Compose healthchecks for service readiness

# Django migrations
echo "🔧 Running Django migrations..."
for app in contenttypes auth sessions admin documents; do
  docker compose exec -T backend python manage.py migrate $app --noinput || {
    echo "❌ Migration failed: $app"
    docker compose logs backend
    exit 1
  }
done
docker compose exec -T backend python manage.py migrate --noinput

# Laravel setup steps
[[ "$generate_key" =~ ^[Yy]$ ]] && echo "🔐 Laravel key..." && docker compose exec frontend php artisan key:generate
[[ "$link_storage" =~ ^[Yy]$ ]] && echo "🔗 Laravel storage:link..." && docker compose exec frontend php artisan storage:link
[[ "$run_migrations" =~ ^[Yy]$ ]] && echo "📦 Laravel migrations..." && docker compose exec frontend php artisan migrate
[[ "$seed_laravel" =~ ^[Yy]$ ]] && echo "🌱 Laravel DB seeding..." && docker compose exec frontend php artisan db:seed

echo ""
echo "✅ ========================= URACE SETUP COMPLETE! ========================="
echo ""
echo "🌐 Application URLs:"
echo "   Frontend (Laravel): http://localhost:9000"
echo "   Backend (Django):   http://localhost:8000"
echo "   Database (MySQL):   localhost:3307"
echo "   Adminer:            http://localhost:8080"
echo ""
echo "🔧 Next Steps:"
echo "   1. Visit http://localhost:9000 to test the frontend"
echo "   2. Check http://localhost:8000/admin for Django admin"
echo "   3. Test API communication between Laravel and Django"
echo "   4. Run './setup.sh' again for maintenance options"
echo ""
show_status

echo ""
echo "🐛 ======================= TROUBLESHOOTING GUIDE ======================="
echo ""
echo "❌ IF SERVICES NOT WORKING PROPERLY, TRY THESE DEBUG STEPS:"
echo ""
echo "📊 Check Container Status:"
echo "   docker compose ps                    # See all container statuses"
echo "   docker compose top                   # View running processes"
echo ""
echo "📋 View Real-time Logs:"
echo "   docker compose logs -f               # All services (follow mode)"
echo "   docker compose logs -f backend       # Django backend only"
echo "   docker compose logs -f frontend      # Laravel frontend only"
echo "   docker compose logs -f db            # MySQL database only"
echo "   docker compose logs --tail=50 backend # Last 50 lines"
echo ""
echo "🔍 Common Issues & Solutions:"
echo ""
echo "🚫 Issue: Frontend can't reach backend"
echo "   Debug: docker compose logs -f frontend"
echo "   Check: PYTHON_BACKEND_URL in frontend/.env"
echo "   Fix: Should be 'http://backend:8000/api/process/'"
echo ""
echo "🚫 Issue: Django ALLOWED_HOSTS error"
echo "   Debug: docker compose logs -f backend"
echo "   Check: ALLOWED_HOSTS in backend/settings.py"
echo "   Fix: Include ['localhost', '127.0.0.1', 'backend']"
echo ""
echo "🚫 Issue: Database connection failed"
echo "   Debug: docker compose logs -f db"
echo "   Check: Docker network and MySQL status"
echo "   Fix: docker compose restart db"
echo ""
echo "🚫 Issue: Permission denied errors"
echo "   Debug: docker compose logs -f [service]"
echo "   Fix: sudo chown -R $(id -u):$(id -g) frontend/"
echo "   Fix: chmod -R 755 frontend/"
echo ""
echo "🚫 Issue: Port already in use"
echo "   Debug: netstat -tulpn | grep :9000"
echo "   Fix: docker compose down; kill conflicting process"
echo ""
echo "🔧 Container Management Commands:"
echo "   docker compose up -d                 # Start all services"
echo "   docker compose down                  # Stop all services"
echo "   docker compose restart [service]     # Restart specific service"
echo "   docker compose exec [service] bash   # Access container shell"
echo "   docker compose pull                  # Update images"
echo ""
echo "🛠️ Development Commands:"
echo "   # Laravel commands:"
echo "   docker compose exec frontend php artisan migrate:status"
echo "   docker compose exec frontend php artisan route:list"
echo "   docker compose exec frontend php artisan config:clear"
echo ""
echo "   # Django commands:"
echo "   docker compose exec backend python manage.py check"
echo "   docker compose exec backend python manage.py showmigrations"
echo "   docker compose exec backend python manage.py shell"
echo ""
echo "🧹 Clean Reset (Nuclear Option):"
echo "   docker compose down -v --remove-orphans"
echo "   docker system prune -af"
echo "   docker volume prune -f"
echo "   # Then re-run this setup script"
echo ""
echo "📞 Still Having Issues?"
echo "   1. Check if all required files exist (docker-compose.yml, .env, etc.)"
echo "   2. Verify Docker and Docker Compose versions"
echo "   3. Check available disk space and memory"
echo "   4. Review firewall settings (disable temporarily for testing)"
echo "   5. Try running individual services separately to isolate issues"
echo ""
echo "🔍 Health Check Commands:"
echo "   curl http://localhost:9000           # Test Laravel"
echo "   curl http://localhost:8000           # Test Django"
echo "   docker compose exec db mysql -u${MYSQL_USER:-user} -p${MYSQL_PASSWORD:-password} -e 'SELECT 1'"
echo ""
echo "========================================================================================"
echo ""
echo "📋 Quick Commands Reference:"
echo "   • View logs: docker compose logs [service]"
echo "   • Follow logs: docker compose logs -f [service]"
echo "   • Restart service: docker compose restart [service]"
echo "   • Access container: docker compose exec [service] bash"
echo "   • Check status: docker compose ps"
echo "   • Run setup again: ./setup.sh"
echo ""
echo "🚨 PRODUCTION REMINDER:"
echo "   Before deploying to production, ensure all security configurations"
echo "   mentioned in the production notice above are properly set!"
echo ""
echo "🎉 Happy coding!"