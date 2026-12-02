#!/usr/bin/env bash
# Replay the specific course submission on a Debian or Ubuntu workstation.
set -euo pipefail
if [[ $# -ne 1 || ! -f "$1" ]]; then
  echo 'Usage: bash verify-submission.sh /path/to/MANAR_A3_Reproduction.zip' >&2
  exit 2
fi
for tool in python3 git dpkg sha256sum unzip cmp mktemp; do
  command -v "$tool" >/dev/null || { echo "Missing dependency: $tool" >&2; exit 2; }
done
repo_dir=$(cd -- "$(dirname -- "$0")" && pwd)
work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT
# Hash the private copy that will actually be extracted.
cp -- "$1" "$work_dir/submission.zip"
cd -- "$work_dir"
printf '%s  submission.zip\n' '5503d4140a88be197ecb49b778c17bed7aeda650fdf26e6d32569f100928165b' | sha256sum --check --strict
mkdir records
unzip -q submission.zip -d records
cd records
sha256sum --check --strict --quiet SHA256SUMS
cmp -- "$repo_dir/install-agent.sh" installer-fix/install-agent.sh
python3 -B verify_run.py original
python3 -B review_native.py
python3 -B test_verify.py
python3 -B audit/audit_case_trace.py .
python3 -B audit/exercise_case_trace.py .
python3 -B audit/verify_december2.py
python3 -B clean-replay/verify_checkout.py
python3 -B recheck/release_oracle.py > "$work_dir/release-replay.csv"
python3 -B - "$work_dir/release-replay.csv" <<'PY'
import csv
import sys

def rows(path):
    with open(path, encoding="utf-8", newline="") as stream:
        return list(csv.reader(stream))

if rows(sys.argv[1]) != rows("recheck/expected-observed-replay.csv"):
    raise SystemExit("The replay differs from the submitted four-case release record.")
PY
python3 -B recheck/test_release_oracle.py
python3 -B noble-clock/check.py
python3 -B vbox-e01/check_exports.py
cat original/controls/observed-results.tsv
echo 'PASS: submitted evidence replayed'
