#!/usr/bin/env python3
"""Print a per-test skip report and a pass/fail summary from surefire XML reports."""
import glob
import os
import sys
import xml.etree.ElementTree as ET

report_dir = sys.argv[1] if len(sys.argv) > 1 else "target/surefire-reports"
files = sorted(glob.glob(os.path.join(report_dir, "TEST-*.xml")))
total = failures = errors = skipped = 0
skipped_lines = []
failed_lines = []
for path in files:
    root = ET.parse(path).getroot()
    for case in root.iter("testcase"):
        total += 1
        name = "%s.%s" % (case.get("classname"), case.get("name"))
        if case.find("skipped") is not None:
            skipped += 1
            reason = case.find("skipped").get("message") or "no reason given (@Ignore)"
            skipped_lines.append("SKIPPED: %s -- %s" % (name, reason))
        elif case.find("failure") is not None:
            failures += 1
            failed_lines.append("FAILED: %s" % name)
        elif case.find("error") is not None:
            errors += 1
            failed_lines.append("ERROR: %s" % name)

print("==== Surefire summary (%d report files) ====" % len(files))
for line in failed_lines:
    print(line)
for line in skipped_lines:
    print(line)
passed = total - failures - errors - skipped
print(
    "TOTAL: Tests run: %d, Passed: %d, Failures: %d, Errors: %d, Skipped: %d"
    % (total, passed, failures, errors, skipped)
)
if not files or total == 0 or failures or errors:
    sys.exit(1)
