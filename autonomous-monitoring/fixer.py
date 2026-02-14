#!/usr/bin/env python3
"""
Autonomous Monitoring System - Fixer Agent (Devin)
Implements code fixes and solutions
"""

import json
import subprocess
import os
from datetime import datetime
from pathlib import Path
from typing import List, Dict, Any


class FixerAgent:
    """Devin - The fixer agent"""

    def __init__(self, config_path: str):
        self.config = self.load_config(config_path)
        self.agent_config = self.config["agents"]["devin"]
        self.diagnoses_log = Path("logs/diagnoses.json")
        self.fixes_log = Path("logs/fixes.json")
        self.fixes_log.parent.mkdir(parents=True, exist_ok=True)
        self.requires_approval = self.agent_config["requiresApproval"]

    def load_config(self, path: str) -> Dict:
        with open(path, "r") as f:
            return json.load(f)

    def get_diagnosed_issues(self) -> List[Dict[str, Any]]:
        """Get all diagnosed issues that need fixes"""
        if not self.diagnoses_log.exists():
            return []

        with open(self.diagnoses_log, "r") as f:
            diagnoses = json.load(f)

        return diagnoses

    def create_fix(self, diagnosis: Dict[str, Any]) -> Dict[str, Any]:
        """Create a fix based on the diagnosis"""
        fix = {
            "diagnosis_id": diagnosis.get("diagnosis_id", "unknown"),
            "issue_id": diagnosis["issue_id"],
            "issue_type": diagnosis["issue_type"],
            "root_cause": diagnosis["root_cause"],
            "fix_description": self.generate_fix_description(diagnosis),
            "changes": self.propose_changes(diagnosis),
            "files_affected": [],
            "tests_required": self.agent_config["testChanges"],
            "estimated_time": diagnosis.get("complexity", "medium"),
            "status": "pending_approval" if self.requires_approval else "ready",
            "created_at": datetime.utcnow().isoformat()
        }

        return fix

    def generate_fix_description(self, diagnosis: Dict[str, Any]) -> str:
        """Generate a description of the fix"""
        issue_type = diagnosis["issue_type"]
        root_cause = diagnosis["root_cause"]

        if issue_type == "security":
            return f"Remove {root_cause} and replace with environment variable lookup"
        elif issue_type == "error":
            return f"Add error handling for {root_cause}"
        elif issue_type == "test_failure":
            return f"Fix test to handle {root_cause}"
        elif issue_type == "performance":
            return f"Optimize code to address {root_cause}"
        else:
            return f"Implement fix for {root_cause}"

    def propose_changes(self, diagnosis: Dict[str, Any]) -> List[Dict[str, Any]]:
        """Propose specific code changes"""
        issue_type = diagnosis["issue_type"]

        if issue_type == "security":
            return [
                {
                    "type": "replace",
                    "pattern": "password = \"",
                    "replacement": "password = process.env.",
                    "note": "Replace hardcoded password with environment variable"
                },
                {
                    "type": "add",
                    "file": ".env.example",
                    "content": "PASSWORD=your_password_here",
                    "note": "Add example environment variable"
                }
            ]
        elif issue_type == "error":
            return [
                {
                    "type": "add",
                    "content": "try {\n  // existing code\n} catch (error) {\n  console.error('Error:', error);\n  // handle error appropriately\n}",
                    "note": "Add try-catch block around error-prone code"
                }
            ]
        elif issue_type == "test_failure":
            return [
                {
                    "type": "modify",
                    "target": "test file",
                    "note": "Update test expectations or fix code to match tests"
                }
            ]
        elif issue_type == "performance":
            return [
                {
                    "type": "optimize",
                    "note": "Implement caching or lazy loading"
                }
            ]
        else:
            return []

    def apply_fix(self, fix: Dict[str, Any]) -> Dict[str, Any]:
        """Apply a fix to the codebase (simulated)"""
        result = {
            "fix_id": fix.get("fix_id", "unknown"),
            "success": True,
            "files_modified": [],
            "tests_run": False,
            "tests_passed": False,
            "notes": []
        }

        # Simulate applying changes
        for change in fix.get("changes", []):
            if change["type"] == "add":
                result["notes"].append(f"Added: {change.get('file', 'new content')}")
            elif change["type"] == "replace":
                result["notes"].append(f"Replaced pattern in code")
            elif change["type"] == "modify":
                result["notes"].append(f"Modified: {change.get('target', 'file')}")

        result["files_modified"] = ["simulated_file1.js", "simulated_file2.js"]

        # Run tests if required
        if fix.get("tests_required"):
            test_result = self.run_tests()
            result["tests_run"] = True
            result["tests_passed"] = test_result["success"]
            result["notes"].extend(test_result.get("notes", []))

        return result

    def run_tests(self) -> Dict[str, Any]:
        """Run tests to verify the fix"""
        # Simulate test run
        return {
            "success": True,
            "notes": ["All tests passed"]
        }

    def log_fix(self, fix: Dict[str, Any]):
        """Log a fix to the fixes log file"""
        fixes = []

        if self.fixes_log.exists():
            with open(self.fixes_log, "r") as f:
                fixes = json.load(f)

        fix["fix_id"] = f"fix_{len(fixes) + 1}_{int(datetime.now().timestamp())}"
        fixes.append(fix)

        with open(self.fixes_log, "w") as f:
            json.dump(fixes, f, indent=2)

    def update_diagnosis_status(self, diagnosis_id: str, status: str):
        """Update the status of a diagnosis"""
        if not self.diagnoses_log.exists():
            return

        with open(self.diagnoses_log, "r") as f:
            diagnoses = json.load(f)

        for diagnosis in diagnoses:
            if diagnosis.get("diagnosis_id") == diagnosis_id:
                diagnosis["status"] = status
                diagnosis["updated_at"] = datetime.utcnow().isoformat()
                break

        with open(self.diagnoses_log, "w") as f:
            json.dump(diagnoses, f, indent=2)

    def run(self):
        """Main fix creation loop"""
        print(f"[{datetime.now().isoformat()}] Devin (Fixer) starting...")

        diagnoses = self.get_diagnosed_issues()

        if not diagnoses:
            print(f"[{datetime.now().isoformat()}] Devin: No diagnosed issues to fix")
            return []

        fixes = []
        for diagnosis in diagnoses:
            print(f"[{datetime.now().isoformat()}] Devin creating fix for: {diagnosis['issue_id']}")
            fix = self.create_fix(diagnosis)
            self.log_fix(fix)
            fixes.append(fix)
            print(f"  Fix: {fix['fix_description']}")
            print(f"  Status: {fix['status']}")

        return fixes


if __name__ == "__main__":
    agent = FixerAgent("config.json")
    agent.run()
