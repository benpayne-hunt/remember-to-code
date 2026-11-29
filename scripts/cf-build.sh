#!/bin/sh
# Build for Cloudflare: install a pinned Gleam if it isn't on PATH, then bundle with Vite.
set -eu
GLEAM_VERSION="1.19.2"
if ! command -v gleam >/dev/null 2>&1; then
  case "$(uname -m)" in
    aarch64|arm64) TARGET="aarch64-unknown-linux-musl" ;;
    *) TARGET="x86_64-unknown-linux-musl" ;;
  esac
  FILE="gleam-v${GLEAM_VERSION}-${TARGET}.tar.gz"
  BASE="https://github.com/gleam-lang/gleam/releases/download/v${GLEAM_VERSION}"
  mkdir -p .gleam-bin
  curl -fsSL "${BASE}/${FILE}" -o ".gleam-bin/${FILE}"
  curl -fsSL "${BASE}/${FILE}.sha256" -o ".gleam-bin/${FILE}.sha256"
  (cd .gleam-bin && sha256sum -c "${FILE}.sha256")
  tar xzf ".gleam-bin/${FILE}" -C .gleam-bin
  export PATH="$PWD/.gleam-bin:$PATH"
fi
gleam --version
npm ci
npm run build
