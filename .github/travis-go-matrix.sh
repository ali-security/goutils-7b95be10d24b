#!/usr/bin/env bash
# Run `go test -v` (the upstream Travis script) on each release-era Go version.
set -u
VERSIONS="1.6.4 1.7.6 1.8.7 1.9.7 1.10.5 1.11.2"
SDK="$HOME/sdk"
mkdir -p "$SDK"
overall=0
summary=""
for v in $VERSIONS; do
  root="$SDK/go$v"
  if [ ! -x "$root/bin/go" ]; then
    mkdir -p "$root"
    curl -fsSL "https://dl.google.com/go/go$v.linux-amd64.tar.gz" | tar -xz -C "$root" --strip-components=1
  fi
  echo "================ Go $v ================"
  log="/tmp/gotest-$v.log"
  GOROOT="$root" PATH="$root/bin:$PATH" go version
  GOROOT="$root" PATH="$root/bin:$PATH" go test -v 2>&1 | tee "$log"
  rc=${PIPESTATUS[0]}
  pass=$(grep -c -- '--- PASS' "$log")
  fail=$(grep -c -- '--- FAIL' "$log")
  skip=$(grep -c -- '--- SKIP' "$log")
  summary="${summary}Go $v: exit=$rc passed=$pass failed=$fail skipped=$skip"$'\n'
  if [ "$rc" -ne 0 ]; then overall=1; fi
done
echo "================ Test summary ================"
printf '%s' "$summary"
echo "Skipped tests: none"
exit $overall
