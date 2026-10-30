#!/usr/bin/env bash
# Reachability test: can this machine reach nyc.cs.berkeley.edu?
# Prints only the HTTP status and timings. Never prints response bodies.
# Exit code is 1 if any check fails, so the Actions run shows red.

BASE="https://nyc.cs.berkeley.edu"
ROUNDS=3
GAP=5
fail=0

probe() {  # probe <label> <path> [expected-substring]
  local label="$1" path="$2" expect="${3:-}"
  local out code dns conn tls total ok="n/a" body
  body=$(mktemp)
  out=$(curl -s -o "$body" --max-time 30 \
        -w '%{http_code} %{time_namelookup} %{time_connect} %{time_appconnect} %{time_total}' \
        "$BASE$path") || out="000 0 0 0 0"
  read -r code dns conn tls total <<<"$out"
  if [ -n "$expect" ]; then
    if grep -qF -- "$expect" "$body"; then ok="yes"; else ok="NO"; fi
  fi
  rm -f "$body"
  printf '%-12s HTTP %s  dns %.2fs  connect %.2fs  tls %.2fs  total %.2fs  content-ok: %s\n' \
         "$label" "$code" "$dns" "$conn" "$tls" "$total" "$ok"
  if [ "$code" != "200" ] || [ "$ok" = "NO" ]; then fail=1; fi
}

for i in $(seq 1 "$ROUNDS"); do
  echo "--- round $i of $ROUNDS ($(date -u +%Y-%m-%dT%H:%M:%SZ))"
  probe frontend   "/uni/"           'id="app"'
  probe api        "/universal/v1/"  '"id":"0to10by1or2"'
  probe canary     "/universal/v1/0to10by1or2/regular/positions/?p=1_0" '"positionValue":"win"'
  [ "$i" -lt "$ROUNDS" ] && sleep "$GAP"
done

if [ "$fail" -eq 0 ]; then echo "RESULT: all checks passed"; else echo "RESULT: at least one check FAILED"; fi
exit "$fail"
