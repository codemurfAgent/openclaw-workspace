#!/usr/bin/env python3
"""
Autonomous Monitoring System - Eric's Monitoring Module
Checks system health and triggers alerts when issues are detected.
"""

import json
import subprocess
import sys
from datetime import datetime
from pathlib import Path

LOG_DIR = Path("/home/node/.openclaw/workspace/monitoring/logs")
LOG_DIR.mkdir(parents=True, exist_ok=True)

def log(message, level="INFO"):
    """Log message with timestamp"""
    timestamp = datetime.now().isoformat()
    log_file = LOG_DIR / f"monitor_{datetime.now().strftime('%Y-%m-%d')}.log"
    with open(log_file, "a") as f:
        f.write(f"{timestamp} [{level}] {message}\n")
    print(f"[{level}] {message}")

def check_vercel_status():
    """Check Vercel deployment status"""
    try:
        result = subprocess.run(
            ["vercel", "ls", "--json"],
            capture_output=True,
            text=True,
            timeout=30
        )
        if result.returncode == 0:
            deployments = json.loads(result.stdout)
            log(f"✓ Vercel: {len(deployments)} recent deployments")
            return {"status": "ok", "deployments": deployments}
        else:
            log(f"✗ Vercel check failed: {result.stderr}", "ERROR")
            return {"status": "error", "message": result.stderr}
    except subprocess.TimeoutExpired:
        log("✗ Vercel check timeout", "ERROR")
        return {"status": "error", "message": "timeout"}
    except Exception as e:
        log(f"✗ Vercel check exception: {e}", "ERROR")
        return {"status": "error", "message": str(e)}

def check_github_status(repo="openclaw/openclaw"):
    """Check GitHub repository status"""
    try:
        # Check recent runs
        result = subprocess.run(
            ["gh", "run", "list", "--repo", repo, "--limit", "5", "--json", "conclusion,databaseId,createdAt,status"],
            capture_output=True,
            text=True,
            timeout=30
        )
        if result.returncode == 0:
            runs = json.loads(result.stdout)
            failed_runs = [r for r in runs if r.get("conclusion") == "failure"]
            if failed_runs:
                log(f"⚠ GitHub: {len(failed_runs)} failed CI runs", "WARN")
                return {"status": "warning", "failed_runs": failed_runs}
            log(f"✓ GitHub: All CI runs passing ({len(runs)} checked)")
            return {"status": "ok", "runs": runs}
        else:
            log(f"✗ GitHub check failed: {result.stderr}", "ERROR")
            return {"status": "error", "message": result.stderr}
    except subprocess.TimeoutExpired:
        log("✗ GitHub check timeout", "ERROR")
        return {"status": "error", "message": "timeout"}
    except Exception as e:
        log(f"✗ GitHub check exception: {e}", "ERROR")
        return {"status": "error", "message": str(e)}

def check_endpoint_health(url):
    """Check if a URL is responding"""
    try:
        result = subprocess.run(
            ["curl", "-s", "-o", "/dev/null", "-w", "%{http_code}", "-m", "10", url],
            capture_output=True,
            text=True,
            timeout=15
        )
        status_code = int(result.stdout)
        if status_code < 400:
            log(f"✓ Endpoint {url}: {status_code}")
            return {"status": "ok", "code": status_code}
        else:
            log(f"⚠ Endpoint {url}: {status_code}", "WARN")
            return {"status": "warning", "code": status_code}
    except Exception as e:
        log(f"✗ Endpoint {url}: {e}", "ERROR")
        return {"status": "error", "message": str(e)}

def main():
    """Run all health checks"""
    log("=== Starting Health Checks ===")

    results = {
        "timestamp": datetime.now().isoformat(),
        "checks": {}
    }

    # Check Vercel
    results["checks"]["vercel"] = check_vercel_status()

    # Check GitHub
    results["checks"]["github"] = check_github_status()

    # Check common endpoints (add your URLs here)
    endpoints = [
        "https://docs.openclaw.ai",
        "https://github.com/openclaw/openclaw"
    ]
    results["checks"]["endpoints"] = {}
    for endpoint in endpoints:
        results["checks"]["endpoints"][endpoint] = check_endpoint_health(endpoint)

    # Save results
    results_file = LOG_DIR / f"health_check_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
    with open(results_file, "w") as f:
        json.dump(results, f, indent=2)

    # Calculate overall status
    all_ok = all(
        check.get("status") in ["ok", "warning"]
        for check in results["checks"].values()
        if isinstance(check, dict)
    ) and all(
        endpoint.get("status") in ["ok", "warning"]
        for endpoint in results["checks"].get("endpoints", {}).values()
    )

    if all_ok:
        log("=== All checks completed ===")
        sys.exit(0)
    else:
        log("=== Health check completed with errors ===", "ERROR")
        sys.exit(1)

if __name__ == "__main__":
    main()
