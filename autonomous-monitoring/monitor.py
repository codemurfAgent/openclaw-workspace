#!/usr/bin/env python3
"""
Autonomous Monitoring System - Monitor Agent (Eric)
Continuous scanning and issue detection
"""

import json
import time
import subprocess
from datetime import datetime
from pathlib import Path
from typing import List, Dict, Any


class MonitorAgent:
    """Eric - The monitoring agent"""

    def __init__(self, config_path: str):
        self.config = self.load_config(config_path)
        self.agent_config = self.config["agents"]["eric"]
        self.issues_log = Path("logs/issues.json")
        self.issues_log.parent.mkdir(parents=True, exist_ok=True)

    def load_config(self, path: str) -> Dict:
        with open(path, "r") as f:
            return json.load(f)

    def scan(self) -> List[Dict[str, Any]]:
        """Perform a full scan and return issues found"""
        issues = []

        for project_path in self.config["monitoring"]["projectPaths"]:
            issues.extend(self.scan_project(project_path))

        return issues

    def scan_project(self, project_path: str) -> List[Dict[str, Any]]:
        """Scan a single project for issues"""
        issues = []
        project = Path(project_path)

        if not project.exists():
            return issues

        # Check for errors in logs
        issues.extend(self.check_errors(project))

        # Check for security issues
        issues.extend(self.check_security(project))

        # Check test failures
        issues.extend(self.check_tests(project))

        # Check performance issues
        issues.extend(self.check_performance(project))

        return issues

    def check_errors(self, project: Path) -> List[Dict[str, Any]]:
        """Check for error patterns in logs and code"""
        issues = []

        # Look for error logs
        log_files = list(project.rglob("*.log")) + list(project.rglob("logs/*.txt"))

        for log_file in log_files:
            try:
                result = subprocess.run(
                    ["grep", "-i", "error", str(log_file)],
                    capture_output=True,
                    text=True
                )
                if result.stdout and result.returncode == 0:
                    issues.append({
                        "type": "error",
                        "severity": "high",
                        "source": str(log_file),
                        "message": f"Errors found in {log_file.name}",
                        "details": result.stdout.split("\n")[:5],
                        "detected_at": datetime.utcnow().isoformat()
                    })
            except Exception:
                pass

        return issues

    def check_security(self, project: Path) -> List[Dict[str, Any]]:
        """Check for common security issues"""
        issues = []

        # Look for common patterns
        security_patterns = [
            "password =",
            "api_key =",
            "secret =",
            "token =",
            "aws_access_key"
        ]

        for pattern in security_patterns:
            try:
                result = subprocess.run(
                    ["grep", "-r", pattern, str(project), "--include=*.js", "--include=*.ts", "--include=*.py"],
                    capture_output=True,
                    text=True
                )
                if result.stdout and result.returncode == 0:
                    issues.append({
                        "type": "security",
                        "severity": "critical",
                        "source": str(project),
                        "message": f"Potential security issue: '{pattern}' found in code",
                        "detected_at": datetime.utcnow().isoformat()
                    })
            except Exception:
                pass

        return issues

    def check_tests(self, project: Path) -> List[Dict[str, Any]]:
        """Check for test failures"""
        issues = []

        # Look for test directories
        test_dirs = list(project.rglob("test")) + list(project.rglob("tests")) + list(project.rglob("__tests__"))

        for test_dir in test_dirs:
            if test_dir.is_dir():
                # Try running tests if package.json or setup.py exists
                pkg_json = project / "package.json"
                if pkg_json.exists():
                    try:
                        result = subprocess.run(
                            ["npm", "test", "--", "--watchAll=false"],
                            cwd=str(project),
                            capture_output=True,
                            text=True,
                            timeout=60
                        )
                        if result.returncode != 0:
                            issues.append({
                                "type": "test_failure",
                                "severity": "medium",
                                "source": str(project),
                                "message": "Tests failed",
                                "details": result.stdout[-500:] if result.stdout else result.stderr[-500:],
                                "detected_at": datetime.utcnow().isoformat()
                            })
                    except subprocess.TimeoutExpired:
                        issues.append({
                            "type": "test_timeout",
                            "severity": "medium",
                            "source": str(project),
                            "message": "Tests timed out",
                            "detected_at": datetime.utcnow().isoformat()
                        })
                    except Exception:
                        pass

        return issues

    def check_performance(self, project: Path) -> List[Dict[str, Any]]:
        """Check for performance issues"""
        issues = []

        # Look for large files (>1MB)
        for large_file in project.rglob("*"):
            try:
                if large_file.is_file() and large_file.stat().st_size > 1024 * 1024:
                    if not any(large_file.suffix.endswith(ext) for ext in [".png", ".jpg", ".jpeg", ".gif", ".zip", ".tar"]):
                        issues.append({
                            "type": "performance",
                            "severity": "low",
                            "source": str(large_file),
                            "message": f"Large file detected: {large_file.name} ({large_file.stat().st_size / 1024 / 1024:.2f} MB)",
                            "detected_at": datetime.utcnow().isoformat()
                        })
            except Exception:
                pass

        return issues

    def log_issue(self, issue: Dict[str, Any]):
        """Log an issue to the issues log file"""
        issues = []

        if self.issues_log.exists():
            with open(self.issues_log, "r") as f:
                issues = json.load(f)

        issue["id"] = f"issue_{len(issues) + 1}_{int(time.time())}"
        issue["status"] = "open"
        issues.append(issue)

        with open(self.issues_log, "w") as f:
            json.dump(issues, f, indent=2)

    def run(self):
        """Main monitoring loop"""
        print(f"[{datetime.now().isoformat()}] Eric (Monitor) starting scan...")

        issues = self.scan()

        if issues:
            print(f"[{datetime.now().isoformat()}] Eric detected {len(issues)} issue(s):")
            for issue in issues:
                self.log_issue(issue)
                print(f"  - [{issue['severity'].upper()}] {issue['message']}")
        else:
            print(f"[{datetime.now().isoformat()}] Eric: No issues found")

        return issues


if __name__ == "__main__":
    agent = MonitorAgent("config.json")
    agent.run()
