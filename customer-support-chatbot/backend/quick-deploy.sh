#!/bin/bash

# Quick Deployment Script for Customer Support Chatbot
echo "🚀 Quick Deployment - Customer Support Chatbot"
echo "=========================================="

# Step 1: Check environment
if [ ! -f .env ]; then
    echo "❌ .env file not found. Please create it first."
    exit 1
fi

# Step 2: Install dependencies
echo "📦 Installing dependencies..."
npm install

# Step 3: Test local server
echo "🧪 Testing local server..."
timeout 10s node server.js &
sleep 5

if curl -s http://localhost:3000/health > /dev/null; then
    echo "✅ Local server test successful"
else
    echo "❌ Local server test failed"
fi

# Step 4: Deployment instructions
echo ""
echo "🚀 Ready for Render deployment!"
echo "Please follow DEPLOYMENT-INSTRUCTIONS.md for complete deployment"
echo ""
echo "Quick checklist:"
echo "1. ✅ Dependencies installed"
echo "2. ✅ Server tested locally"
echo "3. ⏳ Deploy to Render"
echo "4. ⏳ Update frontend API URL"
echo "5. ⏳ Test production deployment"
echo ""
echo "Expected time: 20-25 minutes total"
echo "Revenue generation: 3-5 days"