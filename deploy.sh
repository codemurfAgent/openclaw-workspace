#!/bin/bash

# Vercel Deployment Script
# Deploys all ready projects to Vercel

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Project configurations
PROJECTS=(
  "url-shortener:/home/node/.openclaw/workspace/url-shortener"
  "ai-chatbot-widget:/home/node/.openclaw/workspace/ai-chatbot-widget"
)

# Function to print colored output
print_status() {
  local color=$1
  local message=$2
  echo -e "${color}${message}${NC}"
}

# Function to check if command exists
command_exists() {
  command -v "$1" >/dev/null 2>&1
}

# Check prerequisites
print_status "$BLUE" "Checking prerequisites..."

if ! command_exists vercel; then
    print_status "$RED" "❌ Vercel CLI not found. Installing..."
    npm install -g vercel
fi

if ! command_exists curl; then
    print_status "$RED" "❌ curl not found. Please install curl."
    exit 1
fi

# Check if logged in to Vercel
print_status "$BLUE" "Checking Vercel authentication..."
if ! vercel whoami >/dev/null 2>&1; then
    print_status "$YELLOW" "⚠️  Not logged in to Vercel. Please run: vercel login"
    exit 1
fi

print_status "$GREEN" "✅ Prerequisites checked"

# Deploy each project
for project in "${PROJECTS[@]}"; do
    IFS=':' read -r name path <<< "$project"

    print_status "$BLUE" "=========================================="
    print_status "$BLUE" "Deploying: $name"
    print_status "$BLUE" "Path: $path"
    print_status "$BLUE" "=========================================="

    if [ ! -d "$path" ]; then
        print_status "$RED" "❌ Project directory not found: $path"
        continue
    fi

    cd "$path"

    # Check if package.json exists
    if [ ! -f "package.json" ]; then
        print_status "$RED" "❌ No package.json found in $path"
        continue
    fi

    # Install dependencies if node_modules doesn't exist
    if [ ! -d "node_modules" ]; then
        print_status "$YELLOW" "📦 Installing dependencies..."
        npm install
    fi

    # Build if it's a Next.js project
    if grep -q '"next"' package.json; then
        print_status "$YELLOW" "🔨 Building Next.js project..."
        npm run build
    fi

    # Deploy to Vercel
    print_status "$YELLOW" "🚀 Deploying to Vercel..."
    if vercel --prod --yes; then
        print_status "$GREEN" "✅ $name deployed successfully"
    else
        print_status "$RED" "❌ Failed to deploy $name"
        continue
    fi

    # Get the deployment URL
    DEPLOYMENT_URL=$(vercel ls --prod 2>/dev/null | head -n 1 | awk '{print $2}')
    if [ -n "$DEPLOYMENT_URL" ]; then
        print_status "$GREEN" "🌐 URL: $DEPLOYMENT_URL"

        # Verify deployment
        print_status "$YELLOW" "🔍 Verifying deployment..."
        if curl -s -o /dev/null -w "%{http_code}" "$DEPLOYMENT_URL" | grep -q "200\|301\|302"; then
            print_status "$GREEN" "✅ Deployment verified (HTTP 200/301/302)"
        else
            print_status "$YELLOW" "⚠️  Deployment may have issues (HTTP status not 200/301/302)"
        fi
    fi

    cd - > /dev/null
done

# Summary
print_status "$BLUE" "=========================================="
print_status "$BLUE" "Deployment Summary"
print_status "$BLUE" "=========================================="

for project in "${PROJECTS[@]}"; do
    IFS=':' read -r name path <<< "$project"
    if [ -d "$path" ]; then
        cd "$path"
        DEPLOYMENT_URL=$(vercel ls --prod 2>/dev/null | head -n 1 | awk '{print $2}')
        if [ -n "$DEPLOYMENT_URL" ]; then
            print_status "$GREEN" "✅ $name: $DEPLOYMENT_URL"
        else
            print_status "$YELLOW" "⚠️  $name: No production deployment found"
        fi
        cd - > /dev/null
    else
        print_status "$RED" "❌ $name: Directory not found"
    fi
done

print_status "$BLUE" "=========================================="
print_status "$GREEN" "Deployment process completed!"
print_status "$BLUE" "=========================================="
