# 🚀 Mini Store - Deployment Guide

This guide covers deploying the Mini Store e-commerce platform to production.

## Prerequisites

- Ruby 3.0.1
- MySQL 5.7+ or 8.0
- Node.js 12+ and Yarn
- Web server (Nginx recommended)
- SSL certificate for HTTPS

## Production Environment Setup

### 1. Server Preparation

```bash
# Update system packages
sudo apt update && sudo apt upgrade -y

# Install Ruby dependencies
sudo apt install -y build-essential libssl-dev libreadline-dev zlib1g-dev

# Install MySQL
sudo apt install -y mysql-server mysql-client libmysqlclient-dev

# Install Node.js and Yarn
curl -fsSL https://deb.nodesource.com/setup_16.x | sudo -E bash -
sudo apt install -y nodejs
npm install -g yarn

# Install Nginx
sudo apt install -y nginx
```

### 2. Application Deployment

```bash
# Clone repository
cd /var/www
sudo git clone <repository-url> mini_store
cd mini_store

# Install dependencies
bundle install --deployment --without development test
yarn install --production

# Set up environment
cp .env.example .env
nano .env  # Edit with production values
```

### 3. Environment Variables

Create `.env` file with:

```bash
# Database
DATABASE_URL=mysql2://ministore_user:secure_password@localhost/ministore_production

# Rails
RAILS_ENV=production
RAILS_SERVE_STATIC_FILES=true
SECRET_KEY_BASE=<run: bundle exec rails secret>

# Admin (for seeds)
ADMIN_EMAIL=admin@yourdomain.com
ADMIN_PASSWORD=<secure-password>

# Optional: Rate Limiting
RACK_ATTACK_THROTTLE_LIMIT=300
RACK_ATTACK_THROTTLE_PERIOD=300
```

### 4. Database Setup

```bash
# Create database user
mysql -u root -p
```

```sql
CREATE DATABASE ministore_production CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'ministore_user'@'localhost' IDENTIFIED BY 'secure_password';
GRANT ALL PRIVILEGES ON ministore_production.* TO 'ministore_user'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

```bash
# Run migrations
RAILS_ENV=production bundle exec rails db:migrate

# Load seed data
RAILS_ENV=production bundle exec rails db:seed
```

### 5. Assets Compilation

```bash
# Precompile assets
RAILS_ENV=production bundle exec rails assets:precompile

# Verify assets
ls -la public/assets/
```

### 6. Nginx Configuration

Create `/etc/nginx/sites-available/ministore`:

```nginx
upstream ministore {
    server unix:/var/www/mini_store/tmp/sockets/puma.sock fail_timeout=0;
}

server {
    listen 80;
    server_name yourdomain.com www.yourdomain.com;
    
    # Redirect to HTTPS
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name yourdomain.com www.yourdomain.com;

    root /var/www/mini_store/public;

    # SSL certificates
    ssl_certificate /etc/letsencrypt/live/yourdomain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/yourdomain.com/privkey.pem;

    # SSL configuration
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;

    # Security headers
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;

    # Logs
    access_log /var/log/nginx/ministore_access.log;
    error_log /var/log/nginx/ministore_error.log;

    # Static assets
    location ~ ^/(assets|packs)/ {
        expires 1y;
        add_header Cache-Control "public, immutable";
        gzip_static on;
        try_files $uri =404;
    }

    # Application
    location / {
        proxy_pass http://ministore;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_redirect off;

        # Timeouts
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # Health check
    location /health {
        access_log off;
        return 200 "OK";
    }

    # Block access to hidden files
    location ~ /\. {
        deny all;
    }

    # File upload limit
    client_max_body_size 10M;
}
```

Enable site:

```bash
sudo ln -s /etc/nginx/sites-available/ministore /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

### 7. SSL Certificate (Let's Encrypt)

```bash
# Install Certbot
sudo apt install -y certbot python3-certbot-nginx

# Obtain certificate
sudo certbot --nginx -d yourdomain.com -d www.yourdomain.com

# Test auto-renewal
sudo certbot renew --dry-run
```

### 8. Puma Configuration

Create `config/puma/production.rb`:

```ruby
# Puma configuration for production

# Number of worker processes
workers ENV.fetch("WEB_CONCURRENCY") { 2 }

# Threads per worker
threads_count = ENV.fetch("RAILS_MAX_THREADS") { 5 }
threads threads_count, threads_count

# Preload app for memory efficiency
preload_app!

# Socket configuration
bind "unix:///var/www/mini_store/tmp/sockets/puma.sock"

# Process ID file
pidfile "/var/www/mini_store/tmp/pids/puma.pid"
state_path "/var/www/mini_store/tmp/pids/puma.state"

# Logs
stdout_redirect '/var/www/mini_store/log/puma.stdout.log',
                '/var/www/mini_store/log/puma.stderr.log',
                true

# Daemonize
daemonize true

# Worker timeout
worker_timeout 30

# On worker boot
on_worker_boot do
  ActiveRecord::Base.establish_connection if defined?(ActiveRecord)
end

# Allow puma to be restarted by `rails restart` command
plugin :tmp_restart
```

### 9. Systemd Service

Create `/etc/systemd/system/ministore.service`:

```ini
[Unit]
Description=Mini Store Puma Server
After=network.target mysql.service

[Service]
Type=simple
User=www-data
Group=www-data
WorkingDirectory=/var/www/mini_store
Environment=RAILS_ENV=production
EnvironmentFile=/var/www/mini_store/.env

ExecStart=/usr/local/bin/bundle exec puma -C config/puma/production.rb
ExecReload=/bin/kill -USR1 $MAINPID
ExecStop=/bin/kill -TERM $MAINPID

Restart=always
RestartSec=10

StandardOutput=append:/var/www/mini_store/log/puma.stdout.log
StandardError=append:/var/www/mini_store/log/puma.stderr.log

[Install]
WantedBy=multi-user.target
```

Enable and start service:

```bash
# Set permissions
sudo chown -R www-data:www-data /var/www/mini_store

# Create required directories
mkdir -p tmp/pids tmp/sockets log

# Reload systemd
sudo systemctl daemon-reload

# Enable service
sudo systemctl enable ministore

# Start service
sudo systemctl start ministore

# Check status
sudo systemctl status ministore
```

### 10. Backup Configuration

Create backup script `/usr/local/bin/backup-ministore.sh`:

```bash
#!/bin/bash

BACKUP_DIR="/var/backups/ministore"
DATE=$(date +%Y%m%d_%H%M%S)
DB_NAME="ministore_production"
DB_USER="ministore_user"
DB_PASS="secure_password"

# Create backup directory
mkdir -p $BACKUP_DIR

# Database backup
mysqldump -u$DB_USER -p$DB_PASS $DB_NAME | gzip > $BACKUP_DIR/db_$DATE.sql.gz

# Application backup (uploaded files if any)
tar -czf $BACKUP_DIR/files_$DATE.tar.gz /var/www/mini_store/storage

# Keep only last 30 days
find $BACKUP_DIR -type f -mtime +30 -delete

echo "Backup completed: $DATE"
```

Make executable and schedule:

```bash
sudo chmod +x /usr/local/bin/backup-ministore.sh

# Add to crontab (daily at 2 AM)
sudo crontab -e
```

Add line:
```
0 2 * * * /usr/local/bin/backup-ministore.sh >> /var/log/ministore-backup.log 2>&1
```

## Monitoring & Maintenance

### Health Checks

```bash
# Check application status
sudo systemctl status ministore

# View logs
tail -f /var/www/mini_store/log/production.log
tail -f /var/www/mini_store/log/puma.stdout.log

# Check Nginx
sudo systemctl status nginx
tail -f /var/log/nginx/ministore_access.log
```

### Performance Monitoring

```bash
# Database connections
mysql -u ministore_user -p -e "SHOW PROCESSLIST;"

# Disk usage
df -h

# Memory usage
free -m

# CPU usage
top
```

### Application Updates

```bash
cd /var/www/mini_store

# Pull latest code
sudo -u www-data git pull origin main

# Install dependencies
bundle install --deployment --without development test
yarn install --production

# Run migrations
RAILS_ENV=production bundle exec rails db:migrate

# Precompile assets
RAILS_ENV=production bundle exec rails assets:precompile

# Restart application
sudo systemctl restart ministore

# Verify
sudo systemctl status ministore
```

## Security Checklist

- [x] HTTPS/TLS enabled with valid certificate
- [x] Strong SECRET_KEY_BASE generated
- [x] Database credentials secured
- [x] File permissions properly set (www-data)
- [x] Security headers configured in Nginx
- [x] Rate limiting enabled (Rack::Attack)
- [x] Database backups automated
- [x] Firewall configured (UFW or iptables)
- [x] SSH key-based authentication
- [x] Regular security updates scheduled

### Firewall Setup (UFW)

```bash
# Enable UFW
sudo ufw enable

# Allow SSH
sudo ufw allow 22/tcp

# Allow HTTP/HTTPS
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp

# Check status
sudo ufw status
```

## Troubleshooting

### Application won't start

```bash
# Check logs
tail -f /var/www/mini_store/log/production.log
tail -f /var/www/mini_store/log/puma.stderr.log

# Check permissions
ls -la /var/www/mini_store

# Check database connection
RAILS_ENV=production bundle exec rails db:migrate:status
```

### 502 Bad Gateway

```bash
# Check Puma socket
ls -la /var/www/mini_store/tmp/sockets/

# Restart Puma
sudo systemctl restart ministore

# Check Nginx configuration
sudo nginx -t
```

### High memory usage

```bash
# Check worker count in puma.rb
# Reduce WEB_CONCURRENCY if needed

# Restart application
sudo systemctl restart ministore
```

### Database connection errors

```bash
# Check MySQL status
sudo systemctl status mysql

# Test connection
mysql -u ministore_user -p ministore_production

# Check connection pool in config/database.yml
```

## Performance Tuning

### MySQL Optimization

Edit `/etc/mysql/mysql.conf.d/mysqld.cnf`:

```ini
[mysqld]
# InnoDB settings
innodb_buffer_pool_size = 1G
innodb_log_file_size = 256M
innodb_flush_method = O_DIRECT

# Query cache (if MySQL 5.7)
query_cache_type = 1
query_cache_size = 256M

# Connection settings
max_connections = 200
wait_timeout = 300
```

Restart MySQL:
```bash
sudo systemctl restart mysql
```

### Puma Tuning

Adjust `config/puma/production.rb`:

```ruby
# For 2GB RAM server
workers 2
threads 2, 5

# For 4GB RAM server
workers 4
threads 2, 5

# For 8GB RAM server
workers 6
threads 3, 5
```

## Rollback Procedure

```bash
# Stop application
sudo systemctl stop ministore

# Revert to previous commit
cd /var/www/mini_store
sudo -u www-data git reset --hard <previous-commit>

# Rollback database
RAILS_ENV=production bundle exec rails db:rollback STEP=1

# Restart application
sudo systemctl start ministore
```

## Contact & Support

For deployment issues:
1. Check logs in `/var/www/mini_store/log/`
2. Check Nginx logs in `/var/log/nginx/`
3. Review systemd logs: `journalctl -u ministore`

---

**Deployment Status Checklist:**

- [ ] Server prepared and secured
- [ ] Application deployed
- [ ] Database created and migrated
- [ ] Environment variables configured
- [ ] Assets precompiled
- [ ] Nginx configured and tested
- [ ] SSL certificate installed
- [ ] Puma service running
- [ ] Backups configured
- [ ] Monitoring set up
- [ ] Security hardened
- [ ] Health checks passing
- [ ] Domain DNS configured
- [ ] Application accessible via HTTPS

**Good luck with your deployment! 🚀**
