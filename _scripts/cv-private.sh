#!/bin/bash
# Build the private CV (including the phone number) as a PDF in _private/.
# Private details live in _private/config.yml, which is git-ignored.
# Usage: _scripts/cv-private.sh [page]     (default page: cv)
set -euo pipefail
cd "$(dirname "$0")/.."

page="${1:-cv}"
port="${CV_PORT:-4173}"
chrome="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

[ -f _private/config.yml ] || { echo "Missing _private/config.yml" >&2; exit 1; }

bundle exec jekyll build --config _config.yml,_private/config.yml -d _private/site

python3 -m http.server "$port" --bind 127.0.0.1 --directory _private/site >/dev/null 2>&1 &
server=$!
trap 'kill "$server" 2>/dev/null || true' EXIT
sleep 1
kill -0 "$server" 2>/dev/null || { echo "Could not serve on port $port (set CV_PORT)" >&2; exit 1; }

"$chrome" --headless --disable-gpu --no-pdf-header-footer --virtual-time-budget=10000 \
  --print-to-pdf="_private/$page.pdf" "http://127.0.0.1:$port/$page/"

echo "Wrote _private/$page.pdf"
