# Autonomous Monitoring System

A multi-agent system for continuous monitoring, diagnosis, and fixing code issues.

## Team Roles

- **Eric** — Monitor: Continuous scanning, alerting, and issue detection
- **Alex** — Diagnostician: Analyzes issues, determines root causes
- **Devin** — Fixer: Implements code fixes and solutions
- **Ben** — Approver: Reviews fixes against policy before deployment

## Workflow

```
┌─────────────┐
│    Eric     │  Monitor
│  (Scanning) │
└──────┬──────┘
       │ Issue detected
       ▼
┌─────────────┐
│    Alex     │  Diagnose
│  (Analyze)  │
└──────┬──────┘
       │ Root cause identified
       ▼
┌─────────────┐
│   Devin     │  Fix
│   (Code)    │
└──────┬──────┘
       │ Fix proposed
       ▼
┌─────────────┐
│    Ben      │  Approve
│  (Review)   │
└──────┬──────┘
       │ Approved (or rejected)
       ▼
   Deploy / Retry
```

## Configuration

Monitor behavior in `config.json`:
- Scan intervals
- Issue thresholds
- Policy boundaries
- Deployment rules
