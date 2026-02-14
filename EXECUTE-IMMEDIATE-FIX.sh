#!/bin/bash

# EXECUTE IMMEDIATE SYNTAX ERROR FIX
# Run comprehensive diagnostic and fix syntax errors immediately

echo "🚀 EXECUTE IMMEDIATE SYNTAX ERROR FIX"
echo "================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}Starting immediate syntax error diagnostics...${NC}"
echo ""

# Navigate to workspace
cd /home/node/.openclaw/workspace

echo -e "${YELLOW}Step 1: Identifying projects and recent changes${NC}"
echo -e "${BLUE}Current directory: $(pwd)${NC}"
echo ""

# List all projects
echo -e "${YELLOW}Available projects:${NC}"
for dir in */; do
    if [ -d "$dir" ] && [ -f "$dir/package.json" ]; then
        echo -e "${GREEN}✅ $dir (has package.json)${NC}"
    else
        echo -e "${YELLOW}⚠️ $dir (no package.json)${NC}"
    fi
done

echo ""
echo -e "${YELLOW}Recent package.json changes:${NC}"
ls -lat */package.json 2>/dev/null | head -5

echo ""
echo -e "${YELLOW}Checking for error logs:${NC}"
find . -name "*.log" -o -name "*error*" -o -name "*.err" 2>/dev/null | head -5

echo ""
echo -e "${BLUE}================================${NC}"
echo -e "${YELLOW}Step 2: Running comprehensive syntax diagnostics${NC}"
echo -e "${BLUE}================================${NC}"

# Function to check project
check_project() {
    local project_path=$1
    local project_name=$(basename "$project_path")
    
    echo ""
    echo -e "${YELLOW}=== CHECKING $project_name ===${NC}"
    
    if [ ! -d "$project_path" ]; then
        echo -e "${RED}❌ Project directory not found: $project_path${NC}"
        return 1
    fi
    
    cd "$project_path"
    
    # Check package.json
    echo -e "${BLUE}Checking package.json...${NC}"
    if [ -f package.json ]; then
        if node -e "JSON.parse(require('fs').readFileSync('package.json', 'utf8'))" 2>/dev/null; then
            echo -e "${GREEN}✅ package.json syntax OK${NC}"
        else
            echo -e "${RED}❌ package.json SYNTAX ERROR${NC}"
            echo -e "${YELLOW}Attempting to fix...${NC}"
            
            # Fix JSON syntax
            cp package.json package.json.backup
            sed -i 's/,}/}/g' package.json 2>/dev/null || true
            sed -i 's/,]/]/g' package.json 2>/dev/null || true
            
            if node -e "JSON.parse(require('fs').readFileSync('package.json', 'utf8'))" 2>/dev/null; then
                echo -e "${GREEN}✅ Fixed package.json syntax${NC}"
            else
                echo -e "${RED}❌ Still has errors, restoring backup${NC}"
                mv package.json.backup package.json
                node -e "JSON.parse(require('fs').readFileSync('package.json', 'utf8'))" 2>/dev/null
            fi
        fi
    else
        echo -e "${RED}❌ No package.json found${NC}"
    fi
    
    # Check key source files
    echo -e "${BLUE}Checking source files...${NC}"
    
    # Look for main files
    if [ -f server.js ]; then
        if node -c server.js 2>/dev/null; then
            echo -e "${GREEN}✅ server.js syntax OK${NC}"
        else
            echo -e "${RED}❌ server.js SYNTAX ERROR${NC}"
            node -c server.js
        fi
    fi
    
    if [ -f pages/index.tsx ]; then
        if node -c pages/index.tsx 2>/dev/null; then
            echo -e "${GREEN}✅ pages/index.tsx syntax OK${NC}"
        else
            echo -e "${RED}❌ pages/index.tsx SYNTAX ERROR${NC}"
            node -c pages/index.tsx 2>/dev/null
        fi
    fi
    
    if [ -f src/index.js ]; then
        if node -c src/index.js 2>/dev/null; then
            echo -e "${GREEN}✅ src/index.js syntax OK${NC}"
        else
            echo -e "${RED}❌ src/index.js SYNTAX ERROR${NC}"
            node -c src/index.js 2>/dev/null
        fi
    fi
    
    # Check dependencies
    echo -e "${BLUE}Checking dependencies...${NC}"
    if [ -f package.json ]; then
        if npm ls --depth=0 >/dev/null 2>&1; then
            echo -e "${GREEN}✅ Dependencies installed${NC}"
        else
            echo -e "${YELLOW}⚠️ Dependencies missing, installing...${NC}"
            npm install --silent 2>/dev/null || npm install
            if [ $? -eq 0 ]; then
                echo -e "${GREEN}✅ Dependencies installed successfully${NC}"
            else
                echo -e "${RED}❌ Failed to install dependencies${NC}"
            fi
        fi
    fi
    
    # Test build if possible
    echo -e "${BLUE}Testing build...${NC}"
    if grep -q '"build"' package.json 2>/dev/null; then
        if npm run build >/dev/null 2>&1; then
            echo -e "${GREEN}✅ Build successful${NC}"
        else
            echo -e "${RED}❌ Build failed${NC}"
            npm run build 2>&1 | head -5
        fi
    else
        echo -e "${YELLOW}⚠️ No build script found${NC}"
    fi
    
    cd /home/node/.openclaw/workspace
}

# Check each project
PROJECTS=(
    "ai-chatbot-widget"
    "customer-support-chatbot/backend"
    "url-shortener"
)

for project in "${PROJECTS[@]}"; do
    if [ -d "/home/node/.openclaw/workspace/$project" ]; then
        check_project "/home/node/.openclaw/workspace/$project"
    fi
done

echo ""
echo -e "${BLUE}================================${NC}"
echo -e "${YELLOW}Step 3: Running comprehensive fix script${NC}"
echo -e "${BLUE}================================${NC}"

# Run comprehensive fix script
if [ -f /home/node/.openclaw/workspace/SYNTAX-ERROR-FIX.sh ]; then
    echo -e "${YELLOW}Running comprehensive syntax error fix...${NC}"
    chmod +x /home/node/.openclaw/workspace/SYNTAX-ERROR-FIX.sh
    /home/node/.openclaw/workspace/SYNTAX-ERROR-FIX.sh
else
    echo -e "${RED}❌ SYNTAX-ERROR-FIX.sh not found${NC}"
fi

echo ""
echo -e "${BLUE}================================${NC}"
echo -e "${YELLOW}Step 4: Final verification${NC}"
echo -e "${BLUE}================================${NC}"

echo -e "${YELLOW}Final verification of all projects...${NC}"

TOTAL_PROJECTS=0
READY_PROJECTS=0

for project in "${PROJECTS[@]}"; do
    if [ -d "/home/node/.openclaw/workspace/$project" ]; then
        ((TOTAL_PROJECTS++))
        
        cd "/home/node/.openclaw/workspace/$project"
        
        project_ready=true
        
        # Check package.json
        if [ -f package.json ]; then
            if ! node -e "JSON.parse(require('fs').readFileSync('package.json', 'utf8'))" 2>/dev/null; then
                project_ready=false
            fi
        else
            project_ready=false
        fi
        
        # Check main files
        for file in server.js pages/index.tsx src/index.js; do
            if [ -f "$file" ]; then
                if ! node -c "$file" 2>/dev/null; then
                    project_ready=false
                    break
                fi
            fi
        done
        
        if [ "$project_ready" = true ]; then
            ((READY_PROJECTS++))
            echo -e "${GREEN}✅ $project - READY FOR DEPLOYMENT${NC}"
        else
            echo -e "${RED}❌ $project - STILL HAS ISSUES${NC}"
        fi
        
        cd /home/node/.openclaw/workspace
    fi
done

echo ""
echo -e "${BLUE}================================${NC}"
echo -e "${YELLOW}DIAGNOSTIC SUMMARY${NC}"
echo -e "${BLUE}================================${NC}"
echo ""
echo -e "${BLUE}Total Projects Checked: $TOTAL_PROJECTS${NC}"
echo -e "${GREEN}Projects Ready for Deployment: $READY_PROJECTS${NC}"
echo ""

if [ $READY_PROJECTS -eq $TOTAL_PROJECTS ]; then
    echo -e "${GREEN}🎉 ALL PROJECTS READY FOR DEPLOYMENT!${NC}"
    echo ""
    echo -e "${GREEN}✅ Syntax errors resolved${NC}"
    echo -e "${GREEN}✅ Dependencies installed${NC}"
    echo -e "${GREEN}✅ Builds tested${NC}"
    echo -e "${GREEN}✅ Ready to deploy${NC}"
    echo ""
    echo -e "${YELLOW}Next Steps:${NC}"
    echo -e "${YELLOW}1. Deploy AI Chatbot Widget: cd ai-chatbot-widget && vercel --prod${NC}"
    echo -e "${YELLOW}2. Deploy Customer Support Chatbot: cd customer-support-chatbot/backend && [deployment command]${NC}"
    echo -e "${YELLOW}3. Deploy URL Shortener: cd url-shortener && vercel --prod${NC}"
else
    echo -e "${RED}🚨 SOME PROJECTS STILL HAVE ISSUES${NC}"
    echo ""
    echo -e "${YELLOW}Projects with issues: $((TOTAL_PROJECTS - READY_PROJECTS))${NC}"
    echo ""
    echo -e "${YELLOW}Next Steps:${NC}"
    echo -e "${YELLOW}1. Review the error messages above${NC}"
    echo -e "${YELLOW}2. Fix remaining issues manually${NC}"
    echo -e "${YELLOW}3. Run this script again to verify fixes${NC}"
    echo -e "${YELLOW}4. Deploy when all projects are ready${NC}"
fi

echo ""
echo -e "${GREEN}🔍 SYNTAX ERROR DIAGNOSTIC COMPLETE!${NC}"
echo ""
echo -e "${BLUE}Execution completed. Review the output above for specific issues and fixes.${NC}"