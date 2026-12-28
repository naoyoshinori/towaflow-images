#!/usr/bin/env bash
set -euo pipefail

IMAGE="${1:?usage: smoke-antigravity.sh <image>}"

echo "==> Checking user, workdir, and agy binary"
docker run --rm --entrypoint bash "${IMAGE}" -lc '
set -euo pipefail
test "$(id -u)" = "1000"
test "$(whoami)" = "towaflow"
test "$(pwd)" = "/home/towaflow"
test -x /usr/local/bin/agy
agy --version
'

echo "==> Checking runner.hello JSON-RPC handshake"
HELLO_OUT="$(printf '%s\n' '{"jsonrpc":"2.0","id":1,"method":"runner.hello","params":{"host_version":"0.1.0","protocol_version":1}}' \
  | docker run --rm -i --entrypoint "" "${IMAGE}" towaflow-runner)"
echo "runner.hello response: ${HELLO_OUT}"
python3 - "${HELLO_OUT}" <<'PY'
import json, sys
msg = json.loads(sys.argv[1].strip().splitlines()[0])
res = msg.get("result") or {}
assert res.get("protocol_version") == 1, msg
assert res.get("cwd") == "/home/towaflow", msg
print("Verified runner.hello:", res)
PY

echo "Antigravity image smoke checks passed for ${IMAGE}"
