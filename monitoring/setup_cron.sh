#!/bin/bash
# Setup autonomous monitoring cron jobs

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$SCRIPT_DIR/logs"
mkdir -p "$LOG_DIR"

echo "Setting up autonomous monitoring cron jobs..."

# Health check cron (Eric) - runs every 5 minutes
echo "Creating health check cron job..."
cron_job_eric="*/5 * * * * cd $SCRIPT_DIR && /usr/bin/python3 monitor.py >> $LOG_DIR/cron_output.log 2>&1"

# Diagnosis cron (Alex) - runs after health check failures
echo "Creating diagnosis cron job..."
cron_job_alex="*/10 * * * * cd $SCRIPT_DIR && /usr/bin/python3 diagnose.py >> $LOG_DIR/cron_output.log 2>&1"

# Note: Dev (fixer) and Ben (approver) would be triggered manually or via alerts

# Write cron instructions to file
cat > "$SCRIPT_DIR/cron_jobs.txt" << EOF
# Autonomous Monitoring Cron Jobs
# To install, run: crontab -e and add these lines

# Eric - Health checks (every 5 minutes)
$cron_job_eric

# Alex - Diagnosis (every 10 minutes)
$cron_job_alex

EOF

echo "Cron job configurations written to $SCRIPT_DIR/cron_jobs.txt"
echo ""
echo "To install cron jobs manually:"
echo "1. Run: crontab -e"
echo "2. Copy the contents from $SCRIPT_DIR/cron_jobs.txt"
echo ""
echo "Alternatively, use OpenClaw cron tool for managed scheduling:"
echo "openclaw cron add --name 'monitoring:health-check' --schedule '*/5 * * * *' --payload '{\"kind\":\"systemEvent\",\"text\":\"Run health check\"}' --sessionTarget 'main'"
