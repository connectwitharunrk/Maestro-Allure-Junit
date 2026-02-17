#!/bin/bash
# ──────────────────────────────────────────────────────────────────────────────
# run_all_flows.sh
# Runs all Maestro flows in order and generates an Allure HTML report.
#
# Prerequisites:
#   - Maestro CLI installed  →  curl -Ls "https://get.maestro.mobile.dev" | bash
#   - Allure CLI installed   →  brew install allure  (or npm i -g allure-commandline)
#   - Android emulator running OR device connected via ADB
#
# Usage:
#   chmod +x run_all_flows.sh
#   ./run_all_flows.sh
# ──────────────────────────────────────────────────────────────────────────────

set -e  # Exit on first error

FLOWS_DIR="./flows"
RESULTS_DIR="./results"
REPORT_DIR="./allure-report"

# Create output dirs
mkdir -p "$RESULTS_DIR" "$REPORT_DIR"

echo ""
echo "  🎭  NewNotes — Maestro Test Suite"
echo "  ──────────────────────────────────"
echo ""

# ── Run flows in dependency order ─────────────────────────────────────────────
FLOWS=(
  "launch_and_create_note.yaml"
  "login_flow.yaml"
  "search_note.yaml"
  "edit_note.yaml"
  "delete_note.yaml"
)

PASS=0
FAIL=0

for flow in "${FLOWS[@]}"; do
  name="${flow%.yaml}"
  echo "  ▶  Running: $name"

  if maestro test "$FLOWS_DIR/$flow" \
      --format junit \
      --output "$RESULTS_DIR/${name}.xml" \
      2>/dev/null; then
    echo "     ✅  PASSED"
    ((PASS++))
  else
    echo "     ❌  FAILED"
    ((FAIL++))
  fi
done

echo ""
echo "  ──────────────────────────────────"
echo "  ✅  Passed : $PASS"
echo "  ❌  Failed : $FAIL"
echo "  📁  Results: $RESULTS_DIR"
echo ""

# ── Generate Allure Report ────────────────────────────────────────────────────
if command -v allure &>/dev/null; then
  echo "  📊  Generating Allure report..."
  allure generate "$RESULTS_DIR" --clean -o "$REPORT_DIR"
  echo "  🌐  Report ready: $REPORT_DIR/index.html"
  echo ""
  allure open "$REPORT_DIR"
else
  echo "  ⚠️   Allure not found. Install with:  brew install allure"
  echo "       Then run: allure generate $RESULTS_DIR -o $REPORT_DIR"
fi

# Exit with failure code if any flows failed (useful for CI)
[ "$FAIL" -eq 0 ] || exit 1
