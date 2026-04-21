# 🔄 Updating Your Live Application

Follow these steps to deploy new changes to your production server with minimal downtime.

---

## 1. Pull Latest Code
From your production server's project folder:

```bash
git pull origin main
```

---

## 2. Rebuild and Restart
Build the new images and restart the containers:

```bash
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build
```
*Docker will only rebuild stages that have changed, making this very fast!*

---

## 3. Run Post-Deployment Commands
If you've added new features, you likely need to update your database:

```bash
# Run migrations for any new database changes
docker compose exec app php artisan migrate --force

# Clear and re-cache (if necessary)
docker compose exec app php artisan optimize
```

---

## 4. Troubleshooting Updates
If your app isn't showing the latest changes, check the container status:

```bash
# Check running containers
docker compose ps

# View the last 50 logs of the app
docker compose logs app --tail=50
```

---

## 🛑 Rollback (If something goes wrong)
If the update breaks your site, you can quickly roll back to the previous version:

```bash
# Revert to the last Git commit
git checkout HEAD^

# Rebuild with the previous code
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build
```
