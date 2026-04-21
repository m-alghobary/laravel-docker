# 🚀 First-Time Deployment Guide

Follow these steps to deploy your Laravel Docker stack to a fresh Linux VPS for the first time.

---

## 1. Prepare the VPS
SSH into your server and install the necessary tools:

```bash
# Update system and install Docker + Compose
sudo apt update && sudo apt install docker.io docker-compose-v2 git -y
sudo usermod -aG docker $USER
# Log out and log back in for group changes to take effect
```

---

## 2. Clone and Configure
```bash
cd /var/www
git clone <your-repo-url> app
cd app

# Setup infrastructure environment
cp .env.example .env
nano .env # Set your real production passwords and APP_ENV=production

# Setup Laravel environment
cp app/.env.example app/.env
nano app/.env # Set your APP_KEY and other production keys
```

---

## 3. Build and Start
Build your production-optimized images and start the containers:

```bash
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build
```

---

## 4. Initialize Laravel
Once the containers are running, perform the initial setup:

```bash
# Generate the application key (if not set in app/.env)
docker compose exec app php artisan key:generate

# Run migrations with the force flag
docker compose exec app php artisan migrate --force

# Optional: Seed the database
docker compose exec app php artisan db:seed --force
```

---

## 5. Domain & SSL Setup
Install Nginx on the host to act as a reverse proxy:

```bash
sudo apt install nginx certbot python3-certbot-nginx -y
```

1. Create a config at `/etc/nginx/sites-available/yourdomain.com`.
2. Point it to `proxy_pass http://127.0.0.1:8000;`.
3. Link it: `sudo ln -s /etc/nginx/sites-available/yourdomain.com /etc/nginx/sites-enabled/`.
4. Run Certbot: `sudo certbot --nginx -d yourdomain.com`.

---

## ✅ Deployment Checklist
- [ ] `APP_ENV` is set to `production` in both `.env` files.
- [ ] `APP_DEBUG` is set to `false` in `app/.env`.
- [ ] Database passwords are secure and unique.
- [ ] Port `80` and `443` are open in the VPS firewall (UFW).
