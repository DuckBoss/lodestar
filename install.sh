#!/bin/sh
# lodestar installer — https://github.com/DuckBoss/lodestar
#
# What this does (nothing else):
#   - downloads a release tarball from GitHub (or uses LODESTAR_TARBALL)
#   - extracts it to LODESTAR_HOME (default ~/.local/share/lodestar)
#   - writes an exec shim to LODESTAR_BIN_DIR/lodestar (default ~/.local/bin)
# It edits no shell rc files, runs nothing post-install, sends no telemetry.
#
# Env overrides:
#   LODESTAR_VERSION  release to install (default 0.1.0)
#   LODESTAR_REPO     GitHub slug (default DuckBoss/lodestar)
#   LODESTAR_HOME     install dir (default ~/.local/share/lodestar)
#   LODESTAR_BIN_DIR  shim dir (default ~/.local/bin)
#   LODESTAR_TARBALL  install this local tarball instead of downloading
#
# You should read this script before piping it to sh — never trust a
# curl-installer blindly. It is deliberately short enough to read.

set -eu

LODESTAR_VERSION="${LODESTAR_VERSION:-0.1.0}"
LODESTAR_REPO="${LODESTAR_REPO:-DuckBoss/lodestar}"
LODESTAR_HOME="${LODESTAR_HOME:-$HOME/.local/share/lodestar}"
LODESTAR_BIN_DIR="${LODESTAR_BIN_DIR:-$HOME/.local/bin}"
LODESTAR_TARBALL="${LODESTAR_TARBALL:-}"

die() { printf 'install: %s\n' "$*" >&2; exit 1; }

tmp=$(mktemp -d) || die "mktemp failed"
trap 'rm -rf "$tmp"' EXIT
tball="$tmp/lodestar.tar.gz"

if [ -n "$LODESTAR_TARBALL" ]; then
    [ -f "$LODESTAR_TARBALL" ] || die "LODESTAR_TARBALL not found: $LODESTAR_TARBALL"
    cp "$LODESTAR_TARBALL" "$tball"
else
    url="https://github.com/$LODESTAR_REPO/releases/download/v$LODESTAR_VERSION/lodestar-$LODESTAR_VERSION.tar.gz"
    echo "install: downloading $url"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$url" -o "$tball" || die "download failed: $url"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$tball" "$url" || die "download failed: $url"
    else
        die "need curl or wget to download $url (or set LODESTAR_TARBALL)"
    fi
fi

# tarball layout: top-level lodestar/ directory
tar -xzf "$tball" -C "$tmp"
[ -d "$tmp/lodestar" ] || die "tarball layout unexpected (no lodestar/ inside)"

mkdir -p "$(dirname "$LODESTAR_HOME")" "$LODESTAR_BIN_DIR"

# swap into place, keeping the previous install until the new one lands
if [ -e "$LODESTAR_HOME" ]; then
    mv "$LODESTAR_HOME" "$tmp/lodestar.old"
fi
mv "$tmp/lodestar" "$LODESTAR_HOME"

cat > "$LODESTAR_BIN_DIR/lodestar" <<EOF
#!/bin/sh
exec "$LODESTAR_HOME/scripts/lodestar" "\$@"
EOF
chmod +x "$LODESTAR_BIN_DIR/lodestar"

echo "install: lodestar → $LODESTAR_HOME"
echo "install: shim      → $LODESTAR_BIN_DIR/lodestar"

case ":$PATH:" in
    *":$LODESTAR_BIN_DIR:"*) ;;
    *) echo "install: note: $LODESTAR_BIN_DIR is not on your PATH — add it to use 'lodestar' directly." ;;
esac

echo "install: done. Next, from your repo root:"
echo "install:   lodestar init ."
