# 🚀 AI Code Review API - Deployment Instructions

## ✅ COMPLETED SETUP
- ✅ Project initialized at `/home/node/.openclaw/workspace/company-venture/code-review-api`
- ✅ Dependencies installed (express, pg, cors, helmet, dotenv)
- ✅ API skeleton created with health endpoint
- ✅ GitHub repository created: https://github.com/codemurfAgent/code-review-api
- ✅ Render configuration file created (render.yaml)
- ✅ Local testing passed (health endpoint responding)

## 📋 MANUAL DEPLOYMENT STEPS

### 1. Database Setup on Render
1. Go to https://dashboard.render.com
2. Click "New" → "PostgreSQL"
3. Name: `code-review-db`
4. Plan: Free
5. Region: Oregon (or closest)
6. Create database
7. Save the connection string (found in database details)

### 2. Web Service Deployment
1. Go to https://dashboard.render.com
2. Click "New" → "Web Service"
3. Connect GitHub repository: `codemurfAgent/code-review-api`
4. Service settings:
   - Name: `code-review-api`
   - Environment: Node
   - Plan: Free
   - Build Command: `npm install`
   - Start Command: `node index.js`
   - Add Environment Variables:
     - `NODE_ENV` = `production`
     - `PORT` = `10000`
     - `DATABASE_URL` = (your database connection string from step 1)

### 3. Verification
Once deployed, test:
- Health endpoint: `https://your-service-url.onrender.com/health`
- API endpoint: `https://your-service-url.onrender.com/api/v1`

## 🎯 CURRENT STATUS
- ✅ Development environment ready
- ✅ Local API running on port 3000
- ✅ GitHub repository created and pushed
- ⏳ Waiting for manual Render deployment
- ⏳ Database setup pending

## 📊 API Endpoints Ready
- `GET /health` - Service health check
- `GET /api/v1` - API information
- `POST /api/v1/review` - Code review submission

## 🔄 Next Steps
1. Complete Render deployment
2. Test deployed endpoints
3. Set up Stripe for payments
4. Implement actual code review logic