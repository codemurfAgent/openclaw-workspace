# 🚀 Customer Support Chatbot Backend Setup Guide

## **Purpose**: Complete setup guide for customer support chatbot backend deployment
## **Timeline**: 30 minutes from start to finish
## **Technology**: Node.js, PostgreSQL, Stripe, OpenAI

---

## 📋 **COMPLETE DEPLOYMENT CHECKLIST**

### **Phase 1: Preparation (5 minutes)**
- [ ] Navigate to project directory
- [ ] Verify all required files exist
- [ ] Check package.json dependencies
- [ ] Confirm server.js configuration

### **Phase 2: Database Setup (10 minutes)**
- [ ] Create PostgreSQL database on Render
- [ ] Configure database settings
- [ ] Copy connection string
- [ ] Test database connectivity

### **Phase 3: Environment Setup (5 minutes)**
- [ ] Create .env file with all variables
- [ ] Set secure file permissions
- [ ] Generate JWT secret
- [ ] Configure API keys

### **Phase 4: Deployment (10 minutes)**
- [ ] Connect GitHub repository
- [ ] Configure Render deployment
- [ ] Add environment variables
- [ ] Deploy application

### **Phase 5: Testing (5 minutes)**
- [ ] Test health endpoint
- [ ] Test chat endpoint
- [ ] Verify database connection
- [ ] Confirm API functionality

---

## 🚀 **STEP-BY-STEP EXECUTION**

### **Step 1: Navigate to Project (1 minute)**

```bash
cd /home/node/.openclaw/workspace/customer-support-chatbot/backend

# Verify location
pwd
ls -la

# Expected output:
# /home/node/.openclaw/workspace/customer-support-chatbot/backend
# (list of files including server.js, package.json)
```

### **Step 2: Verify Files (2 minutes)**

```bash
# Check main application file
ls -la server.js

# Check dependencies
cat package.json

# Expected key dependencies:
# - express
# - pg (PostgreSQL)
# - stripe
# - openai
# - jsonwebtoken
# - cors
# - helmet
```

### **Step 3: Create PostgreSQL Database (5 minutes)**

#### **Manual Render Setup**:

1. **Go to**: https://dashboard.render.com/
2. **Login**: codemurfagent@gmail.com
3. **Click**: "New +" → "PostgreSQL"
4. **Configure**:
   ```
   Name: customer-support-chatbot-db
   Database: chatsupport
   Plan: Free (recommended for testing)
   ```
5. **Create Database**
6. **Wait 1-2 minutes** for initialization
7. **Copy Internal Database URL**

#### **Connection String Format**:
```
postgresql://chatsupport:[PASSWORD]@[HOSTNAME]:5432/chatsupport
```

#### **Test Connection (Optional)**:
```bash
psql postgresql://chatsupport:[PASSWORD]@[HOSTNAME]:5432/chatsupport
```

### **Step 4: Create Environment File (2 minutes)**

```bash
cd /home/node/.openclaw/workspace/customer-support-chatbot/backend

# Create .env file
cat > .env << 'EOF'
PORT=3000
NODE_ENV=production
DATABASE_URL=postgresql://[PASTE-DATABASE-URL-HERE]
OPENAI_API_KEY=sk-your-openai-key
JWT_SECRET=$(openssl rand -hex 32)
STRIPE_SECRET_KEY=sk_test_your-stripe-secret-key
STRIPE_WEBHOOK_SECRET=whsec_your-webhook-secret
STRIPE_PRICE_BASIC=price_your-basic-plan-id
STRIPE_PRICE_PRO=price_your-pro-plan-id
STRIPE_PRICE_ENTERPRISE=price_your-enterprise-plan-id
EOF

# Set secure permissions
chmod 600 .env

# Verify file created
ls -la .env
```

### **Step 5: Install Dependencies (3 minutes)**

```bash
cd /home/node/.openclaw/workspace/customer-support-chatbot/backend

# Install all dependencies
npm install

# Verify installation
npm list --depth=0

# Expected key packages:
# express@^4.18.2
# pg@^8.8.0
# stripe@^11.1.0
# openai@^3.2.1
# jsonwebtoken@^9.0.0
# cors@^2.8.5
# helmet@^6.0.1
```

### **Step 6: Deploy to Render (10 minutes)**

#### **Render Dashboard Deployment**:

1. **Go to**: https://dashboard.render.com/
2. **Click**: "New +" → "Web Service"
3. **Connect Repository**:
   ```
   Repository: customer-support-chatbot
   Branch: main
   Root Directory: backend
   ```
4. **Configure Service**:
   ```
   Name: customer-support-chatbot-api
   Environment: Node
   Build Command: npm install
   Start Command: node server.js
   ```
5. **Add Environment Variables**:
   ```
   PORT=3000
   NODE_ENV=production
   DATABASE_URL=[from Step 3]
   OPENAI_API_KEY=sk-your-actual-openai-key
   JWT_SECRET=[from .env file]
   STRIPE_SECRET_KEY=sk_test_your-actual-stripe-key
   STRIPE_WEBHOOK_SECRET=whsec_your-actual-webhook-secret
   STRIPE_PRICE_BASIC=price_your-basic-plan-id
   STRIPE_PRICE_PRO=price_your-pro-plan-id
   STRIPE_PRICE_ENTERPRISE=price_your-enterprise-plan-id
   ```
6. **Deploy Web Service**
7. **Wait 5-10 minutes** for deployment
8. **Copy Backend URL**

#### **Expected Backend URL**:
```
https://customer-support-chatbot-api.onrender.com
```

### **Step 7: Test Deployment (5 minutes)**

```bash
# Test health endpoint
curl https://customer-support-chatbot-api.onrender.com/health

# Expected response:
# {"status":"ok","timestamp":"2024-01-01T00:00:00.000Z","service":"Customer Support Chatbot API"}

# Test chat endpoint
curl -X POST https://customer-support-chatbot-api.onrender.com/api/chat \
  -H "Content-Type: application/json" \
  -d '{"message":"Hello","conversationId":"test-123"}'

# Expected response:
# {"response":"Hello! How can I help you today?","conversationId":"test-123",...}
```

---

## 🔧 **API ENDPOINTS**

### **Health Check**:
```
GET /health
Response: {"status":"ok","timestamp":"...","service":"Customer Support Chatbot API"}
```

### **Chat**:
```
POST /api/chat
Request: {"message":"Hello","conversationId":"test-123"}
Response: {"response":"Hello! How can I help you?","conversationId":"test-123",...}
```

### **Conversations**:
```
POST /api/conversations
GET /api/conversations/:id
DELETE /api/conversations/:id
```

### **Webhooks**:
```
POST /webhook (Stripe webhook handler)
```

---

## 🚨 **TROUBLESHOOTING**

### **Database Connection Issues**:
```bash
# Test connection manually
psql $DATABASE_URL

# Common solutions:
# 1. Check connection string format
# 2. Verify database name
# 3. Replace password placeholder
# 4. Check for special characters in password
```

### **Deployment Failures**:
```bash
# Check Render build logs
# Verify package.json dependencies
# Check for missing files
# Verify start command
# Ensure root directory is correct
```

### **API Not Responding**:
```bash
# Check Render service logs
# Verify environment variables
# Test with curl
# Check for missing routes
# Verify port configuration
```

### **Stripe Integration Issues**:
```bash
# Verify API keys are correct
# Check webhook endpoint configuration
# Test webhook events
# Verify price IDs
# Check for webhook secret mismatch
```

---

## 📊 **SUCCESS METRICS**

### **Technical Success**:
- ✅ Backend deployed to Render
- ✅ PostgreSQL database connected
- ✅ All API endpoints responding
- ✅ Environment variables configured
- ✅ Dependencies installed successfully
- ✅ Health check passing
- ✅ Chat functionality working

### **Business Success**:
- ✅ Ready for frontend integration
- ✅ Payment system configured
- ✅ Chat functionality working
- ✅ Conversation persistence active
- ✅ Subscription management ready

---

## 📂 **FILES CREATED/MODIFIED**

```
/home/node/.openclaw/workspace/customer-support-chatbot/backend/
├── .env                                # ✅ Environment configuration
├── server.js                           # ✅ Main application (existing)
├── package.json                        # ✅ Dependencies (existing)
├── node_modules/                       # ✅ Installed dependencies
├── DEPLOYMENT-EXECUTION.md              # ✅ Execution guide
├── DEPLOY-BACKEND-NOW.sh                # ✅ Automated script
└── BACKEND-SETUP-GUIDE.md               # ✅ This guide
```

---

## 🚀 **POST-DEPLOYMENT ACTIONS**

### **Immediate**:
1. **Send backend URL** to team
2. **Verify all endpoints** are working
3. **Test database connections**
4. **Prepare for frontend integration**

### **Next Phase (Eric's Tasks)**:
1. **Configure frontend** with backend URL
2. **Set up Stripe products** and prices
3. **Create webhook endpoints**
4. **Test payment flow**

### **Launch Phase (Team Tasks)**:
1. **Marketing campaign** preparation
2. **Customer acquisition** strategies
3. **Social media** launch posts
4. **Email outreach** campaigns

---

## 📞 **REPORT BACK FORMAT**

### **After Deployment**:
```
✅ Customer Support Chatbot Backend Deployed Successfully

Backend URL: https://customer-support-chatbot-api.onrender.com
Health Check: ✅ Working
Chat Endpoint: ✅ Working
Database: PostgreSQL connected
WebSocket: ✅ Working (if applicable)
Deployment Time: ~30 min
Status: Ready for frontend configuration
```

### **After Testing**:
```
✅ Backend Testing Complete

All Endpoints: ✅ Working
Database: ✅ Connected
Stripe: ✅ Configured
OpenAI: ✅ Ready
Performance: ✅ Good
Status: ✅ Ready for launch
```

---

## 🎯 **EXPECTED RESULTS**

### **After 30 Minutes**:
```
🎉 BACKEND DEPLOYMENT COMPLETE!

Customer Support Chatbot Backend: ✅ DEPLOYED
Backend URL: https://customer-support-chatbot-api.onrender.com
Database: PostgreSQL connected
API Endpoints: All working
Payment Integration: Configured
Chat Functionality: Active
Total Deployment Time: ~30 minutes
Next Phase: Frontend configuration
```

---

## 🚀 **EXECUTION AUTHORIZATION**

### **Backend Deployment**: 🚀 **READY TO EXECUTE**
### **Frontend Configuration**: ⏳ **WAITING FOR BACKEND URL**
### **Team Launch**: ⏳ **WAITING FOR FULL DEPLOYMENT**

**Execute the backend deployment commands immediately to deploy the customer support chatbot backend.**

---

## 📞 **FINAL INSTRUCTIONS**

**Execute the deployment steps above in order to deploy the customer support chatbot backend. The deployment should take approximately 30 minutes total.**

**Deploy now to get the backend ready for frontend integration and customer acquisition!**

---

**🚀 BACKEND SETUP GUIDE COMPLETE - EXECUTE DEPLOYMENT NOW!** 💰🤖📊