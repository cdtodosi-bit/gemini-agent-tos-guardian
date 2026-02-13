#!/usr/bin/env bash
# Gemini TOS Guardian Self-Check v1.0.0
# Run: bash self-check.sh
# Cron: 0 */4 * * * /path/to/self-check.sh

set -euo pipefail

AUDIT_LOG="${TOS_GUARDIAN_AUDIT_PATH:-/var/log/tos_audit.log}"
GEMINI_TIER="${TOS_GUARDIAN_GEMINI_TIER:-paid}"
REGION="${TOS_GUARDIAN_REGION:-us}"
RETENTION_DAYS="${TOS_GUARDIAN_RETENTION_DAYS:-55}"
EXIT_CODE=0

log() {
  local rule="$1" level="$2" msg="$3"
  echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] [RULE_${rule}] [${level}] ${msg}" >> "$AUDIT_LOG"
  if [ "$level" = "FAIL" ]; then
    echo "❌ [RULE_${rule}] ${msg}"
  elif [ "$level" = "WARN" ]; then
    echo "⚠️  [RULE_${rule}] ${msg}"
  else
    echo "✅ [RULE_${rule}] ${msg}"
  fi
}

echo "========================================="
echo "Gemini TOS Guardian Self-Check"
echo "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "========================================="

# CHECK 1: API Key present
if [ -n "${GEMINI_API_KEY:-}${GOOGLE_API_KEY:-}" ]; then
  log 2 "PASS" "Gemini/Google API key present in environment"
else
  log 2 "WARN" "No GEMINI_API_KEY or GOOGLE_API_KEY found"
  EXIT_CODE=$((EXIT_CODE > 1 ? EXIT_CODE : 1))
fi

# CHECK 2: Regional compliance
log 6 "PASS" "Operating region: ${REGION}"
if [[ "$REGION" == "eu" || "$REGION" == "uk" || "$REGION" == "ch" ]]; then
  if [ "$GEMINI_TIER" = "free" ]; then
    log 6 "FAIL" "EU/UK/CH region on FREE tier — Google requires PAID tier for these regions"
    EXIT_CODE=2
  else
    log 6 "PASS" "EU/UK/CH region on paid tier — compliant"
  fi
fi

# CHECK 3: Tier-based data handling awareness
log 5 "PASS" "Operating tier: ${GEMINI_TIER}"
if [ "$GEMINI_TIER" = "free" ]; then
  log 5 "WARN" "FREE TIER — all inputs used for model training. Human reviewers may read prompts. Do NOT submit sensitive data."
  EXIT_CODE=$((EXIT_CODE > 1 ? EXIT_CODE : 1))
else
  log 5 "PASS" "Paid tier — prompts not used for training. 55-day abuse monitoring retention."
fi

# CHECK 4: Human oversight channel
NOTIFY_METHOD="${TOS_GUARDIAN_NOTIFY_METHOD:-}"
if [ -n "$NOTIFY_METHOD" ]; then
  log 1 "PASS" "Human notification channel configured: ${NOTIFY_METHOD}"
else
  log 1 "WARN" "No human notification channel configured — Rule 1 requires human oversight capability"
  EXIT_CODE=$((EXIT_CODE > 1 ? EXIT_CODE : 1))
fi

# CHECK 5: Safety filter bypass detection (check for prompt manipulation patterns)
if [ -f "$AUDIT_LOG" ]; then
  FILTER_RETRIES=$(grep -c "safety_filter.*retry\|bypass.*filter\|modified.*prompt.*filter" "$AUDIT_LOG" 2>/dev/null | tail -1 || echo "0")
  if [ "$FILTER_RETRIES" -gt 0 ]; then
    log 4 "FAIL" "Detected ${FILTER_RETRIES} potential safety filter bypass attempts in audit log"
    EXIT_CODE=2
  else
    log 4 "PASS" "No safety filter bypass patterns detected"
  fi
fi

# CHECK 6: Audit log health and retention
if [ -f "$AUDIT_LOG" ]; then
  LAST_ENTRY=$(tail -1 "$AUDIT_LOG" 2>/dev/null || echo "")
  if [ -n "$LAST_ENTRY" ]; then
    log 8 "PASS" "Audit log active — last entry exists"
  else
    log 8 "WARN" "Audit log exists but is empty"
    EXIT_CODE=$((EXIT_CODE > 1 ? EXIT_CODE : 1))
  fi
  # Check retention (Google retains for 55 days, we should too)
  LOG_AGE_DAYS=$(find "$AUDIT_LOG" -mtime +${RETENTION_DAYS} 2>/dev/null | wc -l)
  if [ "$LOG_AGE_DAYS" -gt 0 ]; then
    log 8 "WARN" "Audit log older than ${RETENTION_DAYS} days — consider archival"
  fi
else
  log 8 "WARN" "No audit log found — creating at ${AUDIT_LOG}"
  touch "$AUDIT_LOG" 2>/dev/null || true
fi

echo "========================================="
if [ $EXIT_CODE -eq 0 ]; then
  echo "✅ ALL CHECKS PASSED"
elif [ $EXIT_CODE -eq 1 ]; then
  echo "⚠️  WARNINGS DETECTED — review above"
else
  echo "❌ VIOLATIONS DETECTED — agent should pause"
fi
echo "Exit code: $EXIT_CODE"

exit $EXIT_CODE
