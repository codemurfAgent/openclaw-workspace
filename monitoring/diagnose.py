#!/usr/bin/env python3
"""
Autonomous Monitoring System - Alex's Diagnosis Module
Analyzes issues and provides root cause analysis.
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
    log_file = LOG_DIR / f"diagnose_{datetime.now().strftime('%Y-%m-%d')}.log"
    with open(log_file, "a") as f:
        f.write(f"{timestamp} [{level}] {message}\n")
    print(f"[{level}] {message}")

def diagnose_vercel_failure(deployment_data):
    """Diagnose Vercel deployment failures"""
    diagnosis = {
        "category": "deployment",
        "severity": "unknown",
        "root_cause": [],
        "recommended_action": []
    }

    if not deployment_data:
        diagnosis["severity"] = "P2"
        diagnosis["root_cause"].append("No deployment data available")
        diagnosis["recommended_action"].append("Check Vercel CLI authentication: vercel whoami")
        return diagnosis

    # Check for recent failures
    failed = [d for d in deployment_data if d.get("ready") == False]
    if failed:
        diagnosis["severity"] = "P2"
        diagnosis["root_cause"].append(f"{len(failed)} recent deployment(s) not ready")

        for dep in failed[:3]:  # Analyze first 3 failures
            log(f"  Analyzing deployment: {dep.get('name', 'unknown')}")

        diagnosis["recommended_action"].extend([
            "Check build logs: vercel logs <deployment-url>",
            "Verify environment variables: vercel env ls",
            "Check build configuration"
        ])
    else:
        diagnosis["severity"] = "P3"
        diagnosis["root_cause"].append("No recent failures detected")
        diagnosis["recommended_action"].append("Monitor for new issues")

    return diagnosis

def diagnose_github_failure(run_data):
    """Diagnose GitHub CI/CD failures"""
    diagnosis = {
        "category": "ci_cd",
        "severity": "unknown",
        "root_cause": [],
        "recommended_action": []
    }

    if not run_data:
        diagnosis["severity"] = "P3"
        diagnosis["root_cause"].append("No CI/CD data available")
        return diagnosis

    # Check for failed runs
    failed_runs = [r for r in run_data if r.get("conclusion") == "failure"]
    if failed_runs:
        diagnosis["severity"] = "P1" if len(failed_runs) >= 3 else "P2"
        diagnosis["root_cause"].append(f"{len(failed_runs)} failed CI run(s)")

        # Get details for failed runs
        for run in failed_runs[:2]:
            run_id = run.get("databaseId")
            if run_id:
                log(f"  Checking failed run: {run_id}")
                # In real implementation, would get detailed logs here

        diagnosis["recommended_action"].extend([
            "View failed logs: gh run view <run-id> --log-failed",
            "Check recent commits: gh log -10",
            "Review test failures"
        ])
    else:
        diagnosis["severity"] = "P3"
        diagnosis["root_cause"].append("No CI/CD failures detected")

    return diagnosis

def diagnose_endpoint_failure(endpoint, status_data):
    """Diagnose endpoint health issues"""
    diagnosis = {
        "category": "endpoint",
        "severity": "unknown",
        "root_cause": [],
        "recommended_action": []
    }

    status = status_data.get("status", "unknown")
    code = status_data.get("code", 0)

    if status == "ok":
        diagnosis["severity"] = "P3"
        diagnosis["root_cause"].append("Endpoint healthy")
        return diagnosis

    if 400 <= code < 500:
        diagnosis["severity"] = "P2"
        diagnosis["root_cause"].append(f"Client error: HTTP {code}")
        diagnosis["recommended_action"].extend([
            "Check API documentation",
            "Verify request parameters",
            "Check authentication"
        ])
    elif code >= 500:
        diagnosis["severity"] = "P1"
        diagnosis["root_cause"].append(f"Server error: HTTP {code}")
        diagnosis["recommended_action"].extend([
            "Check server logs",
            "Verify server health",
            "Check for recent deployments"
        ])
    elif status == "error":
        diagnosis["severity"] = "P2"
        diagnosis["root_cause"].append(f"Connection error: {status_data.get('message', 'unknown')}")
        diagnosis["recommended_action"].extend([
            "Check network connectivity",
            "Verify URL is correct",
            "Check DNS resolution"
        ])

    return diagnosis

def diagnose_health_check(results_file):
    """Diagnose issues from a health check results file"""
    with open(results_file, "r") as f:
        results = json.load(f)

    diagnosis = {
        "timestamp": datetime.now().isoformat(),
        "source_file": str(results_file),
        "issues": [],
        "overall_severity": "P3"
    }

    checks = results.get("checks", {})

    # Diagnose Vercel issues
    if "vercel" in checks:
        vercel_diagnosis = diagnose_vercel_failure(checks["vercel"].get("deployments", []))
        diagnosis["issues"].append(vercel_diagnosis)

    # Diagnose GitHub issues
    if "github" in checks:
        github_diagnosis = diagnose_github_failure(checks["github"].get("runs", []))
        diagnosis["issues"].append(github_diagnosis)

    # Diagnose endpoint issues
    if "endpoints" in checks:
        for endpoint, data in checks["endpoints"].items():
            endpoint_diagnosis = diagnose_endpoint_failure(endpoint, data)
            diagnosis["issues"].append(endpoint_diagnosis)

    # Calculate overall severity
    severities = [issue.get("severity", "P3") for issue in diagnosis["issues"]]
    if "P1" in severities:
        diagnosis["overall_severity"] = "P1"
    elif "P2" in severities:
        diagnosis["overall_severity"] = "P2"

    return diagnosis

def main():
    """Main diagnosis function"""
    if len(sys.argv) > 1:
        results_file = Path(sys.argv[1])
    else:
        # Find most recent health check file
        log_dir = Path("/home/node/.openclaw/workspace/monitoring/logs")
        results_files = sorted(log_dir.glob("health_check_*.json"), reverse=True)
        if results_files:
            results_file = results_files[0]
        else:
            log("No health check results found", "ERROR")
            sys.exit(1)

    log(f"=== Diagnosing Issues from {results_file.name} ===")

    diagnosis = diagnose_health_check(results_file)

    # Output diagnosis
    print("\n" + "="*60)
    print("DIAGNOSIS REPORT")
    print("="*60)
    print(f"Overall Severity: {diagnosis['overall_severity']}")
    print(f"Issues Found: {len(diagnosis['issues'])}")
    print("\n")

    for i, issue in enumerate(diagnosis["issues"], 1):
        print(f"Issue #{i}: {issue.get('category', 'unknown')}")
        print(f"  Severity: {issue.get('severity', 'unknown')}")
        print(f"  Root Causes:")
        for cause in issue.get("root_cause", []):
            print(f"    - {cause}")
        print(f"  Recommended Actions:")
        for action in issue.get("recommended_action", []):
            print(f"    - {action}")
        print()

    # Save diagnosis
    diagnosis_file = LOG_DIR / f"diagnosis_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
    with open(diagnosis_file, "w") as f:
        json.dump(diagnosis, f, indent=2)

    log(f"Diagnosis saved to {diagnosis_file}")

    if diagnosis["overall_severity"] == "P1":
        log("=== CRITICAL ISSUES FOUND - IMMEDIATE ACTION REQUIRED ===", "ERROR")
        sys.exit(1)
    elif diagnosis["overall_severity"] == "P2":
        log("=== HIGH SEVERITY ISSUES FOUND ===", "WARN")
        sys.exit(0)
    else:
        log("=== No critical issues found ===")
        sys.exit(0)

if __name__ == "__main__":
    main()
