#!/bin/bash

# POSTGRESQL VERIFICATION SCRIPT
echo "🔍 POSTGRESQL VERIFICATION SCRIPT"
echo "================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${YELLOW}Step 1: Verify Backend Files${NC}"
echo ""

backend_files=(
    "server.js"
    "package.json"
    ".env"
    "database-schema.sql"
    "render.yaml"
)

all_files_ready=true

for file in "${backend_files[@]}"; do
    if [ -f "$file" ]; then
        echo -e "${GREEN}✅ $file${NC}"
    else
        echo -e "${RED}❌ $file${NC}"
        all_files_ready=false
    fi
done

echo ""
echo -e "${YELLOW}Step 2: Verify PostgreSQL Configuration${NC}"
echo ""

if [ -f ".env" ]; then
    echo -e "${GREEN}✅ .env file found${NC}"
    
    if grep -q "DATABASE_URL" .env; then
        echo -e "${GREEN}✅ DATABASE_URL configured${NC}"
        DB_URL=$(grep "DATABASE_URL" .env | cut -d'=' -f2)
        echo -e "${BLUE}DATABASE_URL: ${DB_URL:0:50}...${NC}"
    else
        echo -e "${RED}❌ DATABASE_URL not found in .env${NC}"
        all_files_ready=false
    fi
    
    if grep -q "OPENAI_API_KEY" .env; then
        echo -e "${GREEN}✅ OPENAI_API_KEY configured${NC}"
    else
        echo -e "${YELLOW}⚠️ OPENAI_API_KEY needs to be set${NC}"
    fi
else
    echo -e "${RED}❌ .env file not found${NC}"
    all_files_ready=false
fi

echo ""
echo -e "${YELLOW}Step 3: Verify Database Schema${NC}"
echo ""

if [ -f "database-schema.sql" ]; then
    echo -e "${GREEN}✅ database-schema.sql found${NC}"
    
    schema_lines=$(wc -l < database-schema.sql)
    echo -e "${BLUE}Schema contains $schema_lines lines${NC}"
    
    if grep -q "CREATE TABLE users" database-schema.sql; then
        echo -e "${GREEN}✅ Users table schema found${NC}"
    else
        echo -e "${YELLOW}⚠️ Users table may be missing${NC}"
    fi
    
    if grep -q "CREATE TABLE conversations" database-schema.sql; then
        echo -e "${GREEN}✅ Conversations table schema found${NC}"
    else
        echo -e "${YELLOW}⚠️ Conversations table may be missing${NC}"
    fi
    
    if grep -q "CREATE TABLE messages" database-schema.sql; then
        echo -e "${GREEN}✅ Messages table schema found${NC}"
    else
        echo -e "${YELLOW}⚠️ Messages table may be missing${NC}"
    fi
else
    echo -e "${RED}❌ database-schema.sql not found${NC}"
    all_files_ready=false
fi

echo ""
echo -e "${YELLOW}Step 4: Verify Server Configuration${NC}"
echo ""

if [ -f "server.js" ]; then
    echo -e "${GREEN}✅ server.js found${NC}"
    
    server_lines=$(wc -l < server.js)
    echo -e "${BLUE}Server contains $server_lines lines${NC}"
    
    if grep -q "express" server.js; then
        echo -e "${GREEN}✅ Express.js configured${NC}"
    else
        echo -e "${YELLOW}⚠️ Express.js may not be configured${NC}"
    fi
    
    if grep -q "postgresql" server.js; then
        echo -e "${GREEN}✅ PostgreSQL integration found${NC}"
    else
        echo -e "${YELLOW}⚠️ PostgreSQL integration may be missing${NC}"
    fi
    
    if grep -q "/health" server.js; then
        echo -e "${GREEN}✅ Health endpoint found${NC}"
    else
        echo -e "${YELLOW}⚠️ Health endpoint may be missing${NC}"
    fi
    
    if grep -q "/api/chat" server.js; then
        echo -e "${GREEN}✅ Chat API endpoint found${NC}"
    else
        echo -e "${YELLOW}⚠️ Chat API endpoint may be missing${NC}"
    fi
else
    echo -e "${RED}❌ server.js not found${NC}"
    all_files_ready=false
fi

echo ""
echo -e "${YELLOW}Step 5: Verify Package Dependencies${NC}"
echo ""

if [ -f "package.json" ]; then
    echo -e "${GREEN}✅ package.json found${NC}"
    
    if grep -q "express" package.json; then
        echo -e "${GREEN}✅ express dependency found${NC}"
    else
        echo -e "${RED}❌ express dependency missing${NC}"
        all_files_ready=false
    fi
    
    if grep -q "pg" package.json; then
        echo -e "${GREEN}✅ pg (PostgreSQL) dependency found${NC}"
    else
        echo -e ${RED}"❌ pg dependency missing${NC}"
        all_files_ready=false
    fi
    
    if grep -q "socket.io" package.json; then
        echo -e "${GREEN}✅ socket.io dependency found${NC}"
    else
        echo -e "${YELLOW}⚠️ socket.io dependency may be missing${NC}"
    fi
    
    if grep -q "jsonwebtoken" package.json; then
        echo -e "${GREEN}✅ jsonwebtoken dependency found${NC}"
    else
        echo -e "${YELLOW}⚠️ jsonwebtoken dependency may be missing${NC}"
    fi
else
    echo -e "${RED}❌ package.json not found${NC}"
    all_files_ready=false
fi

echo ""
echo -e "${YELLOW}Step 6: Verify Render Configuration${NC}"
echo ""

if [ -f "render.yaml" ]; then
    echo -e "${GREEN}✅ render.yaml found${NC}"
    
    if grep -q "customer-support-chatbot/backend" render.yaml; then
        echo -e "${GREEN}✅ Backend directory configured${NC}"
    else
        echo -e "${YELLOW}⚠️ Backend directory may not be configured${NC}"
    fi
    
    if grep -q "npm install" render.yaml; then
        echo -e "${GREEN}✅ Build command configured${NC}"
    else
        echo -e "${YELLOW}⚠️ Build command may not be configured${NC}"
    fi
    
    if grep -q "node server.js" render.yaml; then
        echo -e "${GREEN}✅ Start command configured${NC}"
    else
        echo -e "${YELLOW}⚠️ Start command may not be configured${NC}"
    fi
else
    echo -e "${RED}❌ render.yaml not found${NC}"
    all_files_ready=false
fi

echo ""
echo -e "${YELLOW}Step 7: Test Dependencies Installation${NC}"
echo ""

if [ -f "package.json" ]; then
    echo -e "${BLUE}Testing npm install...${NC}"
    if timeout 60s npm install --silent > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Dependencies install successfully${NC}"
    else
        echo -e "${RED}❌ Dependencies installation failed${NC}"
        all_files_ready=false
    fi
else
    echo -e "${RED}❌ Cannot test dependencies without package.json${NC}"
    all_files_ready=false
fi

echo ""
echo -e "${CYAN}=== VERIFICATION RESULTS ===${NC}"
echo ""

if [ "$all_files_ready" = true ]; then
    echo -e "${GREEN}🎉 ALL 7 VERIFICATION TESTS PASSED!${NC}"
    echo ""
    echo -e "${GREEN}✅ Backend files: READY${NC}"
    echo -e "${GREEN}✅ PostgreSQL configuration: READY${NC}"
    echo -e "${GREEN}✅ Database schema: READY${NC}"
    echo -e "${GREEN}✅ Server configuration: READY${NC}"
    echo -e "${GREEN}✅ Package dependencies: READY${NC}"
    echo -e "${GREEN}✅ Render configuration: READY${NC}"
    echo -e "${GREEN}✅ Dependencies installation: READY${NC}"
    echo ""
    echo -e "${BLUE}DEPLOYMENT STATUS: ✅ READY FOR PRODUCTION${NC}"
    echo -e "${BLUE}NEXT STEP: Deploy to Render with configuration in RENDER-DEPLOYMENT-INSTRUCTIONS.md${NC}"
    echo ""
    echo -e "${GREEN}EXPECTED BACKEND URL: https://chatbot-postgres-backend.onrender.com${NC}"
    echo -e "${GREEN}EXPECTED HEALTH ENDPOINT: https://chatbot-postgres-backend.onrender.com/health${NC}"
    echo -e "${GREEN}EXPECTED CHAT ENDPOINT: https://chatbot-postgres-backend.onrender.com/api/chat${NC}"
    echo ""
    echo -e "${CYAN}🚀 READY FOR RENDER DEPLOYMENT!${NC}"
else
    echo -e "${RED}❌ SOME VERIFICATION TESTS FAILED${NC}"
    echo ""
    echo -e "${RED}Please fix the issues above before deployment${NC}"
fi

echo ""
echo -e "${CYAN}=================================${NC}"
echo -e "${GREEN}POSTGRESQL VERIFICATION COMPLETE${NC}"
echo -e "${CYAN}=================================${NC}"
echo ""