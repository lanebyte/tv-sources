#!/usr/bin/env bash
#
# sync-tvbox.sh — mirror the upstream TVBox config and spider into this repo.
#
# Usage:  ./scripts/sync-tvbox.sh
#
# Reads UP_CONFIG (config URL) and UP_BASE (where relative paths resolve),
# rewrites the `spider` field to the local ./spider.jar plus the jar's real md5,
# and writes jsm.json + spider.jar next to this script's parent directory.
set -euo pipefail

UP_CONFIG="${UP_CONFIG:-https://raw.githubusercontent.com/qist/tvbox/master/jsm.json}"
UP_BASE="${UP_BASE:-https://raw.githubusercontent.com/qist/tvbox/master}"
OUT_DIR="${OUT_DIR:-$(cd "$(dirname "$0")/.." && pwd)}"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "fetch config: $UP_CONFIG"
curl -fsSL --retry 3 --retry-delay 2 --max-time 60 "$UP_CONFIG" -o "$tmp/jsm.json"

jar_rel="$(python3 -c "
import json,sys
s=json.load(open('$tmp/jsm.json'))['spider']
print(s.split(';')[0])
")"
echo "spider path: $jar_rel"

jar_url="$UP_BASE/${jar_rel#./}"
echo "fetch jar: $jar_url"
curl -fsSL --retry 3 --retry-delay 2 --max-time 180 "$jar_url" -o "$tmp/spider.jar"

smd5="$(md5sum "$tmp/spider.jar" | cut -d' ' -f1)"
cmd5="$(python3 -c "
import json
s=json.load(open('$tmp/jsm.json'))['spider']
parts=s.split(';')
print(parts[2] if len(parts)>2 else '')
")"
echo "jar md5: $smd5 (upstream declared: ${cmd5:-none})"

python3 - "$tmp/jsm.json" "./spider.jar;md5;$smd5" <<'PY'
import json, sys
path, spider = sys.argv[1], sys.argv[2]
data = json.load(open(path, encoding='utf-8'))
data['spider'] = spider
with open(path, 'w', encoding='utf-8') as f:
    json.dump(data, f, ensure_ascii=False, separators=(',', ':'))
    f.write('\n')
PY

mv "$tmp/jsm.json" "$OUT_DIR/jsm.json"
mv "$tmp/spider.jar" "$OUT_DIR/spider.jar"
echo "written: $OUT_DIR/jsm.json ($(wc -c < "$OUT_DIR/jsm.json") bytes), $OUT_DIR/spider.jar ($(wc -c < "$OUT_DIR/spider.jar") bytes)"
