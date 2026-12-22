#!/bin/sh
# check-result.sh <expected.txt> <challenge.log> -- compare a submitted seed-challenge hash log with a
# published table (expected.txt AArch64 v2, expected-x86_64.txt x86-64 v1, or expected-v1.txt AArch64 v1).
# Prints RESULT ACCEPTED (exit 0) or RESULT REFUSED with each reason (exit 1); exit 2 = usage.
# What this proves: the log is complete and every hash in it equals the published value. It cannot
# prove that the run happened on the machine the log names; anyone can type a log. The run that counts
# is the one on your own machine.
# Host glue (POSIX sh + awk), kept outside the chain it checks on purpose; no .om successor planned.
set -u
[ $# -eq 2 ] && [ -r "$1" ] && [ -r "$2" ] || { echo "usage: check-result.sh <expected.txt> <challenge.log>" >&2; exit 2; }
exp=$1
log=$(mktemp) || exit 2
trap 'rm -f "$log"' EXIT
tr -d '\r' < "$2" > "$log"
bad=0
no() { printf 'REFUSED %s\n' "$*"; bad=$((bad+1)); }
has() { grep -qxF -- "$1" "$log" || grep -qx -- "$(printf '%s' "$1" | sed 's/[][\.*^$/]/\\&/g') [0-9]*ms" "$log"; }

want_arch=$(awk '$1=="arch"{print $2}' "$exp")
[ -n "$want_arch" ] || want_arch=aarch64
pin=$(awk '$1=="pin"{print $2}' "$exp")
[ -n "$pin" ] || { echo "usage: $exp names no pin" >&2; exit 2; }
has_s1=$(awk '$1=="rung" && $2=="omc_s1"{f=1} END{print f+0}' "$exp")

grep -qxF "pin $pin" "$log" || no "log does not name pin $pin"
grep -q "^host .*$want_arch" "$log" || no "host line does not say $want_arch"

omc=""
while read -r kind name sha bytes; do
  case $kind in
    input)
      grep -qxF "PASS input $name $sha $bytes" "$log" || no "input $name: no PASS line with $sha $bytes"
      ;;
    rung)
      if [ "$name" = omc_s1 ]; then
        has "stage1 PASS rung omc_s1 $sha $bytes" || no "omc_s1 stage1: no PASS line with $sha $bytes"
      elif [ "$name" = omc ]; then
        if [ "$has_s1" = 1 ]; then
          for st in 2 3; do has "stage$st PASS rung omc $sha $bytes" || no "omc stage$st: no PASS line with $sha $bytes"; done
        else
          for st in 1 2 3; do has "stage$st PASS rung omc $sha $bytes" || no "omc stage$st: no PASS line with $sha $bytes"; done
        fi
        omc=$sha
      else
        has "PASS rung $name $sha $bytes" || no "rung $name: no PASS line with $sha $bytes"
      fi
      ;;
  esac
done < "$exp"

probe_count=$(grep -cxF 'PASS stage3 compiles r5b_fwd.om; it runs and exits 7' "$log" || true)
[ "$probe_count" = 1 ] || no "expected exact r5b_fwd probe line once, saw $probe_count"

if grep -qE '(^|^stage[123] )(FAIL|NOT_RUN) ' "$log"; then no "log contains FAIL or NOT_RUN lines"; fi
last=$(grep '^CHALLENGE ' "$log" | tail -n 1)
[ "$last" = "CHALLENGE PASS pin=$pin omc=${omc:-}" ] || no "final line is '$last', not CHALLENGE PASS pin=$pin omc=${omc:-}"

if [ "$bad" = 0 ]; then echo "RESULT ACCEPTED pin=$pin omc=$omc"; exit 0; fi
echo "RESULT REFUSED reasons=$bad"
exit 1
