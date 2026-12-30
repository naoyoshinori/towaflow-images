#!/usr/bin/env bash
set -euo pipefail

IMAGE="${1:?usage: smoke-base.sh <image>}"

echo "==> Checking user, UID/GID, workdir, /workspace, /mnt, /etc/agent-env.md, PATH, and absence of sudo"
docker run --rm --entrypoint bash "${IMAGE}" -lc '
set -euo pipefail
test "$(id -u)" = "1000"
test "$(id -g)" = "1000"
test "$(whoami)" = "towaflow"
test "$(pwd)" = "/home/towaflow"
test -d /workspace
test "$(stat -c %U:%G /workspace)" = "towaflow:towaflow"
test -d /mnt
test -d /home/towaflow/.local/bin
test -r /etc/agent-env.md
test "$(stat -c %U:%G /etc/agent-env.md)" = "root:root"
test "${AGENT_ENV_DOC}" = "/etc/agent-env.md"
case ":${PATH}:" in
  *:/home/towaflow/.local/bin:/opt/venv/bin:*) ;;
  *) echo "ERROR: login PATH missing /home/towaflow/.local/bin:/opt/venv/bin: ${PATH}" >&2; exit 1 ;;
esac
touch /workspace/.smoke-write && rm /workspace/.smoke-write
touch /mnt/.smoke-write && rm /mnt/.smoke-write
if command -v sudo >/dev/null 2>&1; then
  echo "ERROR: sudo must not be installed" >&2
  exit 1
fi
'

docker run --rm --entrypoint bash "${IMAGE}" -c '
set -euo pipefail
case ":${PATH}:" in
  *:/home/towaflow/.local/bin:/opt/venv/bin:*) ;;
  *) echo "ERROR: non-login PATH missing /home/towaflow/.local/bin:/opt/venv/bin: ${PATH}" >&2; exit 1 ;;
esac
'

echo "==> Checking installed toolchain and Japanese font"
docker run --rm --entrypoint bash "${IMAGE}" -lc '
set -euo pipefail
for cmd in git gh rg fd jq node python uv tsc towaflow-runner unzip zip sqlite3 less tree file patch wget zstd pdftotext; do
  command -v "$cmd" >/dev/null
done
towaflow-runner --version
towaflow-runner mcp --help >/dev/null
dpkg -s fonts-ipafont-gothic >/dev/null
test -n "$(fc-list :lang=ja)"
'

echo "==> Checking Python utility packages and dependency integrity"
docker run --rm --entrypoint bash "${IMAGE}" -lc '
set -euo pipefail
pip check
python - <<'"'"'PY'"'"'
import bs4
import charset_normalizer
import docx
import lxml
import matplotlib
import matplotlib.pyplot
import openpyxl
import pandas
import pdfplumber
import PIL
import pptx
import pypdf
import reportlab
import yaml

print("Verified Python packages OK")
PY
'

echo "==> Checking runner.hello JSON-RPC handshake and cwd"
HELLO_OUT="$(printf '%s\n' '{"jsonrpc":"2.0","id":1,"method":"runner.hello","params":{"host_version":"0.1.0","protocol_version":1}}' \
  | docker run --rm -i --entrypoint "" "${IMAGE}" towaflow-runner)"
echo "runner.hello response: ${HELLO_OUT}"
python3 - "${HELLO_OUT}" <<'PY'
import json, sys
msg = json.loads(sys.argv[1].strip().splitlines()[0])
res = msg.get("result") or {}
assert res.get("protocol_version") == 1, msg
assert res.get("cwd") == "/home/towaflow", msg
assert (res.get("capabilities") or {}).get("acp") is True, msg
assert (res.get("capabilities") or {}).get("mcp_proxy") is True, msg
print("Verified runner.hello:", res)
PY

echo "==> Checking Playwright Chromium launch as non-root towaflow"
docker run --rm --entrypoint python "${IMAGE}" - <<'PY'
from playwright.sync_api import sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(headless=True)
    page = browser.new_page()
    page.goto("about:blank")
    assert page.url == "about:blank"
    browser.close()
print("Playwright Chromium launch OK")
PY

echo "Base image smoke checks passed for ${IMAGE}"
