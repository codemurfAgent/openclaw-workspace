#!/bin/bash
# Autonomous Monitoring System - Startup Script

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "========================================"
echo "Autonomous Monitoring System"
echo "========================================"
echo ""

# Create logs directory
mkdir -p logs

# Check if config exists
if [ ! -f "config.json" ]; then
    echo "ERROR: config.json not found!"
    exit 1
fi

# Check if policy exists
if [ ! -f "policy.json" ]; then
    echo "ERROR: policy.json not found!"
    exit 1
fi

echo "Configuration loaded"
echo ""

# Parse arguments
MODE="${1:-continuous}"
CONFIG="${2:-config.json}"

case "$MODE" in
    once)
        echo "Running single monitoring cycle..."
        python3 orchestrator.py --once --config "$CONFIG"
        ;;
    continuous|*)
        echo "Starting continuous monitoring..."
        echo "Press Ctrl+C to stop"
        echo ""
        python3 orchestrator.py --continuous --config "$CONFIG"
        ;;
esac
