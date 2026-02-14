#!/usr/bin/env python3
"""
Autonomous Monitoring System - Orchestrator
Coordinates all agents: Eric (monitor), Alex (diagnose), Devin (fix), Ben (approve)
"""

import json
import time
import signal
import sys
from datetime import datetime
from pathlib import Path
from typing import Dict, List, Any


class MonitoringOrchestrator:
    """Orchestrates the autonomous monitoring workflow"""

    def __init__(self, config_path: str = "config.json"):
        self.config_path = config_path
        self.config = self.load_config(config_path)
        self.running = False
        self.log_file = Path("logs/orchestrator.log")
        self.log_file.parent.mkdir(parents=True, exist_ok=True)

        # Import agents
        from monitor import MonitorAgent
        from diagnose import DiagnosticianAgent
        from fixer import FixerAgent
        from approver import ApproverAgent

        # Initialize agents
        self.eric = MonitorAgent(config_path)
        self.alex = DiagnosticianAgent(config_path)
        self.devin = FixerAgent(config_path)
        self.ben = ApproverAgent(config_path)

        # Setup signal handlers for graceful shutdown
        signal.signal(signal.SIGINT, self.shutdown)
        signal.signal(signal.SIGTERM, self.shutdown)

    def load_config(self, path: str) -> Dict:
        with open(path, "r") as f:
            return json.load(f)

    def log(self, message: str):
        """Log a message to the orchestrator log"""
        timestamp = datetime.now().isoformat()
        log_entry = f"[{timestamp}] {message}"
        print(log_entry)

        with open(self.log_file, "a") as f:
            f.write(log_entry + "\n")

    def shutdown(self, signum=None, frame=None):
        """Handle graceful shutdown"""
        self.log("Shutting down orchestrator...")
        self.running = False

    def run_monitoring_cycle(self):
        """Run a complete monitoring cycle"""
        self.log("=" * 60)
        self.log("Starting monitoring cycle")

        # Phase 1: Monitor (Eric scans for issues)
        self.log("\n--- PHASE 1: MONITORING (Eric) ---")
        issues = self.eric.run()

        if not issues:
            self.log("No issues detected. Cycle complete.")
            return

        # Phase 2: Diagnose (Alex analyzes issues)
        self.log("\n--- PHASE 2: DIAGNOSIS (Alex) ---")
        diagnoses = self.alex.run()

        if not diagnoses:
            self.log("No diagnoses generated. Cycle complete.")
            return

        # Phase 3: Fix (Devin creates fixes)
        self.log("\n--- PHASE 3: FIX CREATION (Devin) ---")
        fixes = self.devin.run()

        if not fixes:
            self.log("No fixes created. Cycle complete.")
            return

        # Phase 4: Approve (Ben reviews fixes)
        self.log("\n--- PHASE 4: APPROVAL (Ben) ---")
        approvals = self.ben.run()

        # Summary
        self.log("\n--- CYCLE SUMMARY ---")
        self.log(f"Issues detected: {len(issues)}")
        self.log(f"Diagnoses created: {len(diagnoses)}")
        self.log(f"Fixes created: {len(fixes)}")
        self.log(f"Approvals: {len(approvals)}")

        approved = sum(1 for a in approvals if a["approved"])
        rejected = sum(1 for a in approvals if not a["approved"])
        self.log(f"  - Approved: {approved}")
        self.log(f"  - Rejected: {rejected}")

        if approved > 0:
            self.log(f"\n✅ {approved} fix(es) approved and ready for deployment")
        if rejected > 0:
            self.log(f"\n⚠️  {rejected} fix(es) rejected - requires manual review")

        self.log("=" * 60)

    def run_continuous(self):
        """Run continuous monitoring loop"""
        scan_interval = self.config["monitoring"]["scanIntervalMinutes"]
        scan_seconds = scan_interval * 60

        self.log(f"Starting continuous monitoring (scan interval: {scan_interval} minutes)")
        self.running = True

        while self.running:
            try:
                self.run_monitoring_cycle()

                # Wait for next scan
                self.log(f"Waiting {scan_interval} minutes until next scan...")
                for _ in range(scan_interval):
                    if not self.running:
                        break
                    time.sleep(1)

            except Exception as e:
                self.log(f"ERROR in monitoring cycle: {e}")
                # Continue running despite errors
                time.sleep(60)

        self.log("Orchestrator stopped")

    def run_once(self):
        """Run a single monitoring cycle and exit"""
        self.run_monitoring_cycle()


def main():
    """Main entry point"""
    import argparse

    parser = argparse.ArgumentParser(
        description="Autonomous Monitoring System Orchestrator"
    )
    parser.add_argument(
        "--config",
        default="config.json",
        help="Path to configuration file (default: config.json)"
    )
    parser.add_argument(
        "--once",
        action="store_true",
        help="Run a single monitoring cycle and exit"
    )
    parser.add_argument(
        "--continuous",
        action="store_true",
        help="Run continuous monitoring loop (default)"
    )

    args = parser.parse_args()

    orchestrator = MonitoringOrchestrator(args.config)

    if args.once:
        orchestrator.run_once()
    else:
        orchestrator.run_continuous()


if __name__ == "__main__":
    main()
