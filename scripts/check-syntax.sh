#!/usr/bin/env bash
# Valida la sintaxis del <script> en línea de index.html. Debe pasar antes de publicar.
set -euo pipefail
cd "$(dirname "$0")/.."

tmp="$(mktemp).js"
trap 'rm -f "$tmp"' EXIT

python3 - "$tmp" <<'PY'
import re, sys

src = open('index.html', encoding='utf-8').read()
js_types = {'', 'text/javascript', 'application/javascript', 'text/ecmascript', 'module'}
blocks = []
for attrs, body in re.findall(r'<script([^>]*)>(.*?)</script>', src, re.S):
    if re.search(r'\bsrc\s*=', attrs):
        continue
    m = re.search(r'\btype\s*=\s*["\']?([^"\'\s>]+)', attrs)
    kind = (m.group(1) if m else '').lower()
    if kind not in js_types:
        continue  # JSON-LD, plantillas, etc. no son JavaScript
    blocks.append(body)

if not blocks:
    sys.exit('check-syntax: no se encontró ningún <script> en línea de JavaScript en index.html')

open(sys.argv[1], 'w', encoding='utf-8').write('\n;\n'.join(blocks))
print(f'check-syntax: {len(blocks)} bloque(s) de JavaScript en línea')
PY

if ! command -v node >/dev/null 2>&1; then
  echo 'check-syntax: falta node en el PATH' >&2
  exit 1
fi

node --check "$tmp"
echo 'check-syntax: OK'
