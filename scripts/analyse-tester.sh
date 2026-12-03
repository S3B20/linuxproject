#!/bin/bash
# analyse-tester.sh: checks analyse-logs.sh against the four requirements.
# Run on EC2 after writing your script:  bash ~/analyse-tester.sh
REPO_DIR="${REPO_DIR:-$HOME/cloud-course/linux-project}"
SCRIPT="$REPO_DIR/scripts/analyse-logs.sh"

pass() { echo "✅ PASS: $1"; }
fail() { echo "❌ FAIL: $1"; echo "        hint: $2"; }

echo "=== analyse-logs.sh tester ==="

if [ ! -x "$SCRIPT" ]; then
    fail "analyse-logs.sh exists and is executable at scripts/" \
         "create scripts/analyse-logs.sh and make it executable with chmod +x"
    echo "=== tester done ==="
    exit 1
fi

# Run the student's script; it should write a report and print it.
sudo bash "$SCRIPT" > /tmp/analyse-tester-out.txt 2>&1

REPORT=$(sudo ls -1t /logs/reports/log-analysis-*.txt 2>/dev/null | head -1)

if sudo test -s "$REPORT" 2>/dev/null; then
    pass "a non-empty report was written to /logs/reports/"
else
    fail "a non-empty report was written to /logs/reports/" \
         "build a log-analysis-<timestamp>.txt filename under /logs/reports/ and write the report there"
fi

if sudo grep -Eq '[0-9]+[[:space:]]+\[?(INFO|WARN|ERROR|CRITICAL)\]?' "$REPORT" 2>/dev/null; then
    pass "report counts entries by severity"
else
    fail "report counts entries by severity" \
         "see Counting with Pipelines: extract the level field, then sort | uniq -c | sort -rn"
fi

if sudo grep -iq 'hour' "$REPORT" 2>/dev/null; then
    pass "report names the busiest hour"
else
    fail "report names the busiest hour" \
         "label a busiest-hour section; the hour is the first two characters of the time field"
fi

if sudo grep -iq 'critical' "$REPORT" 2>/dev/null; then
    pass "report covers CRITICAL entries"
else
    fail "report covers CRITICAL entries" \
         "add a CRITICAL section; guard the grep with || echo so an empty result doesn't abort"
fi

echo "=== tester done ==="
