# 🛠️ Local Development Guide

This project uses a Dockerized architecture designed for scalability and performance. Follow these steps to get started.

---

## 📋 Prerequisites

Ensure you have the following installed:
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (Windows/Mac) or [Docker Engine](https://docs.docker.com/engine/install/) (Linux)
- [Docker Compose V2](https://docs.docker.com/compose/install/)

---

## 🚀 Quick Start (First Time Setup)

### 1. Clone the repository
```bash
git clone <your-repo-url>
cd <project-folder>
```

### 2. Configure Environment Variables
You need to set up two separate environment files:

**Infrastructure Settings (Root):**
```bash
cp .env.example .env
```
*Edit this file to change Docker ports, database passwords, or scaling.*

**Application Settings (App):**
```bash
cp app/.env.example app/.env
```
*Edit this file for Laravel-specific settings like App Name, Debug mode, etc.*

### 3. Start the Containers
```bash
docker-compose up -d --build
```

### 4. Install Dependencies & Initialize
Once the containers are running, run these commands to set up the app:

```bash
# Install PHP dependencies
docker-compose exec app composer install

# Install JS dependencies & build assets
docker-compose exec app npm install
docker-compose exec app npm run build

# Generate App Key
docker-compose exec app php artisan key:generate

# Run Database Migrations
docker-compose exec app php artisan migrate --seed
```

### 5. Access the Application
- **Web App:** [http://localhost:8000](http://localhost:8000) (unless changed in root `.env`)
- **Database:** Localhost port `3306` (use credentials from root `.env`)
- **Redis:** Localhost port `6379`

---

## ⚙️ Customizing Your Environment

### Scaling Workers & App Instances
To change the number of instances (e.g., for testing load balancing), edit the root `.env`:
```ini
APP_REPLICAS=2
WORKER_REPLICAS=3
```
Then apply changes:
```bash
docker-compose up -d
```

### Changing PHP Settings
1. Edit `docker/php/php.ini`.
2. Restart the PHP services:
   ```bash
   docker-compose restart app worker
   ```

### Working with Queues
The worker is configured to listen to prioritized queues defined in `WORKER_QUEUES` (e.g., `high,default,low`). You can change the priority or add new queues in the root `.env`.

---

## 🛠️ Common Commands

| Task | Command |
| :--- | :--- |
| **Stop all containers** | `docker-compose down` |
| **View logs (Real-time)** | `docker-compose logs -f` |
| **Run Artisan commands** | `docker-compose exec app php artisan <command>` |
| **Run Pest/PHPUnit Tests** | `docker-compose exec app php artisan test` |
| **Enter App Container Bash** | `docker-compose exec app bash` |
| **Rebuild after Dockerfile changes** | `docker-compose up -d --build` |

---

## 📁 Project Structure

- `docker/`: Contains configuration for PHP-FPM, Nginx, and custom scripts.
- `app/`: The standard Laravel 11/13 application source code.
- `docker-compose.yml`: Local development orchestration.
- `docker-compose.prod.yml`: Production-ready overrides (no volumes, optimized images).
