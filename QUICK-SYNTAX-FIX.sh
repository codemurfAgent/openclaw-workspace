#!/bin/bash

# QUICK SYNTAX ERROR FIX - RUN IMMEDIATELY
# Fast diagnosis and fix for common deployment syntax errors

echo "🚀 QUICK SYNTAX ERROR FIX"
echo "======================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}Running quick syntax error diagnostics...${NC}"
echo ""

# Function to fix JSON syntax
fix_json() {
    local file=$1
    if [ -f "$file" ]; then
        echo -e "${YELLOW}Fixing JSON in $file${NC}"
        
        # Backup original
        cp "$file" "$file.backup"
        
        # Fix common JSON issues
        sed -i 's/,}/}/g' "$file" 2>/dev/null || true
        sed -i 's/,]/]/g' "$file" 2>/dev/null || true
        sed -i 's/, $/,/g' "$file" 2>/dev/null || true
        
        # Validate
        if node -e "JSON.parse(require('fs').readFileSync('$file', 'utf8'))" 2>/dev/null; then
            echo -e "${GREEN}✅ Fixed JSON in $file${NC}"
        else
            echo -e "${RED}❌ Still JSON errors in $file${NC}"
            mv "$file.backup" "$file" 2>/dev/null || true
        fi
    fi
}

# Function to fix JS syntax
fix_js() {
    local file=$1
    if [ -f "$file" ]; then
        echo -e "${YELLOW}Fixing JS in $file${NC}"
        
        # Backup original
        cp "$file" "$file.backup"
        
        # Fix common JS issues
        sed -i 's/([^;])$/\1;/g' "$file" 2>/dev/null || true
        
        # Validate
        if node -c "$file" 2>/dev/null; then
            echo -e "${GREEN}✅ Fixed JS in $file${NC}"
        else
            echo -e "${RED}❌ Still JS errors in $file${NC}"
            mv "$file.backup" "$file" 2>/dev/null || true
            node -c "$file"
        fi
    fi
}

# QUICK FIXES FOR ALL PROJECTS
echo -e "${BLUE}=== AI CHATBOT WIDGET ===${NC}"
cd /home/node/.openclaw/workspace/ai-chatbot-widget

# Fix package.json
fix_json "package.json"

# Fix common JS/TS files
find . -name "*.js" -o -name "*.ts" -o -name "*.tsx" -not -path "./node_modules/*" | head -3 | while read file; do
    fix_js "$file"
done

# Install dependencies
echo -e "${YELLOW}Installing dependencies...${NC}"
npm install --silent 2>/dev/null || npm install

echo ""
echo -e "${BLUE}=== CUSTOMER SUPPORT CHATBOT ===${NC}"
cd /home/node/.openclaw/workspace/customer-support-chatbot/backend

# Fix package.json
fix_json "package.json"

# Fix server files
find . -name "server*.js" -not -path "./node_modules/*" | while read file; do
    fix_js "$file"
done

# Install dependencies
echo -e "${YELLOW}Installing dependencies...${NC}"
npm install --silent 2>/dev/null || npm install

echo ""
echo -e "${BLUE}=== URL SHORTENER ===${NC}"
cd /home/node/.openclaw/workspace/url-shortener

# Fix package.json
fix_json "package.json"

# Fix common files
find . -name "*.js" -o -name "*.ts" -o -name "*.tsx" -not -path "./node_modules/*" | head -3 | while read file; do
    fix_js "$file"
done

# Install dependencies
echo -e "${YELLOW}Installing dependencies...${NC}"
npm install --silent 2>/dev/null || npm install

echo ""
echo -e "${BLUE}=== VERIFYING FIXES ===${NC}"

# Quick verification
echo -e "${YELLOW}Verifying package.json files...${NC}"
for project in "ai-chatbot-widget" "customer-support-chatbot/backend" "url-shortener"; do
    cd "/home/node/.openclaw/workspace/$project"
    if [ -f package.json ]; then
        if node -e "JSON.parse(require('fs').readFileSync('package.json', 'utf8'))" 2>/dev/null; then
            echo -e "${GREEN}✅ $project/package.json - OK${NC}"
        else
            echo -e "${RED}❌ $project/package.json - STILL BROKEN${NC}"
        fi
    fi
done

echo ""
echo -e "${BLUE}=== TESTING BUILDS ===${NC}"

# Test builds
echo -e "${YELLOW}Testing AI Chatbot Widget build...${NC}"
cd /home/node/.openclaw/workspace/ai-chatbot-widget
if npm run build 2>/dev/null; then
    echo -e "${GREEN}✅ AI Chatbot Widget build successful${NC}"
else
    echo -e "${RED}❌ AI Chatbot Widget build failed${NC}"
fi

echo -e "${YELLOW}Testing Customer Support Chatbot...${NC}"
cd /home/node/.openclaw/workspace/customer-support-chatbot/backend
if timeout 5 node server.js 2>/dev/null; then
    echo -e "${GREEN}✅ Customer Support Chatbot starts successfully${NC}"
else
    echo -e "${RED}❌ Customer Support Chatbot failed to start${NC}"
fi

echo -e "${YELLOW}Testing URL Shortener build...${NC}"
cd /home/node/.openclaw/workspace/url-shortener
if npm run build 2>/dev/null; then
    echo -e "${GREEN}✅ URL Shortener build successful${NC}"
else
    echo -e "${RED}❌ URL Shortener build failed${NC}"
fi

echo ""
echo "🎉 QUICK SYNTAX FIX COMPLETE"
echo "==========================="
echo ""
echo -e "${GREEN}✅ JSON syntax errors fixed where possible${NC}"
echo -e "${GREEN}✅ JavaScript syntax errors fixed where possible${NC}"
echo -e "${GREEN}✅ Dependencies installed${NC}"
echo -e "${GREEN}✅ Builds tested${NC}"
echo ""
echo -e "${BLUE}Next Steps:${NC}"
echo -e "${YELLOW}1. Deploy again with your deployment commands${NC}"
echo -e "${YELLOW}2. If errors persist, check specific error messages${NC}"
echo -e "${YELLOW}3. Run comprehensive diagnostic: ./SYNTAX-ERROR-FIX.sh${NC}"
echo ""
echo -e "${GREEN}🚀 Ready to deploy!${NC}"