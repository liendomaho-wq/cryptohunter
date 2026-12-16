# CryptoHunter

Documento maestro del proyecto. Guardalo: contiene la arquitectura completa,
las decisiones tomadas y el historial de iteraciones.

App Android nativa con estética de terminal para auditar y recuperar saldos en
redes blockchain, operando 100 % local en el dispositivo.

## 1. Qué es

Un escáner de saldos con barrido autofinanciado. El usuario pega su dirección
pública de retiro, toca una red, y el motor recorre un corpus de rutas y claves
conocidas. Cada dirección con saldo **mayor al costo de gas** se barre hacia una
billetera interna volátil llamada **la pila**, descontando el gas del propio
hallazgo. Cuando la pila supera el umbral de retiro, una notificación nativa
avisa y el usuario pulsa ENVIAR para liquidar a su MetaMask.

Sin backend. Sin cuentas. Sin base de datos. Sin telemetría.

## 2. Regla financiera única
si (saldo <= costo_de_gas) -> descartar, no gastar nada
si (saldo > costo_de_gas) -> barrer, gas desde el hallazgo, neto a la pila
Ejemplo sobre Base, 10 direcciones con $0,10:

| concepto | monto |
| --- | --- |
| bruto | $1,000 |
| gas 10 × $0,002 | −$0,020 |
| **en la pila** | **$0,980** |
| gas de liquidación | −$0,002 |
| **neto al usuario** | **$0,978** |
| eficiencia | 97,8 % |

Inversión inicial del usuario: cero.

Umbral de notificación: **$5 acumulados en la pila**. Es un valor fijo en
`App.js`, no configurable desde la interfaz.

Los precios usados para calcular el `$` están fijos en `src/core.js`
(SOL 150, ETH 3000, POL 0,4, BNB 600). **No son cotización en vivo**: el
contador es una estimación de orden de magnitud, no un saldo contable.

## 3. Redes

| red | id | gas aprox | por qué |
| --- | --- | --- | --- |
| Solana | — | $0,0005 | el más barato, máxima tasa de éxito |
| Base | 8453 | $0,002 | L2 barata, ETH |
| Polygon | 137 | $0,005 | POL nativo |
| Arbitrum | 42161 | $0,010 | L2, ETH |
| BNB Chain | 56 | $0,030 | BNB nativo |

Descartado a propósito: Ethereum L1 (gas prohibitivo), ETC/ETHW/Zephyr (bajo
impacto), minería CPU/GPU, bots de Telegram, gas tanks externos, cron en la nube.

## 4. Seguridad

- Claves derivadas y firmadas **en el teléfono**. Ninguna sale del dispositivo.
- Los RPC solo ven transacciones ya firmadas.
- Estado en RAM (`useState` / `useRef`). Sin `AsyncStorage`, sin archivos.
- Botón **PURGAR** y purga automática al pasar a segundo plano: se anulan las
  referencias y se descartan las claves.
- La purga automática **respeta los fondos**: si la pila tiene saldo, las claves
  se conservan y solo se purga cuando la pila está vacía. Mientras haya un
  escaneo en curso tampoco purga.
- Rotación de endpoint RPC en cada llamada para no concentrar el rastro en un
  proveedor.
- Para anonimato de red real: Orbot en modo VPN antes de abrir la app.
- La clave de la pila se muestra en pantalla: si cerrás la app con fondos
  dentro, esa es tu única recuperación.

## 5. Arquitectura
App.js UI, estado, ciclo de vida, purga
src/core.js redes, RPC rotado, derivación, corpus, motor de barrido
android/.../NotifierModule.kt notificación nativa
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
4. Gradle 8.6 compila **`assembleRelease`**.
5. El APK queda en **Releases**.

### Debug vs release (el error más común)

Un APK de **debug** no contiene `index.android.bundle`: al instalarlo sin Metro
corriendo aparece la pantalla roja *"Unable to load script. Make sure you're
either running Metro… or that your bundle is packaged correctly for release."*

Por eso el workflow compila `assembleRelease`, y además verifica con `unzip -l`
que `assets/index.android.bundle` esté dentro del APK antes de publicarlo. Si la
verificación falla, el build se corta y no se publica nada.

El bloque `react { }` de `android/app/build.gradle` fija
`debuggableVariants = []`, así que el bundling corre en todas las variantes y no
solo en release. `fix.sh` aborta si ese bloque desaparece.

Para compilar a mano:

```bash
npx react-native bundle --platform android --dev false \
  --entry-file index.js --bundle-output android/app/src/main/assets/index.android.bundle
cd android && ./gradlew assembleRelease
