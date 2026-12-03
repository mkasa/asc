#!/bin/bash
# Fail if a Linux binary needs a glibc symbol version newer than 2.28.
# Usage: scripts/check-glibc.sh <binary>
set -euo pipefail

bin="$1"
file "$bin"
if ! objdump -T "$bin" >/tmp/objdump.out 2>&1; then
  if grep -q 'not a dynamic object' /tmp/objdump.out; then
    echo "max glibc: none (statically linked)"
    exit 0
  fi
  cat /tmp/objdump.out
  exit 1
fi
max="$(grep -o 'GLIBC_[0-9.]*' /tmp/objdump.out | sed 's/GLIBC_//' | sort -uV | tail -n1)"
if [ -z "$max" ]; then
  echo "max glibc: none"
  exit 0
fi
echo "max glibc: ${max}"
if [ "$(printf '%s\n2.28\n' "$max" | sort -V | tail -n1)" != "2.28" ]; then
  echo "error: ${bin} requires GLIBC_${max} (> 2.28)" >&2
  exit 1
fi
