#!/usr/bin/env bash
set -euo pipefail

# App.js ya queda completo en build/03-app-a.sh
test -s App.js || { echo "FALTA App.js"; exit 1; }
grep -q "recuperarTodo" App.js || { echo "App.js sin RECUPERAR TODO"; exit 1; }
grep -q "ENVIADO A TU WALLET" App.js || { echo "App.js sin barrido directo"; exit 1; }

echo "  ok: 04-app-b (App.js completo en 03)"
