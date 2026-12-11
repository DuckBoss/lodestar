#!/bin/sh
# repro.sh — regression repro for the timezone greeting bug.
# PASSes only when Rome noon is greeted "good afternoon".
set -eu

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)

got=$(TZ=Europe/Rome GREET_NOW=2026-12-10T12:00:00 sh "$here/../lib/greet.sh")
want="good afternoon"

if [ "$got" = "$want" ]; then
    printf 'PASS: %s\n' "$got"
    exit 0
fi
printf 'FAIL: got %s, want %s\n' "$got" "$want"
exit 1
