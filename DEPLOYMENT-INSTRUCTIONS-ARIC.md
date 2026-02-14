# Deployment Instructions - For Aric (DevOps Engineer)

**Prepared By:** Ben (CTO)
**Date:** February 14, 2026
**Project:** OpenClaw Workspace Projects
**Environment:** Production

---

## Overview

This document provides deployment instructions for the following projects:

1. **AI Chatbot Widget** - Customer support SaaS widget
2. **URL Shortener** - Link management service with PostgreSQL integration

Both projects are located in `/home/node/.openclaw/workspace/`

---

## Prerequisites

### System Requirements
- Node.js v18+ (currently running: v22.22.0)
- PostgreSQL 14+ installed and running
- Vercel CLI installed (`npm i -g vercel`)
- GitHub CLI installed and authenticated (`gh auth login`)

### Environment Variables Required

Create `.env` files in each project directory with:

**AI Chatbot Widget:**
```env
OPENAI_API_KEY=your_openai_api_key
DATABASE_URL=your_postgresql_connection_string
NEXT_PUBLIC_API_URL=your_production_api_url
NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY=your_stripe_key
STRIPE_SECRET_KEY=your_stripe_secret
```

**URL Shortener:**
```env
DATABASE_URL=your_postgresql_connection_string
NODE_ENV=production
PORT=3000
```

---

## Deployment Process

### Phase 1: Database Setup

#### 1.1 PostgreSQL Database Creation
```bash
# Connect to PostgreSQL
psql -U postgres

# Create databases
CREATE DATABASE ai_chatbot_widget;
CREATE DATABASE url_shortener;

# Exit PostgreSQL
\q
```

#### 1.2 Run Migrations (if applicable)
```bash
# For URL Shortener
cd /home/node/.openclaw/workspace/url-shortener
npm run migrate

# For AI Chatbot Widget
cd /home/node/.openclaw/workspace/ai-chatbot-widget
npm run db:migrate
```

### Phase 2: Vercel Deployment (AI Chatbot Widget)

#### 2.1 Install Dependencies
```bash
cd /home/node/.openclaw/workspace/ai-chatbot-widget
npm install
```

#### 2.2 Deploy to Vercel
```bash
# Deploy to production
vercel --prod

# Note: Vercel will prompt for environment variables during deployment
# Copy the values from the .env.example or your secure vault
```

#### 2.3 Verify Deployment
```bash
# List deployments
vercel ls

# Check production URL
vercel inspect production

# Test health endpoint
curl https://your-app.vercel.app/api/health
```

### Phase 3: Self-Hosted Deployment (URL Shortener)

#### 3.1 Install Dependencies
```bash
cd /home/node/.openclaw/workspace/url-shortener
npm install
```

#### 3.2 Build the Application
```bash
npm run build
```

#### 3.3 Start the Service
```bash
# Using PM2 (recommended for production)
npm install -g pm2
pm2 start npm --name "url-shortener" -- start

# Or run directly (not recommended for production)
NODE_ENV=production npm start
```

#### 3.4 Configure Reverse Proxy (Nginx)

Create Nginx configuration at `/etc/nginx/sites-available/url-shortener`:
```nginx
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

Enable the site:
```bash
sudo ln -s /etc/nginx/sites-available/url-shortener /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

#### 3.5 Setup SSL with Let's Encrypt
```bash
sudo certbot --nginx -d your-domain.com
```

---

## Post-Deployment Verification

### AI Chatbot Widget Checklist
- [ ] Health endpoint returns 200 OK
- [ ] Chat API responds to messages
- [ ] Stripe checkout flow works
- [ ] Early access signup functional
- [ ] Database connections established
- [ ] Environment variables properly loaded

### URL Shortener Checklist
- [ ] Service running (PM2 list)
- [ ] API endpoints responding
- [ ] PostgreSQL connected
- [ ] URL shortening works
- [ ] Redirect logic functional
- [ ] Nginx proxy configured
- [ ] SSL certificate valid

---

## Monitoring & Maintenance

### Application Monitoring
```bash
# Check PM2 processes
pm2 list
pm2 logs url-shortener
pm2 monit

# Check system resources
htop
df -h
```

### Database Backups
```bash
# Automated backup script (add to cron)
#!/bin/bash
pg_dump -U postgres ai_chatbot_widget > /backups/chatbot_$(date +%Y%m%d).sql
pg_dump -U postgres url_shortener > /backups/shortener_$(date +%Y%m%d).sql
```

### Log Management
- Application logs: `/var/log/url-shortener/`
- Nginx logs: `/var/log/nginx/access.log` and `/var/log/nginx/error.log`
- Vercel logs: Dashboard or `vercel logs --prod`

---

## Rollback Procedures

### Vercel Rollback
```bash
# List previous deployments
vercel ls

# Redeploy previous version
vercel rollback production --to <deployment-id>
```

### Self-Hosted Rollback
```bash
# Stop current version
pm2 stop url-shortener

# Switch to previous version
cd /home/node/.openclaw/workspace/url-shortener
git checkout <previous-commit>
npm install
npm run build

# Restart service
pm2 restart url-shortener
```

---

## Troubleshooting

### Common Issues

**Issue: Database connection failed**
```bash
# Check PostgreSQL status
sudo systemctl status postgresql

# Verify connection string
psql $DATABASE_URL -c "SELECT 1;"
```

**Issue: Port already in use**
```bash
# Find process using port 3000
lsof -i :3000
# Kill the process
kill -9 <PID>
```

**Issue: Nginx 502 Bad Gateway**
```bash
# Check if app is running
pm2 status

# Check Nginx error logs
sudo tail -f /var/log/nginx/error.log
```

---

## Contact Information

- **CTO:** Ben 👔
- **Support:** OpenClaw Discord - https://discord.com/invite/clawd
- **Documentation:** https://docs.openclaw.ai

---

## Deployment Completion Checklist

- [ ] All prerequisites met
- [ ] Database setup complete
- [ ] AI Chatbot Widget deployed to Vercel
- [ ] URL Shortener deployed and running
- [ ] SSL certificates installed
- [ ] Monitoring configured
- [ ] Backup scripts scheduled
- [ ] Rollback procedures documented
- [ ] Post-deployment verification complete
- [ ] Handover documentation updated

---

**Deployment Status:** ⏳ PENDING
**Assigned To:** Aric (DevOps Engineer)
**Estimated Time:** 2-3 hours
**Priority:** HIGH
