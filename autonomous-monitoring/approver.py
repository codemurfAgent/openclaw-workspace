#!/usr/bin/env python3
"""
Autonomous Monitoring System - Approver Agent (Ben)
Reviews fixes against policy before deployment
"""

import json
import re
from datetime import datetime
from pathlib import Path
from typing import List, Dict, Any


class ApproverAgent:
    """Ben - The approver agent"""

    def __init__(self, config_path: str):
        self.config = self.load_config(config_path)
        self.agent_config = self.config["agents"]["ben"]
        self.policy = self.load_policy(self.agent_config["policyFile"])
        self.fixes_log = Path("logs/fixes.json")
        self.approvals_log = Path("logs/approvals.json")
        self.approvals_log.parent.mkdir(parents=True, exist_ok=True)

    def load_config(self, path: str) -> Dict:
        with open(path, "r") as f:
            return json.load(f)

    def load_policy(self, policy_file: str) -> Dict:
        with open(policy_file, "r") as f:
            return json.load(f)

    def get_pending_fixes(self) -> List[Dict[str, Any]]:
        """Get all fixes pending approval"""
        if not self.fixes_log.exists():
            return []

        with open(self.fixes_log, "r") as f:
            fixes = json.load(f)

        return [fix for fix in fixes if fix.get("status") == "pending_approval"]

    def review_fix(self, fix: Dict[str, Any]) -> Dict[str, Any]:
        """Review a fix against policy"""
        review = {
            "fix_id": fix.get("fix_id", "unknown"),
            "issue_id": fix["issue_id"],
            "issue_type": fix["issue_type"],
            "fix_description": fix["fix_description"],
            "policy_checks": self.check_policy(fix),
            "approved": False,
            "reason": "",
            "conditions": [],
            "reviewed_at": datetime.utcnow().isoformat()
        }

        # Determine approval based on policy
        approval_decision = self.make_decision(fix, review["policy_checks"])

        review["approved"] = approval_decision["approved"]
        review["reason"] = approval_decision["reason"]
        review["conditions"] = approval_decision.get("conditions", [])

        return review

    def check_policy(self, fix: Dict[str, Any]) -> Dict[str, Any]:
        """Check if the fix complies with policy"""
        checks = {
            "files_count": {"passed": True, "details": ""},
            "lines_changed": {"passed": True, "details": ""},
            "tests_required": {"passed": True, "details": ""},
            "prohibited_patterns": {"passed": True, "details": ""},
            "complexity": {"passed": True, "details": ""},
            "security_review": {"passed": True, "details": ""}
        }

        # Check file count
        policy = self.config["policy"]
        files_count = len(fix.get("files_affected", []))
        if files_count > policy["maxFilesPerFix"]:
            checks["files_count"]["passed"] = False
            checks["files_count"]["details"] = f"Too many files: {files_count} > {policy['maxFilesPerFix']}"

        # Check for prohibited patterns
        prohibited = self.policy["rules"]["prohibited"]["patterns"]
        for pattern in prohibited:
            if pattern.lower() in fix["fix_description"].lower():
                checks["prohibited_patterns"]["passed"] = False
                checks["prohibited_patterns"]["details"] = f"Contains prohibited pattern: {pattern}"

        # Check if security issue requires manual review
        if fix["issue_type"] == "security":
            checks["security_review"]["passed"] = False
            checks["security_review"]["details"] = "Security changes require manual review"

        # Check complexity
        complexity = fix.get("estimated_time", "medium")
        if complexity == "high":
            checks["complexity"]["passed"] = False
            checks["complexity"]["details"] = "High complexity fix requires manual review"

        return checks

    def make_decision(self, fix: Dict[str, Any], policy_checks: Dict[str, Any]) -> Dict[str, Any]:
        """Make approval decision based on policy checks"""
        issue_type = fix["issue_type"]
        severity = fix.get("severity", "medium")

        # Check if any policy check failed
        failed_checks = [name for name, check in policy_checks.items() if not check["passed"]]

        if failed_checks:
            return {
                "approved": False,
                "reason": f"Policy checks failed: {', '.join(failed_checks)}",
                "conditions": [policy_checks[name]["details"] for name in failed_checks]
            }

        # Check auto-approve rules
        auto_approve = self.agent_config["autoApprove"]
        manual_approve = self.agent_config["manualApprove"]

        # Manual approval required for certain types
        if issue_type in manual_approve and manual_approve[issue_type]:
            return {
                "approved": False,
                "reason": f"{issue_type.capitalize()} changes require manual approval",
                "conditions": ["Review change with team before deployment"]
            }

        # Auto-approve for certain types
        if issue_type in auto_approve and auto_approve[issue_type]:
            return {
                "approved": True,
                "reason": f"Auto-approved: {issue_type} changes within policy",
                "conditions": []
            }

        # Default: approve if all checks passed
        return {
            "approved": True,
            "reason": "All policy checks passed",
            "conditions": []
        }

    def update_fix_status(self, fix_id: str, status: str, approval: Dict[str, Any]):
        """Update the status of a fix"""
        if not self.fixes_log.exists():
            return

        with open(self.fixes_log, "r") as f:
            fixes = json.load(f)

        for fix in fixes:
            if fix.get("fix_id") == fix_id:
                fix["status"] = status
                fix["approval"] = approval
                fix["updated_at"] = datetime.utcnow().isoformat()
                break

        with open(self.fixes_log, "w") as f:
            json.dump(fixes, f, indent=2)

    def log_approval(self, approval: Dict[str, Any]):
        """Log an approval decision"""
        approvals = []

        if self.approvals_log.exists():
            with open(self.approvals_log, "r") as f:
                approvals = json.load(f)

        approval["approval_id"] = f"approval_{len(approvals) + 1}_{int(datetime.now().timestamp())}"
        approvals.append(approval)

        with open(self.approvals_log, "w") as f:
            json.dump(approvals, f, indent=2)

    def run(self):
        """Main approval loop"""
        print(f"[{datetime.now().isoformat()}] Ben (Approver) starting review...")

        pending_fixes = self.get_pending_fixes()

        if not pending_fixes:
            print(f"[{datetime.now().isoformat()}] Ben: No pending fixes to review")
            return []

        approvals = []
        for fix in pending_fixes:
            print(f"[{datetime.now().isoformat()}] Ben reviewing fix: {fix['fix_id']}")
            approval = self.review_fix(fix)
            self.log_approval(approval)

            status = "approved" if approval["approved"] else "rejected"
            self.update_fix_status(fix.get("fix_id", ""), status, approval)
            approvals.append(approval)

            print(f"  Decision: {'✅ APPROVED' if approval['approved'] else '❌ REJECTED'}")
            print(f"  Reason: {approval['reason']}")
            if approval["conditions"]:
                print(f"  Conditions: {', '.join(approval['conditions'])}")

        return approvals


if __name__ == "__main__":
    agent = ApproverAgent("config.json")
    agent.run()
