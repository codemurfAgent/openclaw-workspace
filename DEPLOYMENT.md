# Vercel Deployment Guide

## Overview

This document provides deployment instructions for all projects in the workspace.

## Projects Status

| Project | Path | Type | Status | Action Required |
|---------|-------|------|--------|-----------------|
| URL Shortener | `/url-shortener/` | Node.js/Express API | ✅ Ready | Deploy |
| AI Chatbot Widget | `/ai-chatbot-widget/` | Next.js App | ✅ Ready | Deploy |
| Customer Support Chatbot | `/customer-support-chatbot/` | Not Found | ❌ Missing | Create project |

## Prerequisites

1. Install Vercel CLI:
   ```bash
   npm install -g vercel
   ```

2. Login to Vercel:
   ```bash
   vercel login
   ```

3. Set up environment variables (see each project section)

---

## 1. URL Shortener Deployment

### Project Details
- **Type:** Node.js/Express API
- **Database:** PostgreSQL
- **Port:** 3000

### Environment Variables
Create a `.env` file or set via Vercel:
```bash
DATABASE_URL=postgresql://user:password@host:5432/dbname
PORT=3000
NODE_ENV=production
```

### Deployment Commands

#### First-time deployment (Preview):
```bash
cd /home/node/.openclaw/workspace/url-shortener
vercel
```

#### Production deployment:
```bash
cd /home/node/.openclaw/workspace/url-shortener
vercel --prod
```

#### Add environment variable via CLI:
```bash
vercel env add DATABASE_URL production
# Paste your PostgreSQL connection string
```

#### Verify deployment:
```bash
curl -I https://url-shortener-ten-beta-73.vercel.app
```

### Post-Deployment Setup
1. Set up PostgreSQL database (Vercel Postgres or external)
2. Add DATABASE_URL to Vercel environment variables
3. Test the API endpoints:
   - `POST /api/shorten` - Create short URL
   - `GET /:code` - Redirect to original URL
   - `GET /api/analytics/:code` - Get analytics

---

## 2. AI Chatbot Widget Deployment

### Project Details
- **Type:** Next.js 14 App
- **Features:** Stripe integration, OpenAI chat
- **Framework:** React + Tailwind CSS

### Environment Variables
Create a `.env.local` file or set via Vercel:
```bash
NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY=pk_test_xxx
NEXT_PUBLIC_OPENAI_API_KEY=sk-xxx
STRIPE_SECRET_KEY=sk_test_xxx
OPENAI_API_KEY=sk-xxx
```

### Deployment Commands

#### Build and deploy:
```bash
cd /home/node/.openclaw/workspace/ai-chatbot-widget

# Install dependencies (if needed)
npm install

# Production deployment
vercel --prod
```

#### Add environment variables via CLI:
```bash
# Add public keys (available in browser)
vercel env add NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY production
vercel env add NEXT_PUBLIC_OPENAI_API_KEY production

# Add secret keys (server-side only)
vercel env add STRIPE_SECRET_KEY production
vercel env add OPENAI_API_KEY production
```

#### Pull environment variables to local:
```bash
vercel env pull .env.local
```

### Verification
```bash
curl -I https://ai-chatbot-widget.vercel.app
```

### Post-Deployment Setup
1. Configure Stripe webhooks for payment processing
2. Set up OpenAI API key with appropriate permissions
3. Test chat functionality
4. Verify Stripe payment flow

---

## 3. Customer Support Chatbot (Missing Project)

### Status: ❌ Not Found

The customer support chatbot frontend project does not exist at the expected path.

### Recommended Actions

#### Option A: Create the project
```bash
cd /home/node/.openclaw/workspace
npx create-next-app@latest customer-support-chatbot --typescript --tailwind --app
```

#### Option B: Clone from existing repository
If the project exists elsewhere, clone it:
```bash
git clone <repository-url> customer-support-chatbot
```

### Project Structure (When Created)
```
customer-support-chatbot/
├── package.json
├── next.config.js
├── tailwind.config.js
├── tsconfig.json (if TypeScript)
├── .env.local
├── app/
│   ├── page.tsx
│   ├── layout.tsx
│   └── globals.css
└── components/
    ├── ChatWidget.tsx
    └── ...
```

### Environment Variables (When Created)
```bash
NEXT_PUBLIC_API_URL=https://your-backend-url.com
NEXT_PUBLIC_WIDGET_ID=your-widget-id
```

---

## Common Deployment Tasks

### View All Deployments
```bash
vercel ls
```

### View Deployment Logs
```bash
vercel logs <deployment-url>
```

### Rollback to Previous Deployment
```bash
vercel rollback
```

### Promote Preview to Production
```bash
vercel promote <preview-deployment-url>
```

### Add Custom Domain
```bash
vercel domains add yourdomain.com <project-name>
```

### Environment Variables Management
```bash
# List all environment variables
vercel env list production

# Add new variable
vercel env add VARIABLE_NAME production

# Remove variable
vercel env remove VARIABLE_NAME production

# Pull all to local file
vercel env pull .env.local
```

---

## Deployment Checklist

### For Each Project:
- [ ] Dependencies installed (`npm install`)
- [ ] Environment variables configured
- [ ] Build successful (`npm run build`)
- [ ] Deployed to Vercel
- [ ] Production deployment verified
- [ ] All endpoints/pages accessible
- [ ] Error monitoring configured

### URL Shortener:
- [ ] PostgreSQL database connected
- [ ] DATABASE_URL environment variable set
- [ ] API endpoints tested

### AI Chatbot Widget:
- [ ] Stripe keys configured
- [ ] OpenAI API key set
- [ ] Public keys accessible in browser
- [ ] Secret keys server-side only
- [ ] Chat functionality tested
- [ ] Payment flow tested

---

## Troubleshooting

### Build Failures
```bash
# Check build logs
vercel logs <deployment-url>

# Rebuild and deploy
vercel --prod --force
```

### Environment Variable Issues
```bash
# Verify environment variables are set
vercel env list production

# Redeploy after updating env vars
vercel --prod
```

### Database Connection Issues
- Verify DATABASE_URL format
- Check database accessibility from Vercel
- Review Vercel Postgres logs if using Vercel database

### API Errors
- Check Vercel Function logs
- Verify environment variables
- Test API endpoints locally first

---

## Monitoring & Maintenance

### Set up alerts (Vercel Dashboard)
- Deployment failures
- Error rate increases
- Response time degradation

### Regular maintenance tasks
- Update dependencies (`npm update`)
- Review and rotate API keys
- Monitor database performance
- Check deployment logs weekly

---

## Next Steps

1. **Deploy URL Shortener:**
   ```bash
   cd /home/node/.openclaw/workspace/url-shortener
   vercel --prod
   ```

2. **Deploy AI Chatbot Widget:**
   ```bash
   cd /home/node/.openclaw/workspace/ai-chatbot-widget
   vercel --prod
   ```

3. **Create Customer Support Chatbot** (if needed)

4. **Configure DNS and custom domains** (optional)

5. **Set up monitoring and alerts**

---

## Support

- Vercel Documentation: https://vercel.com/docs
- Vercel CLI: `vercel --help`
- Vercel Status: https://www.vercel-status.com

---

**Last Updated:** 2025-01-09
**Status:** Ready for deployment (2/3 projects)
