#!/bin/bash

# EXECUTE BACKEND DEPLOYMENT - 25 Minutes to Revenue
echo "🚀 EXECUTE BACKEND DEPLOYMENT - 25 Minutes to Revenue"
echo "===================================================="

# Navigate to backend directory
cd /home/node/.openclaw/workspace/customer-support-chatbot/backend

echo "📍 Current directory: $(pwd)"
echo "📁 Files in backend directory:"
ls -la

echo ""
echo "🔧 Step 1: Configure Environment Variables"
echo "========================================"

# Create .env file with template
cat > .env << 'ENVEOF'
PORT=3000
NODE_ENV=production
DATABASE_URL=postgresql://[REPLACE_WITH_RENDER_DB_URL]
OPENAI_API_KEY=sk-your-openai-key
FRONTEND_URL=https://frontend-three-tau-8xensalbkj.vercel.app
JWT_SECRET=$(openssl rand -hex 32)
SESSION_SECRET=$(openssl rand -hex 32)
ENVEOF

echo "✅ .env file created with template"
echo "⚠️  UPDATE REQUIRED: Replace [REPLACE_WITH_RENDER_DB_URL] with actual Render database URL"

echo ""
echo "🔧 Step 2: Check Package Dependencies"
echo "===================================="

# Check if package.json exists
if [ -f "package.json" ]; then
    echo "✅ package.json found"
    echo "📦 Dependencies to install:"
    cat package.json | grep -A 20 '"dependencies"' || echo "Dependencies section not found"
else
    echo "❌ package.json not found"
fi

echo ""
echo "🔧 Step 3: Check Server Implementation"
echo "===================================="

# Check if server.js exists
if [ -f "server.js" ]; then
    echo "✅ server.js found"
    echo "📏 Server file size: $(wc -c < server.js) bytes"
else
    echo "❌ server.js not found"
fi

# Check for PostgreSQL integration files
if [ -f "database-schema.sql" ]; then
    echo "✅ database-schema.sql found"
    echo "📏 Schema file size: $(wc -c < database-schema.sql) bytes"
else
    echo "❌ database-schema.sql not found"
fi

echo ""
echo "🌐 Step 4: Deployment Instructions"
echo "================================="

echo "1. Go to: https://dashboard.render.com/"
echo "2. Login: codemurfagent@gmail.com"
echo "3. Click: 'New +' → 'PostgreSQL'"
echo "4. Configure:"
echo "   - Name: chatbot-postgres-db"
echo "   - Database: chatbotdb"
echo "   - Plan: Free"
echo "5. Copy Internal Database URL"
echo "6. Update .env file with actual database URL"
echo ""
echo "7. Then deploy backend:"
echo "   - Go to Render Dashboard"
echo "   - Click: 'New +' → 'Web Service'"
echo "   - Configure:"
echo "     * Name: chatbot-postgres-backend"
echo "     * Environment: Node"
echo "     * Root Directory: customer-support-chatbot/backend"
echo "     * Build Command: npm install"
echo "     * Start Command: node server.js"
echo "   - Add environment variables from .env"
echo "   - Click: Deploy Web Service"

echo ""
echo "🧪 Step 5: Testing Commands (after deployment)"
echo "=============================================="

echo "# Test health endpoint:"
echo "curl https://chatbot-postgres-backend.onrender.com/health"
echo ""
echo "# Test chat endpoint:"
echo "curl -X POST https://chatbot-postgres-backend.onrender.com/api/chat \\"
echo "  -H \"Content-Type: application/json\" \\"
echo "  -d '{\"message\":\"Hello\",\"userId\":\"test-user\"}'"

echo ""
echo "📊 Step 6: Revenue Targets"
echo "=========================="
echo "Week 1 Target: $313 MRR"
echo "  - Basic: 4 customers @ $29 = $116"
echo "  - Pro: 2 customers @ $49 = $98"
echo "  - Enterprise: 1 customer @ $99 = $99"
echo "Goal: $200 MRR with 5-6 customers"

echo ""
echo "📞 Step 7: Report Back Template"
echo "=============================="
echo "✅ Backend Deployment Complete"
echo ""
echo "PostgreSQL Database: [Created/Not Created]"
echo "Backend URL: [backend-url]"
echo "Health Check: [Working/Failed]"
echo "Chat API: [Working/Failed]"
echo "Frontend URL: [updated/not updated]"
echo ""
echo "Status: [Success/Failed]"

echo ""
echo "🎯 Ready for PostgreSQL backend deployment!"
echo "⏱️  Time to completion: 25 minutes"
echo "💰 Revenue target: $200 MRR"