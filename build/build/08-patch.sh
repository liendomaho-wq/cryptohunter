#!/usr/bin/env bash
set -uo pipefail
WS="${GITHUB_WORKSPACE:-$(pwd)}"
cd "$WS"

echo "==> PATCH 1: Gradle / rutas de node_modules"
# symlink: hace resolubles todas las rutas relativas android/node_modules/*
ln -sfn "$WS/node_modules" android/node_modules

# rutas absolutas como respaldo
touch android/gradle.properties
for kv in \
  "reactNativeDir=$WS/node_modules/react-native" \
  "codegenDir=$WS/node_modules/@react-native/codegen" \
  "cliFile=$WS/node_modules/react-native/cli.js" \
  "hermesCommand=$WS/node_modules/react-native/sdks/hermesc/%OS-BIN%/hermesc"
do
  k="${kv%%=*}"
  sed -i "/^${k}=/d" android/gradle.properties
  echo "$kv" >> android/gradle.properties
done
echo "    OK"

echo "==> PATCH 2: buildSolTx en src/core.js"
if grep -q 'buildSolTx' src/core.js; then
  echo "    ya existe, no se toca"
else
  cat >> src/core.js <<'EOF'

// ===== PATCH: constructor de transaccion SOL firmable =====
async function buildSolTx(connection, fromKeypair, toPubkey, lamports) {
  const {
    PublicKey, SystemProgram, TransactionMessage,
    VersionedTransaction, ComputeBudgetProgram
  } = require('@solana/web3.js');

  const from = fromKeypair.publicKey;
  const to = new PublicKey(toPubkey);
  const { blockhash, lastValidBlockHeight } =
    await connection.getLatestBlockhash('confirmed');

  const msg = new TransactionMessage({
    payerKey: from,
    recentBlockhash: blockhash,
    instructions: [
      ComputeBudgetProgram.setComputeUnitLimit({ units: 60000 }),
      ComputeBudgetProgram.setComputeUnitPrice({ microLamports: 50000 }),
      SystemProgram.transfer({ fromPubkey: from, toPubkey: to, lamports })
    ]
  }).compileToV0Message();

  const tx = new VersionedTransaction(msg);
  tx.sign([fromKeypair]);
  return { tx, blockhash, lastValidBlockHeight };
}

async function sendSolTx(connection, fromKeypair, toPubkey, lamports) {
  const { tx, blockhash, lastValidBlockHeight } =
    await buildSolTx(connection, fromKeypair, toPubkey, lamports);
  const sig = await connection.sendRawTransaction(tx.serialize(), {
    skipPreflight: false, maxRetries: 3
  });
  await connection.confirmTransaction(
    { signature: sig, blockhash, lastValidBlockHeight }, 'confirmed'
  );
  return sig;
}

if (typeof module !== 'undefined' && module.exports) {
  module.exports.buildSolTx = buildSolTx;
  module.exports.sendSolTx = sendSolTx;
}
if (typeof exports !== 'undefined') {
  exports.buildSolTx = buildSolTx;
  exports.sendSolTx = sendSolTx;
}
EOF
  echo "    inyectado"
fi

echo "==> Verificacion final"
grep -q 'buildSolTx' src/core.js && echo "    buildSolTx OK" || { echo "    FALLO"; exit 1; }
test -e android/node_modules/react-native/ReactAndroid/gradle.properties \
  && echo "    ReactAndroid OK" || { echo "    FALLO ReactAndroid"; exit 1; }
echo "==> Parches aplicados"
