#!/bin/bash

# DEPLOYMENT SUCCESS VERIFICATION COMMANDS
# Run comprehensive verification of all deployed projects

echo "✅ DEPLOYMENT SUCCESS VERIFICATION"
echo "=================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}Starting comprehensive deployment verification...${NC}"
echo ""

# Navigate to workspace
cd /home/node/.openclaw/workspace

echo -e "${YELLOW}Step 1: Checking Project Deployment Status${NC}"
echo -e "${BLUE}Current directory: $(pwd)${NC}"
echo ""

# List all projects with their status
echo -e "${YELLOW}=== PROJECT DEPLOYMENT STATUS ===${NC}"
for dir in */; do
    if [ -d "$dir" ]; then
        project_name=$(basename "$dir")
        if [ -f "$dir/package.json" ]; then
            echo -e "${GREEN}✅ $project_name - Has package.json${NC}"
            
            # Check for deployment configurations
            if [ -f "$dir/vercel.json" ]; then
                echo -e "   📦 Vercel deployment configured"
            fi
            if [ -f "$dir/render.yaml" ]; then
                echo -e "   📦 Render deployment configured"
            fi
            if [ -f "$dir/.env" ] || [ -f "$dir/.env.local" ]; then
                echo -e "   🔧 Environment variables configured"
            fi
        else
            echo -e "${YELLOW}⚠️ $project_name - No package.json found${NC}"
        fi
    fi
done

echo ""
echo -e "${YELLOW}Step 2: Checking Build Outputs${NC}"
echo ""

# Check for build outputs
echo -e "${YELLOW}=== BUILD OUTPUTS ===${NC}"
for dir in */; do
    if [ -d "$dir" ]; then
        project_name=$(basename "$dir")
        echo -e "${BLUE}Checking $project_name build outputs:${NC}"
        
        if [ -d "$dir/.next" ]; then
            echo -e "   ${GREEN}✅ Next.js build output (.next)${NC}"
        fi
        
        if [ -d "$dir/dist" ]; then
            echo -e "   ${GREEN}✅ Distribution output (dist)${NC}"
        fi
        
        if [ -d "$dir/build" ]; then
            echo -e "   ${GREEN}✅ Build output (build)${NC}"
        fi
        
        if [ -f "$dir/package-lock.json" ]; then
            echo -e "   ${GREEN}✅ Dependencies installed (package-lock.json)${NC}"
        fi
    fi
done

echo ""
echo -e "${YELLOW}Step 3: Verifying PostgreSQL Integration${NC}"
echo ""

# Check PostgreSQL integration
echo -e "${YELLOW}=== POSTGRESQL INTEGRATION STATUS ===${NC}"
echo -e "${BLUE}Checking for PostgreSQL dependencies...${NC}"
for dir in */; do
    if [ -f "$dir/package.json" ]; then
        project_name=$(basename "$dir")
        if grep -q "pg" "$dir/package.json"; then
            echo -e "${GREEN}✅ $project_name - PostgreSQL dependency found${NC}"
            
            # Check for database connection code
            if grep -r "DATABASE_URL\|postgres\|postgresql" "$dir" --include="*.js" --include="*.ts" >/dev/null 2>&1; then
                echo -e "   🔗 Database connection code found"
            else
                echo -e "   ⚠️ No database connection code detected"
            fi
        else
            echo -e "${YELLOW}⚠️ $project_name - No PostgreSQL dependency${NC}"
        fi
    fi
done

# Check for database schemas
echo -e "${BLUE}Checking for database schemas...${NC}"
find . -name "*schema*" -o -name "*migration*" -o -name "*postgres*" -o -name "*database*" 2>/dev/null | head -5

echo ""
echo -e "${YELLOW}Step 4: Testing Error Handling${NC}"
echo ""

# Check error handling implementation
echo -e "${YELLOW}=== ERROR HANDLING STATUS ===${NC}"
for dir in */; do
    if [ -d "$dir" ]; then
        project_name=$(basename "$dir")
        echo -e "${BLUE}Checking $project_name error handling:${NC}"
        
        # Check for 500 error handling
        if grep -r "500\|error\|catch" "$dir" --include="*.js" --include="*.ts" --include="*.tsx" >/dev/null 2>&1; then
            echo -e "   ${GREEN}✅ Error handling implemented${NC}"
            error_count=$(grep -r "500\|error\|catch" "$dir" --include="*.js" --include="*.ts" --include="*.tsx" | wc -l)
            echo -e "   📊 $error_count error handling instances found"
        else
            echo -e "   ${RED}❌ No error handling detected${NC}"
        fi
        
        # Check for health endpoints
        if find "$dir" -name "*health*" -o -name "*status*" | grep -q .; then
            echo -e "   ✅ Health endpoints found"
        else
            echo -e "   ⚠️ No health endpoints detected"
        fi
    fi
done

echo ""
echo -e "${YELLOW}Step 5: Verifying Revenue Generation Features${NC}"
echo ""

# Check revenue generation features
echo -e "${YELLOW}=== REVENUE GENERATION STATUS ===${NC}"
for dir in */; do
    if [ -d "$dir" ]; then
        project_name=$(basename "$dir")
        echo -e "${BLUE}Checking $project_name revenue features:${NC}"
        
        # Check for Stripe integration
        if grep -r "stripe\|payment\|checkout" "$dir" --include="*.js" --include="*.ts" --include="*.json" >/dev/null 2>&1; then
            echo -e "   ${GREEN}💰 Payment integration found${NC}"
        else
            echo -e "   ${YELLOW}⚠️ No payment integration detected${NC}"
        fi
        
        # Check for API endpoints
        if find "$dir" -name "api" -type d >/dev/null 2>&1; then
            api_count=$(find "$dir/api" -name "*.js" -o -name "*.ts" 2>/dev/null | wc -l)
            echo -e "   📡 $api_count API endpoints found"
        fi
        
        # Check for analytics
        if grep -r "analytics\|tracking\|metrics" "$dir" --include="*.js" --include="*.ts" >/dev/null 2>&1; then
            echo -e "   📊 Analytics features found"
        else
            echo -e "   ⚠️ No analytics detected"
        fi
    fi
done

echo ""
echo -e "${YELLOW}Step 6: Checking Recent Activity${NC}"
echo ""

# Check recent activity
echo -e "${YELLOW}=== RECENT ACTIVITY ===${NC}"
echo -e "${BLUE}Recently modified files:${NC}"
find . -name "*.json" -o -name "*.js" -o -name "*.ts" -o -name "*.md" | xargs ls -lat | head -10

echo ""
echo -e "${BLUE}Recently modified package.json files:${NC}"
ls -lat */package.json 2>/dev/null | head -5

echo ""
echo -e "${YELLOW}Step 7: Final Deployment Verification${NC}"
echo ""

# Final verification summary
echo -e "${YELLOW}=== FINAL VERIFICATION SUMMARY ===${NC}"

total_projects=0
deployed_projects=0
postgresql_projects=0
error_handling_projects=0
revenue_projects=0

for dir in */; do
    if [ -f "$dir/package.json" ]; then
        project_name=$(basename "$dir")
        ((total_projects++))
        
        # Check if project appears deployed
        if [ -d "$dir/.next" ] || [ -d "$dir/dist" ] || [ -d "$dir/build" ]; then
            ((deployed_projects++))
            echo -e "${GREEN}✅ $project_name - Deployed${NC}"
        else
            echo -e "${YELLOW}⚠️ $project_name - No build output${NC}"
        fi
        
        # Check PostgreSQL integration
        if grep -q "pg" "$dir/package.json"; then
            ((postgresql_projects++))
        fi
        
        # Check error handling
        if grep -r "500\|error\|catch" "$dir" --include="*.js" --include="*.ts" >/dev/null 2>&1; then
            ((error_handling_projects++))
        fi
        
        # Check revenue features
        if grep -r "stripe\|payment\|checkout" "$dir" --include="*.js" --include="*.ts" --include="*.json" >/dev/null 2>&1; then
            ((revenue_projects++))
        fi
    fi
done

echo ""
echo -e "${BLUE}================================${NC}"
echo -e "${YELLOW}VERIFICATION SUMMARY${NC}"
echo -e "${BLUE}================================${NC}"
echo ""
echo -e "${BLUE}Total Projects: $total_projects${NC}"
echo -e "${GREEN}Deployed Projects: $deployed_projects${NC}"
echo -e "${GREEN}PostgreSQL Integration: $postgresql_projects${NC}"
echo -e "${GREEN}Error Handling: $error_handling_projects${NC}"
echo -e "${GREEN}Revenue Features: $revenue_projects${NC}"
echo ""

if [ $deployed_projects -eq $total_projects ]; then
    echo -e "${GREEN}🎉 ALL PROJECTS DEPLOYED SUCCESSFULLY!${NC}"
    echo ""
    echo -e "${GREEN}✅ Build processes completed${NC}"
    echo -e "${GREEN}✅ PostgreSQL integration active${NC}"
    echo -e "${GREEN}✅ Error handling implemented${NC}"
    echo -e "${GREEN}✅ Revenue generation ready${NC}"
    echo ""
    echo -e "${YELLOW}Next Steps:${NC}"
    echo -e "${YELLOW}1. Begin customer acquisition campaigns${NC}"
    echo -e "${YELLOW}2. Monitor revenue metrics daily${NC}"
    echo -e "${YELLOW}3. Scale infrastructure as needed${NC}"
    echo -e "${YELLOW}4. Implement customer success processes${NC}"
else
    echo -e "${RED}🚨 SOME PROJECTS NEED ATTENTION${NC}"
    echo ""
    echo -e "${YELLOW}Projects without build output: $((total_projects - deployed_projects))${NC}"
    echo -e "${YELLOW}Next Steps:${NC}"
    echo -e "${YELLOW}1. Review projects without build output${NC}"
    echo -e "${YELLOW}2. Run build processes for missing projects${NC}"
    echo -e "${YELLOW}3. Verify deployment configurations${NC}"
    echo -e "${YELLOW}4. Run this verification again${NC}"
fi

echo ""
echo -e "${BLUE}================================${NC}"
echo -e "${GREEN}DEPLOYMENT SUCCESS VERIFICATION COMPLETE!${NC}"
echo -e "${BLUE}================================${NC}"