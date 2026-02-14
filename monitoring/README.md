# Autonomous Monitoring System

**Team:** Eric (Monitor) → Alex (Diagnose) → Devin (Fix) → Ben (Approve)

---

## Quick Start

### 1. Run Initial Health Check (Eric)
```bash
cd /home/node/.openclaw/workspace/monitoring
python3 monitor.py
```

### 2. Diagnose Any Issues (Alex)
```bash
python3 diagnose.py
```

### 3. Schedule Periodic Monitoring
```bash
# Via OpenClaw cron (recommended)
openclaw cron add --name "monitoring:health-check" \
  --schedule '{"kind":"every","everyMs":300000}' \
  --payload '{"kind":"systemEvent","text":"Run autonomous health check"}' \
  --sessionTarget "main"
```

---

## Team Workflow

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   Eric      │ →  │   Alex      │ →  │   Devin     │ →  │    Ben      │
│  (Monitor)  │    │ (Diagnose)  │    │   (Fix)     │    │ (Approve)   │
└─────────────┘    └─────────────┘    └─────────────┘    └─────────────┘
      ↓                  ↓                  ↓                  ↓
  Check Logs        Root Cause       Code/Config       Policy Check
  Alert Issues      Analysis          Fix Review        Authorization
```

---

## Files

| File | Role | Description |
|------|------|-------------|
| `AUTONOMOUS_TEAM.md` | Team Charter | Roles, policies, workflows |
| `monitor.py` | Eric | Health checks and alerting |
| `diagnose.py` | Alex | Root cause analysis |
| `setup_cron.sh` | Setup | Cron job configuration |
| `logs/` | All | Check logs and reports |

---

## Alert Levels

| Level | Description | Response Time |
|-------|-------------|---------------|
| **P1 - Critical** | System down, data loss, security breach | 5 minutes |
| **P2 - High** | Degraded performance, build failures | 1 hour |
| **P3 - Medium** | Non-blocking issues, minor bugs | 24 hours |

---

## What's Monitored

✅ **System Health**
- Application uptime
- Database connectivity
- API response times
- Error rates

✅ **Deployments**
- Vercel deployment status
- Build failures
- Rollback events

✅ **Code Quality**
- GitHub PR status
- CI/CD failures
- Security vulnerabilities

---

## Next Steps

1. **Configure endpoints** - Add your application URLs to `monitor.py`
2. **Set up GitHub repo** - Update `check_github_status()` with your repo
3. **Schedule cron jobs** - Use `setup_cron.sh` or OpenClaw cron
4. **Test the workflow** - Run a manual health check and diagnosis
5. **Review alerts** - Adjust thresholds in `monitor.py` as needed

---

## Manual Trigger

To run the full monitoring workflow manually:

```bash
cd /home/node/.openclaw/workspace/monitoring
python3 monitor.py && python3 diagnose.py
```

Logs will be saved to `logs/` directory.
