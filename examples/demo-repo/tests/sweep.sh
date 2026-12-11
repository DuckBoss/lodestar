#!/bin/sh
# sweep.sh — boundary sanity check: greeting categories at every threshold.
set -eu

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
pass=0

check() { # <hour> <expected>
    got=$(TZ=UTC GREET_NOW="2026-12-10T$1:00:00" sh "$here/../lib/greet.sh")
    if [ "$got" = "$2" ]; then
        pass=$((pass + 1))
    else
        printf 'FAIL: h=%s got=%s want=%s\n' "$1" "$got" "$2"
        exit 1
    fi
}

check 00 "good night"
check 04 "good night"
check 05 "good morning"
check 11 "good morning"
check 12 "good afternoon"
check 17 "good afternoon"
check 18 "good evening"
check 23 "good evening"

printf 'sweep ok: %d checks\n' "$pass"
