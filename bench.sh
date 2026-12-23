#!/usr/bin/env bash
# Сравнивает пик RSS revive 1.17.1 и 1.18.0 на ./...
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
BIN="$ROOT/bin"
WORK="${WORK:-$ROOT/work}"
CONFIG="${CONFIG:-$ROOT/revive-default.toml}"
TARGET="${TARGET:-}"
PROMETHEUS_COMMIT="${PROMETHEUS_COMMIT:-9ca8353d1dbc8fd97a804dded2dc674bd4128d1f}"

mkdir -p "$BIN" "$WORK"

install_revive() {
  local ver=$1 name=$2
  if [[ ! -x "$BIN/$name" ]]; then
    echo "install $ver -> $BIN/$name"
    tmp=$(mktemp -d)
    (cd "$tmp" && GOBIN="$BIN" go install "github.com/mgechev/revive@v$ver")
    mv "$BIN/revive" "$BIN/$name"
    rm -rf "$tmp"
  fi
}

install_revive 1.17.1 revive-1.17.1
install_revive 1.18.0 revive-1.18.0

if [[ ! -f "$CONFIG" ]]; then
  echo "config not found: $CONFIG"
  exit 1
fi

if [[ -z "$TARGET" ]]; then
  TARGET="$WORK/prometheus"
  if [[ ! -d "$TARGET/.git" ]]; then
    git clone --depth 1 "https://github.com/prometheus/prometheus.git" "$TARGET"
    (cd "$TARGET" && git fetch --depth 1 origin "$PROMETHEUS_COMMIT" && git checkout "$PROMETHEUS_COMMIT")
  fi
fi

cp "$CONFIG" "$TARGET/revive.toml"

measure() {
  local ver=$1 bin=$2
  echo "=== revive $ver config=$(basename "$CONFIG") target=$TARGET ==="
  /usr/bin/time -f "revive=$ver max_rss_kb=%M elapsed_sec=%e exit=%x" \
    "$bin" -config revive.toml -formatter plain ./... > /dev/null
}

cd "$TARGET"
measure 1.17.1 "$BIN/revive-1.17.1"
measure 1.18.0 "$BIN/revive-1.18.0"