# cryptohunter# CryptoHunter

Documento maestro del proyecto. Guardalo: contiene la arquitectura completa,
las decisiones tomadas y el historial de iteraciones.

App Android nativa con estética de terminal para auditar y recuperar saldos en
redes blockchain, operando 100 % local en el dispositivo.

---

## 1. Qué es

Un escáner de saldos con barrido autofinanciado. El usuario pega su dirección
pública de retiro, toca una red, y el motor recorre un corpus de rutas y claves
conocidas. Cada dirección con saldo **mayor al costo de gas** se barre hacia una
billetera interna volátil llamada **la pila**, descontando el gas del propio
hallazgo. Cuando la pila supera el umbral de retiro, una notificación nativa
avisa y el usuario pulsa ENVIAR para liquidar a su MetaMask.

Sin backend. Sin cuentas. Sin base de datos. Sin telemetría.

## 2. Regla financiera única

```
si (saldo <= costo_de_gas)  ->  descartar, no gastar nada
si (saldo >  costo_de_gas)  ->  barrer, gas desde el hallazgo, neto a la pila
```

Ejemplo sobre Base, 10 direcciones con $0,10:

| concepto          | monto    |
|-------------------|----------|
| bruto             | $1,000   |
| gas 10 × $0,002   | −$0,020  |
| **en la pila**    | **$0,980** |
| gas de liquidación| −$0,002  |
| **neto al usuario**| **$0,978** |
| eficiencia        | 97,8 %   |

Inversión inicial del usuario: cero.

## 3. Redes

| red      | id     | gas aprox | por qué |
|----------|--------|-----------|---------|
| Solana   | —      | $0,0005   | el más barato, máxima tasa de éxito |
| Base     | 8453   | $0,002    | L2 barata, ETH |
| Polygon  | 137    | $0,005    | POL nativo |
| Arbitrum | 42161  | $0,010    | L2, ETH |
| BNB Chain| 56     | $0,030    | BNB nativo |

Descartado a propósito: Ethereum L1 (gas prohibitivo), ETC/ETHW/Zephyr (bajo
impacto), minería CPU/GPU, bots de Telegram, gas tanks externos, cron en la nube.

## 4. Seguridad

- Claves derivadas y firmadas **en el teléfono**. Ninguna sale del dispositivo.
- Los RPC solo ven transacciones ya firmadas.
- Estado en RAM (`useState` / `useRef`). Sin `AsyncStorage`, sin archivos.
- Botón **PURGAR** y purga automática al pasar a segundo plano (si no hay
  escaneo activo): se anulan las referencias y se descartan las claves.
- Rotación de endpoint RPC en cada llamada para no concentrar el rastro en un
  proveedor.
- Para anonimato de red real: Orbot en modo VPN antes de abrir la app.
- La clave de la pila se muestra en pantalla: si cerrás la app con fondos
  dentro, esa es tu única recuperación.

## 5. Arquitectura

```
App.js              UI, estado, ciclo de vida, purga
src/core.js         redes, RPC rotado, derivación, corpus, motor de barrido
android/.../NotifierModule.kt   notificación nativa
```

Dependencias criptográficas: `ethers` (secp256k1, firma EVM), `@noble/curves`
(ed25519, firma Solana), `@noble/hashes` (SLIP-0010), `@scure/base` (base58).
Sin `@solana/web3.js` ni `bitcoinjs`: el RPC es JSON-RPC crudo y la transacción
Solana se serializa a mano. Menos dependencias, build determinista.

## 6. Corpus

`WEAK` = 15 semillas: 12 claves secuenciales (`0x00…01` a `0x00…0c`) más 3
claves de desarrollo públicas conocidas.

`PE` / `PS` = rutas BIP44 estándar (`m/44'/60'/0'/0/n` y `m/44'/501'/n'/0'`).

Producto = 60 direcciones por ciclo. Finito y real: no hay magia, hay
direcciones que efectivamente reciben dust y otras que no.

## 7. Cómo se construye

Todo el proyecto se genera desde `setup.sh` dentro de GitHub Actions. No hace
falta PC ni Android Studio.

1. Repo público en GitHub.
2. `setup.sh` genera los 27 archivos.
3. `fix.sh` aplica parches de compatibilidad.
4. Gradle 8.6 compila el APK.
5. El APK queda en **Releases**.

Detalle importante: el `debug.keystore` lo genera `keytool` en el propio runner,
así que el APK sale firmado y es instalable.

## 8. Uso

1. Instalar el APK (permitir orígenes desconocidos).
2. Pegar la dirección de retiro en el campo superior.
3. Tocar una red. La consola arranca sola.
4. Azul = sistema y direcciones. Rojo = descartada sin saldo. Verde = hallazgo
   que supera el gas. Verde brillante = reclamo hecho, con hash y explorer.
5. Al pasar el umbral llega la notificación. Pulsar ENVIAR.
6. PURGAR al terminar.

## 9. Historial de iteraciones

- **v1** — primer diseño React Native con BTC y Ethereum L1 incluidos.
- **v2** — recorte a cinco redes baratas, corpus embebido, la pila, regla
  estricta saldo > gas, notificaciones nativas.
- **Demo HTML** — prototipo navegable para validar el núcleo sin compilar.
- **Expo Go** — variante de prueba en teléfono con `expo-notifications`.
- **v3 (actual)** — build por GitHub Actions con Gradle fijado y parches.

## 10. Errores ya resueltos

| síntoma | causa | solución |
|---------|-------|----------|
| workflow no arranca | archivo en `github/workflows` sin punto | mover a `.github/workflows` |
| `foojay-resolver-convention not found` | Gradle del runner más nuevo que RN 0.74 | instalar Gradle 8.6 fijo |
| `native_modules.gradle` no existe | falta `cli-platform-android` | agregar a devDependencies (`fix.sh`) |

## 11. Pendientes

- `sweepFromPile` está implementado vía `sweep(c, src, dest, log)`.
- Tokens ERC-20 / SPL además del nativo.
- Exportar el mnemónico de la pila antes de purgar.
- Build release con keystore propio en lugar de debug.
