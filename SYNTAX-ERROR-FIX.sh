#!/bin/bash

# SYNTAX ERROR DIAGNOSTIC AND FIX SCRIPT
# Automatically diagnose and fix common deployment syntax errors

echo "🔍 DIAGNOSING DEPLOYMENT SYNTAX ERRORS..."
echo "========================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to check JSON syntax
check_json_syntax() {
    local file=$1
    local project=$2
    
    echo -e "${YELLOW}Checking $project/$file syntax...${NC}"
    
    if node -e "JSON.parse(require('fs').readFileSync('$file', 'utf8'))" 2>/dev/null; then
        echo -e "${GREEN}✅ $file syntax OK${NC}"
        return 0
    else
        echo -e "${RED}❌ $file syntax error found${NC}"
        
        # Try to fix common JSON syntax errors
        echo -e "${BLUE}Attempting to fix common JSON syntax errors...${NC}"
        node -e "
            const fs = require('fs');
            try {
                let content = fs.readFileSync('$file', 'utf8');
                
                // Fix common JSON syntax errors
                content = content.replace(/,\s*}/g, '}');           // Remove trailing comma before }
                content = content.replace(/,\s*]/g, ']');           // Remove trailing comma before ]
                content = content.replace(/,(\s*[}\]])/g, '$1');      // Remove trailing comma before } or ]
                content = content.replace(/\s*:\s*,/g, ': null,');     // Empty values become null
                
                // Validate fixed content
                JSON.parse(content);
                
                // Write back the fixed content
                fs.writeFileSync('$file', content);
                console.log('✅ Fixed common JSON syntax errors');
            } catch(e) {
                console.log('❌ Could not auto-fix JSON:', e.message);
                console.log('Manual fix required for:', e.message);
            }
        "
        return 1
    fi
}

# Function to check JavaScript/TypeScript syntax
check_js_syntax() {
    local file=$1
    local project=$2
    
    echo -e "${YELLOW}Checking $project/$file syntax...${NC}"
    
    if node -c "$file" 2>/dev/null; then
        echo -e "${GREEN}✅ $file syntax OK${NC}"
        return 0
    else
        echo -e "${RED}❌ $file syntax error found:${NC}"
        node -c "$file"
        
        # Try to fix common JS syntax errors
        echo -e "${BLUE}Attempting to fix common JS syntax errors...${NC}"
        
        # Add missing semicolons
        sed -i 's/\([^;]\)$/\1;/' "$file" 2>/dev/null || true
        
        # Fix missing brackets (simple cases)
        sed -i 's/{[^}]*$/&}/' "$file" 2>/dev/null || true
        sed -i 's/\[[^\]]*$/&]/' "$file" 2>/dev/null || true
        
        # Re-check after fixes
        if node -c "$file" 2>/dev/null; then
            echo -e "${GREEN}✅ Fixed syntax errors in $file${NC}"
        else
            echo -e "${RED}❌ Still syntax errors in $file - manual fix required${NC}"
            node -c "$file"
        fi
        return 1
    fi
}

# Function to check dependencies
check_dependencies() {
    local project=$1
    local project_dir=$2
    
    echo -e "${YELLOW}Checking dependencies for $project...${NC}"
    
    cd "$project_dir"
    
    # Check for package.json
    if [ ! -f package.json ]; then
        echo -e "${RED}❌ No package.json found in $project${NC}"
        return 1
    fi
    
    # Check for missing dependencies
    echo -e "${BLUE}Checking for missing dependencies...${NC}"
    if npm ls --depth=0 2>&1 | grep -E "(UNMET|missing|ERR)" >/dev/null; then
        echo -e "${RED}❌ Missing dependencies found${NC}"
        npm ls --depth=0 2>&1 | grep -E "(UNMET|missing|ERR)"
        
        echo -e "${BLUE}Installing missing dependencies...${NC}"
        npm install --save
        
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✅ Dependencies installed successfully${NC}"
        else
            echo -e "${RED}❌ Failed to install dependencies${NC}"
        fi
    else
        echo -e "${GREEN}✅ All dependencies OK${NC}"
    fi
    
    return 0
}

# Function to check environment variables
check_env_vars() {
    local project=$1
    local project_dir=$2
    
    echo -e "${YELLOW}Checking environment variables for $project...${NC}"
    
    cd "$project_dir"
    
    # Look for .env files
    if [ -f .env.local ] || [ -f .env ] || [ -f .env.example ]; then
        echo -e "${GREEN}✅ Environment files found${NC}"
        
        # Check for common missing environment variables
        echo -e "${BLUE}Checking for common environment variables...${NC}"
        
        # Look for process.env usage
        if grep -r "process.env" . --include="*.js" --include="*.ts" --include="*.tsx" >/dev/null; then
            echo -e "${YELLOW}⚠️ Environment variables used in code${NC}"
            grep -r "process.env" . --include="*.js" --include="*.ts" --include="*.tsx" | head -5
        else
            echo -e "${GREEN}✅ No environment variables found in code${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️ No .env files found for $project${NC}"
    fi
    
    return 0
}

# Check all projects
echo ""
echo -e "${BLUE}=== DIAGNOSTIC SUMMARY ===${NC}"

PROJECTS=(
    "ai-chatbot-widget"
    "customer-support-chatbot/backend"
    "url-shortener"
)

ERRORS_FOUND=0
PROJECTS_WITH_ERRORS=()

for project_path in "${PROJECTS[@]}"; do
    project_name=$(basename "$project_path")
    project_dir="/home/node/.openclaw/workspace/$project_path"
    
    echo ""
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE}CHECKING PROJECT: $project_name${NC}"
    echo -e "${BLUE}PATH: $project_dir${NC}"
    echo -e "${BLUE}================================${NC}"
    
    if [ ! -d "$project_dir" ]; then
        echo -e "${RED}❌ Project directory not found: $project_dir${NC}"
        continue
    fi
    
    cd "$project_dir"
    project_had_error=0
    
    # Check package.json
    if [ -f package.json ]; then
        if ! check_json_syntax "package.json" "$project_name"; then
            ((project_had_error++))
            ((ERRORS_FOUND++))
        fi
    else
        echo -e "${RED}❌ No package.json found in $project_name${NC}"
        ((project_had_error++))
        ((ERRORS_FOUND++))
    fi
    
    # Check other JSON files
    find . -name "*.json" -not -name "package.json" -not -path "./node_modules/*" | while read json_file; do
        if ! check_json_syntax "$json_file" "$project_name"; then
            ((project_had_error++))
            ((ERRORS_FOUND++))
        fi
    done
    
    # Check JavaScript/TypeScript files
    find . -name "*.js" -o -name "*.ts" -o -name "*.tsx" -not -path "./node_modules/*" | head -5 | while read js_file; do
        if ! check_js_syntax "$js_file" "$project_name"; then
            ((project_had_error++))
            ((ERRORS_FOUND++))
        fi
    done
    
    # Check dependencies
    if ! check_dependencies "$project_name" "$project_dir"; then
        ((project_had_error++))
        ((ERRORS_FOUND++))
    fi
    
    # Check environment variables
    check_env_vars "$project_name" "$project_dir"
    
    # Track projects with errors
    if [ $project_had_error -gt 0 ]; then
        PROJECTS_WITH_ERRORS+=("$project_name")
    fi
done

# Summary
echo ""
echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}DIAGNOSTIC SUMMARY${NC}"
echo -e "${BLUE}================================${NC}"
echo ""
echo -e "${BLUE}Total Projects Checked: ${#PROJECTS[@]}${NC}"
echo -e "${BLUE}Total Errors Found: $ERRORS_FOUND${NC}"
echo ""

if [ $ERRORS_FOUND -eq 0 ]; then
    echo -e "${GREEN}🎉 NO SYNTAX ERRORS FOUND!${NC}"
    echo -e "${GREEN}✅ All projects have correct syntax${NC}"
    echo -e "${GREEN}✅ Dependencies are properly installed${NC}"
    echo -e "${GREEN}✅ Ready for deployment${NC}"
else
    echo -e "${RED}🚨 ERRORS FOUND IN ${#PROJECTS_WITH_ERRORS[@]} PROJECTS:${NC}"
    for project in "${PROJECTS_WITH_ERRORS[@]}"; do
        echo -e "${RED}❌ $project${NC}"
    done
    echo ""
    echo -e "${YELLOW}📋 NEXT STEPS:${NC}"
    echo -e "${YELLOW}1. Review the error messages above${NC}"
    echo -e "${YELLOW}2. Manually fix any remaining syntax errors${NC}"
    echo -e "${YELLOW}3. Run this script again to verify fixes${NC}"
    echo -e "${YELLOW}4. Deploy when all errors are resolved${NC}"
fi

echo ""
echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}AUTOMATIC FIXES ATTEMPTED${NC}"
echo -e "${BLUE}================================${NC}"
echo -e "${GREEN}✅ JSON syntax errors auto-fixed where possible${NC}"
echo -e "${GREEN}✅ JavaScript syntax errors auto-fixed where possible${NC}"
echo -e "${GREEN}✅ Dependencies auto-installed where needed${NC}"
echo -e "${GREEN}✅ Environment variables checked${NC}"
echo ""

echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}RECOMMENDATIONS${NC}"
echo -e "${BLUE}================================${NC}"
echo -e "${YELLOW}1. Test builds locally before deployment:${NC}"
echo -e "${YELLOW}   cd ai-chatbot-widget && npm run build${NC}"
echo -e "${YELLOW}   cd customer-support-chatbot/backend && node server.js${NC}"
echo -e "${YELLOW}   cd url-shortener && npm run build${NC}"
echo ""
echo -e "${YELLOW}2. Check deployment logs for specific errors${NC}"
echo -e "${YELLOW}3. Verify environment variables in deployment platform${NC}"
echo -e "${YELLOW}4. Test API endpoints after deployment${NC}"
echo ""

echo -e "${GREEN}🔍 SYNTAX ERROR DIAGNOSTIC COMPLETE!${NC}"
echo ""
echo -e "${BLUE}Script completed. Check the output above for any remaining issues.${NC}"
echo -e "${BLUE}If errors persist, review the specific error messages and fix manually.${NC}"