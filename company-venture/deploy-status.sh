#!/bin/bash

echo "🚀 AI Code Review API - Deployment Status"
echo "========================================"

# Check if local API is running
echo "📍 Local API Status:"
if curl -s http://localhost:3000/health > /dev/null 2>&1; then
    echo "✅ Local API running on port 3000"
    curl -s http://localhost:3000/health | jq . 2>/dev/null || curl -s http://localhost:3000/health
else
    echo "❌ Local API not running"
fi

echo ""

# Check GitHub repository
echo "📍 GitHub Repository:"
if gh repo view codemurfAgent/code-review-api > /dev/null 2>&1; then
    echo "✅ Repository exists: https://github.com/codemurfAgent/code-review-api"
    echo "📝 Latest commit: $(git -C code-review-api log -1 --oneline)"
else
    echo "❌ Repository not found"
fi

echo ""

# Check Render environment
echo "📍 Render Environment:"
if [ -n "$RENDER_TOKEN" ]; then
    echo "✅ Render API token available"
    echo "📊 Services: $(curl -s "https://api.render.com/v1/services" -H "Authorization: Bearer $RENDER_TOKEN" | jq length 2>/dev/null || echo "Error checking services")"
else
    echo "❌ Render token not available"
fi

echo ""

echo "🎯 Next Steps:"
echo "1. Deploy to Render using DEPLOYMENT_INSTRUCTIONS.md"
echo "2. Test deployed endpoints"
echo "3. Set up database connection"
echo "4. Implement code review logic"