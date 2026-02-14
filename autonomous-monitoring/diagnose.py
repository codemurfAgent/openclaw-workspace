#!/usr/bin/env python3
"""
Autonomous Monitoring System - Diagnostician Agent (Alex)
Analyzes issues and determines root causes
"""

import json
import os
from datetime import datetime
from pathlib import Path
from typing import List, Dict, Any, Optional


class DiagnosticianAgent:
    """Alex - The diagnostician agent"""

    def __init__(self, config_path: str):
        self.config = self.load_config(config_path)
        self.agent_config = self.config["agents"]["alex"]
        self.issues_log = Path("logs/issues.json")
        self.diagnoses_log = Path("logs/diagnoses.json")
        self.diagnoses_log.parent.mkdir(parents=True, exist_ok=True)

    def load_config(self, path: str) -> Dict:
        with open(path, "r") as f:
            return json.load(f)

    def get_open_issues(self) -> List[Dict[str, Any]]:
        """Get all open issues from the log"""
        if not self.issues_log.exists():
            return []

        with open(self.issues_log, "r") as f:
            all_issues = json.load(f)

        return [issue for issue in all_issues if issue.get("status") == "open"]

    def diagnose_issue(self, issue: Dict[str, Any]) -> Dict[str, Any]:
        """Analyze an issue and determine root cause"""
        diagnosis = {
            "issue_id": issue["id"],
            "issue_type": issue["type"],
            "severity": issue["severity"],
            "root_cause": self.determine_root_cause(issue),
            "recommended_action": self.recommend_action(issue),
            "complexity": self.estimate_complexity(issue),
            "diagnosed_at": datetime.utcnow().isoformat(),
            "confidence": "high"
        }

        return diagnosis

    def determine_root_cause(self, issue: Dict[str, Any]) -> str:
        """Determine the likely root cause of an issue"""
        issue_type = issue["type"]
        message = issue.get("message", "")

        if issue_type == "error":
            if "timeout" in message.lower():
                return "Network timeout or slow service response"
            elif "permission" in message.lower() or "access denied" in message.lower():
                return "Insufficient permissions or authentication failure"
            elif "not found" in message.lower():
                return "Missing resource or incorrect path"
            else:
                return "Unhandled exception or error condition"

        elif issue_type == "security":
            if "password" in message.lower():
                return "Hardcoded credentials in source code"
            elif "api_key" in message.lower() or "token" in message.lower():
                return "Exposed API keys or tokens"
            else:
                return "Potential security vulnerability"

        elif issue_type == "test_failure":
            return "Test assertion failure or broken test logic"

        elif issue_type == "performance":
            return "Resource inefficiency or unoptimized code"

        return "Unknown cause - requires further investigation"

    def recommend_action(self, issue: Dict[str, Any]) -> str:
        """Recommend an action to fix the issue"""
        issue_type = issue["type"]
        severity = issue["severity"]

        if issue_type == "security" and severity == "critical":
            return "Immediately rotate credentials and remove from code. Use environment variables."
        elif issue_type == "error":
            return "Add error handling and logging to prevent recurrence"
        elif issue_type == "test_failure":
            return "Fix failing test or update code to match expected behavior"
        elif issue_type == "performance":
            return "Optimize code or consider caching/lazy loading"
        else:
            return "Investigate and implement appropriate fix"

    def estimate_complexity(self, issue: Dict[str, Any]) -> str:
        """Estimate the complexity of fixing this issue"""
        issue_type = issue["type"]
        severity = issue["severity"]

        if severity == "critical" or issue_type == "security":
            return "high"
        elif issue_type == "error":
            return "medium"
        elif issue_type == "test_failure":
            return "low"
        elif issue_type == "performance":
            return "medium"
        else:
            return "medium"

    def create_fix_plan(self, diagnosis: Dict[str, Any]) -> Dict[str, Any]:
        """Create a detailed fix plan based on the diagnosis"""
        complexity = diagnosis["complexity"]

        plan = {
            "diagnosis_id": f"diag_{diagnosis['issue_id']}",
            "issue_id": diagnosis["issue_id"],
            "steps": self.generate_fix_steps(diagnosis),
            "estimated_time": self.estimate_time(complexity),
            "files_to_modify": self.identify_files(diagnosis),
            "requires_tests": complexity != "low",
            "risk_level": complexity
        }

        return plan

    def generate_fix_steps(self, diagnosis: Dict[str, Any]) -> List[str]:
        """Generate step-by-step fix instructions"""
        issue_type = diagnosis["issue_type"]

        if issue_type == "security":
            return [
                "Identify all occurrences of sensitive data",
                "Remove hardcoded credentials from source code",
                "Add to environment variables or secrets manager",
                "Update documentation if needed",
                "Rotate exposed credentials"
            ]
        elif issue_type == "error":
            return [
                "Locate error source in code",
                "Add appropriate error handling",
                "Add logging for debugging",
                "Test error scenarios",
                "Document error conditions"
            ]
        elif issue_type == "test_failure":
            return [
                "Identify failing test",
                "Determine if test or code is incorrect",
                "Fix the issue",
                "Run tests to verify",
                "Add edge case tests if needed"
            ]
        elif issue_type == "performance":
            return [
                "Profile the code to find bottlenecks",
                "Implement optimizations",
                "Add caching if appropriate",
                "Benchmark before/after",
                "Document performance characteristics"
            ]
        else:
            return [
                "Investigate the issue",
                "Implement appropriate fix",
                "Test the fix",
                "Document changes"
            ]

    def estimate_time(self, complexity: str) -> str:
        """Estimate time to fix based on complexity"""
        estimates = {
            "low": "15-30 minutes",
            "medium": "1-2 hours",
            "high": "2-4 hours"
        }
        return estimates.get(complexity, "1-2 hours")

    def identify_files(self, diagnosis: Dict[str, Any]) -> List[str]:
        """Identify files that need modification"""
        # In a real implementation, this would parse the issue details
        # For now, return a placeholder
        return ["TBD - Will identify during fix phase"]

    def log_diagnosis(self, diagnosis: Dict[str, Any]):
        """Log a diagnosis to the diagnoses log file"""
        diagnoses = []

        if self.diagnoses_log.exists():
            with open(self.diagnoses_log, "r") as f:
                diagnoses = json.load(f)

        diagnoses.append(diagnosis)

        with open(self.diagnoses_log, "w") as f:
            json.dump(diagnoses, f, indent=2)

    def update_issue_status(self, issue_id: str, status: str):
        """Update the status of an issue"""
        if not self.issues_log.exists():
            return

        with open(self.issues_log, "r") as f:
            issues = json.load(f)

        for issue in issues:
            if issue.get("id") == issue_id:
                issue["status"] = status
                issue["updated_at"] = datetime.utcnow().isoformat()
                break

        with open(self.issues_log, "w") as f:
            json.dump(issues, f, indent=2)

    def run(self):
        """Main diagnosis loop"""
        print(f"[{datetime.now().isoformat()}] Alex (Diagnostician) starting analysis...")

        open_issues = self.get_open_issues()

        if not open_issues:
            print(f"[{datetime.now().isoformat()}] Alex: No open issues to diagnose")
            return []

        diagnoses = []
        for issue in open_issues:
            print(f"[{datetime.now().isoformat()}] Alex diagnosing issue: {issue['id']}")
            diagnosis = self.diagnose_issue(issue)
            self.log_diagnosis(diagnosis)
            self.update_issue_status(issue["id"], "diagnosed")
            diagnoses.append(diagnosis)
            print(f"  Root cause: {diagnosis['root_cause']}")
            print(f"  Recommended action: {diagnosis['recommended_action']}")

        return diagnoses


if __name__ == "__main__":
    agent = DiagnosticianAgent("config.json")
    agent.run()
