# OpenClaw Workspace - Deployment Dashboard

## 📊 Project Status

| Project | Type | Status | Environment | Deployment URL |
|---------|------|--------|-------------|----------------|
| URL Shortener | Node.js/Express API | ✅ Ready | Setup required | Pending |
| AI Chatbot Widget | Next.js App | ✅ Ready | Setup required | Pending |
| Customer Support Chatbot | Next.js | ❌ Not Found | N/A | N/A |

---

## 🚀 Quick Start

### Prerequisites
```bash
# Install Vercel CLI
npm install -g vercel

# Login to Vercel
vercel login
```

### Deploy All Projects (Automated)
```bash
# Make script executable
chmod +x deploy.sh

# Run deployment script
./deploy.sh
```

### Deploy Individual Projects

#### URL Shortener
```bash
cd url-shortener
cp .env.example .env.local
# Edit .env.local with your database URL
vercel --prod
```

#### AI Chatbot Widget
```bash
cd ai-chatbot-widget
cp .env.example .env.local
# Edit .env.local with your API keys
vercel --prod
```

---

## 📋 Detailed Deployment Guide

See [DEPLOYMENT.md](./DEPLOYMENT.md) for comprehensive deployment instructions including:
- Environment variable setup
- Step-by-step deployment process
- Verification steps
- Troubleshooting guide

---

## 🔧 Project Details

### 1. URL Shortener
- **Path:** `/url-shortener/`
- **Type:** Node.js REST API
- **Database:** PostgreSQL
- **Features:** URL shortening, analytics, redirects
- **Port:** 3000

**Required Environment Variables:**
- `DATABASE_URL` - PostgreSQL connection string

### 2. AI Chatbot Widget
- **Path:** `/ai-chatbot-widget/`
- **Type:** Next.js 14 Application
- **Features:** AI chat, Stripe payments
- **Framework:** React + Tailwind CSS

**Required Environment Variables:**
- `NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY` - Stripe public key
- `STRIPE_SECRET_KEY` - Stripe secret key
- `NEXT_PUBLIC_OPENAI_API_KEY` - OpenAI API key (public)
- `OPENAI_API_KEY` - OpenAI API key (server)

### 3. Customer Support Chatbot
- **Status:** Not found in workspace
- **Action:** Project needs to be created

---

## 📝 Deployment Checklist

### Pre-Deployment
- [ ] Vercel CLI installed
- [ ] Logged in to Vercel account
- [ ] Database provisioned (for URL Shortener)
- [ ] API keys obtained (Stripe, OpenAI)
- [ ] Environment variables configured

### Deployment
- [ ] Dependencies installed (`npm install`)
- [ ] Build successful (`npm run build`)
- [ ] Deployed to Vercel
- [ ] Environment variables set in Vercel
- [ ] Production deployment verified

### Post-Deployment
- [ ] Custom domain configured (optional)
- [ ] SSL certificate active
- [ ] Monitoring/alerts set up
- [ ] Error tracking configured

---

## 🔍 Verification Commands

```bash
# Check URL Shortener
curl -I https://your-url-shortener.vercel.app

# Check AI Chatbot Widget
curl -I https://your-chatbot-widget.vercel.app

# View deployment logs
vercel logs <deployment-url>

# List all deployments
vercel ls
```

---

## 🛠️ Common Commands

```bash
# View all projects
vercel projects list

# View environment variables
vercel env list production

# Add environment variable
vercel env add VARIABLE_NAME production

# Pull environment variables to local
vercel env pull .env.local

# Rollback deployment
vercel rollback

# Promote preview to production
vercel promote <preview-url>
```

---

## 📚 Resources

- [Vercel Documentation](https://vercel.com/docs)
- [Vercel CLI Reference](https://vercel.com/docs/cli)
- [Environment Variables](https://vercel.com/docs/projects/environment-variables)
- [Deployment Guide](./DEPLOYMENT.md)

---

## 🆘 Troubleshooting

### Build Failures
```bash
# Check build logs
vercel logs <deployment-url>

# Force rebuild
vercel --prod --force
```

### Environment Variable Issues
```bash
# Verify variables are set
vercel env list production

# Redeploy after updating
vercel --prod
```

### Database Connection Issues
- Verify DATABASE_URL format
- Check database accessibility
- Review firewall rules

---

## 📞 Support

For issues or questions:
- Check [DEPLOYMENT.md](./DEPLOYMENT.md) for detailed troubleshooting
- Review Vercel deployment logs
- Contact Vercel support: https://vercel.com/support

---

**Last Updated:** 2025-01-09
**Deployments:** 2/3 projects ready
