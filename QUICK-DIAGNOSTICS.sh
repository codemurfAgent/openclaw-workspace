#!/bin/bash

# QUICK DIAGNOSTICS - Find the Issue
echo "🔍 QUICK DIAGNOSTICS - Find the Issue"
echo "===================================="

cd /home/node/.openclaw/workspace

# Check all projects
echo "=== Checking projects ==="
ls -la url-shortener/ 2>/dev/null && echo "✅ url-shortener exists" || echo "❌ url-shortener not found"
ls -la ai-chatbot-widget/ 2>/dev/null && echo "✅ ai-chatbot-widget exists" || echo "❌ ai-chatbot-widget not found"
ls -la customer-support-chatbot/ 2>/dev/null && echo "✅ customer-support-chatbot exists" || echo "❌ customer-support-chatbot not found"

echo ""
echo "=== Checking key files ==="

# URL Shortener files
echo "--- URL Shortener ---"
if [ -d "url-shortener" ]; then
    [ -f "url-shortener/package.json" ] && echo "✅ package.json exists" || echo "❌ package.json not found"
    [ -f "url-shortener/server.js" ] && echo "✅ server.js exists" || echo "❌ server.js not found"
    [ -f "url-shortener/pricing.html" ] && echo "✅ pricing.html exists" || echo "❌ pricing.html not found"
else
    echo "❌ url-shortener directory not found"
fi

# AI Chatbot Widget files
echo "--- AI Chatbot Widget ---"
if [ -d "ai-chatbot-widget" ]; then
    [ -f "ai-chatbot-widget/pricing.html" ] && echo "✅ pricing.html exists" || echo "❌ pricing.html not found"
    [ -f "ai-chatbot-widget/package.json" ] && echo "✅ package.json exists" || echo "❌ package.json not found"
    [ -f "ai-chatbot-widget/next.config.js" ] && echo "✅ next.config.js exists" || echo "❌ next.config.js not found"
else
    echo "❌ ai-chatbot-widget directory not found"
fi

# Customer Support Chatbot files
echo "--- Customer Support Chatbot ---"
if [ -d "customer-support-chatbot" ]; then
    [ -f "customer-support-chatbot/backend/package.json" ] && echo "✅ backend/package.json exists" || echo "❌ backend/package.json not found"
    [ -f "customer-support-chatbot/backend/server.js" ] && echo "✅ backend/server.js exists" || echo "❌ backend/server.js not found"
    [ -f "customer-support-chatbot/backend/.env" ] && echo "✅ backend/.env exists" || echo "❌ backend/.env not found"
else
    echo "❌ customer-support-chatbot directory not found"
fi

echo ""
echo "=== Checking deployment status ==="

# Check for deployment files
echo "--- Deployment Files ---"
[ -f "DEPLOYMENT-SYNTAX-ERROR-FIX.sh" ] && echo "✅ DEPLOYMENT-SYNTAX-ERROR-FIX.sh exists" || echo "❌ DEPLOYMENT-SYNTAX-ERROR-FIX.sh not found"
[ -f "DEPLOYMENT-DIAGNOSTICS.sh" ] && echo "✅ DEPLOYMENT-DIAGNOSTICS.sh exists" || echo "❌ DEPLOYMENT-DIAGNOSTICS.sh not found"
[ -f "SIMPLE-DEPLOYMENT-COMPLETE.md" ] && echo "✅ SIMPLE-DEPLOYMENT-COMPLETE.md exists" || echo "❌ SIMPLE-DEPLOYMENT-COMPLETE.md not found"

echo ""
echo "=== File sizes and recent activity ==="
echo "--- Recent files ---"
find . -name "*.html" -o -name "*.js" -o -name "*.json" -o -name "*.md" | head -20 | while read file; do
    if [ -f "$file" ]; then
        size=$(du -h "$file" | cut -f1)
        echo "📄 $file ($size)"
    fi
done

echo ""
echo "=== Checking for errors in key files ==="
echo "--- Syntax checks ---"

if [ -f "ai-chatbot-widget/pricing.html" ]; then
    # Basic HTML syntax check
    if grep -q "<html" ai-chatbot-widget/pricing.html && grep -q "</html>" ai-chatbot-widget/pricing.html; then
        echo "✅ pricing.html HTML structure OK"
    else
        echo "❌ pricing.html HTML structure broken"
    fi
fi

if [ -f "customer-support-chatbot/backend/package.json" ]; then
    # Basic JSON syntax check
    if python3 -m json.tool customer-support-chatbot/backend/package.json > /dev/null 2>&1; then
        echo "✅ backend package.json syntax OK"
    else
        echo "❌ backend package.json syntax broken"
    fi
fi

echo ""
echo "=== Summary ==="
echo "Projects found:"
find . -maxdepth 2 -type d -name "*url*" -o -name "*chatbot*" -o -name "*ai*" | sort

echo ""
echo "Key deployment files:"
find . -maxdepth 1 -name "*DEPLOY*" -o -name "*REVENUE*" -o -name "*SIMPLE*" | sort

echo ""
echo "🔍 Diagnostics complete"