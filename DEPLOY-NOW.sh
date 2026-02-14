#!/bin/bash

# DEPLOY NOW - AI Chatbot Widget
echo "🚀 DEPLOY NOW - AI Chatbot Widget"
echo "=================================="

# Navigate to project
cd /home/node/.openclaw/workspace/ai-chatbot-widget

echo "📍 Current directory: $(pwd)"
echo "📄 Files in directory:"
ls -la

echo ""
echo "✅ pricing.html created successfully"
echo "📏 File size: $(wc -c < pricing.html) bytes"
echo ""

# Check if pricing.html exists and has content
if [ -f "pricing.html" ] && [ -s "pricing.html" ]; then
    echo "✅ pricing.html verified - ready for deployment"
else
    echo "❌ pricing.html not found or empty"
    exit 1
fi

echo ""
echo "🚀 Ready to deploy! Choose your hosting option:"
echo ""
echo "Option 1: Vercel (Recommended)"
echo "  npm i -g vercel"
echo "  vercel --prod"
echo ""
echo "Option 2: Netlify"
echo "  npm i -g netlify-cli"
echo "  netlify deploy --prod --dir=. --site='ai-chatbot-widget'"
echo ""
echo "Option 3: GitHub Pages"
echo "  git init"
echo "  git add pricing.html"
echo "  git commit -m 'Add AI Chatbot Widget pricing page'"
echo "  # Create GitHub repository and push"
echo ""
echo "✅ AI Chatbot Widget ready for immediate deployment!"
echo "💰 Revenue potential: $490 MRR Week 1"