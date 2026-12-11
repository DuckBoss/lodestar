#!/bin/sh
# greet.sh — demo utility: prints a time-of-day greeting.
#
# Supports a GREET_NOW test seam: when set, `date` renders that moment
# instead of the real clock (see task 0001 for why testability matters).
set -eu

set --
if [ -n "${GREET_NOW:-}" ]; then
    set -- -d "$GREET_NOW"
fi

hour=$(date "$@" +%H)

case "$hour" in
    0[0-4])      echo "good night" ;;
    0[5-9]|1[01]) echo "good morning" ;;
    1[2-7])      echo "good afternoon" ;;
    *)           echo "good evening" ;;
esac
