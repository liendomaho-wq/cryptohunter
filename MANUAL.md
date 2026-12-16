# Manual de uso de CryptoHunter

## 1. Dónde consigo mi dirección de retiro

La app NO guarda tus claves. Solo necesita tu **dirección pública** (nunca la
frase semilla).

### Redes EVM: Base, Polygon, Arbitrum, BNB Chain
Las cuatro usan el mismo formato `0x…` y la misma dirección. Una sola dirección
te sirve para las cuatro.

1. Instalá **MetaMask** desde Play Store o metamask.io.
2. Creá la wallet y guardá la frase semilla en papel.
3. Tocá el nombre de la cuenta arriba → **Copiar dirección**.
4. Pegala en CryptoHunter.

Para **ver** el saldo que llegue tenés que agregar la red en MetaMask
(Ajustes → Redes → Agregar red):

| red      | chainId | RPC                              | símbolo | explorer        |
|----------|---------|----------------------------------|---------|-----------------|
| Base     | 8453    | https://mainnet.base.org         | ETH     | basescan.org    |
| Polygon  | 137     | https://polygon-rpc.com          | POL     | polygonscan.com |
| Arbitrum | 42161   | https://arb1.arbitrum.io/rpc     | ETH     | arbiscan.io     |
| BNB Chain| 56      | https://bsc-dataseed.binance.org | BNB     | bscscan.com     |

### Solana
MetaMask no sirve para Solana. Necesitás **Phantom**.

1. Instalá Phantom desde Play Store o phantom.app.
2. Creá la wallet, guardá la semilla.
3. Tocá **Recibir** → copiá la dirección (base58, sin 0x).

## 2. Instalar el APK

1. Andá a la pestaña **Releases** del repo y bajá el `.apk`.
2. Al abrirlo, Android avisa que es de origen desconocido. Tocá
   **Configuración → Permitir desde esta fuente**.
3. Volvé e instalá. Play Protect puede advertir: **Instalar de todos modos**.

## 3. Operar

1. Abrí la app y aceptá el permiso de notificaciones.
2. Pegá tu dirección en el campo de arriba. Si el formato no cierra, no deja
   arrancar.
3. Tocá una red. La consola arranca sola.

### Lectura de la consola

| color          | significa                                              |
|----------------|--------------------------------------------------------|
| azul           | estado del sistema, dirección que se está auditando     |
| rojo           | dirección sin saldo o con saldo menor al gas, descartada|
| verde          | hallazgo que supera el gas, con el neto en USD          |
| verde brillante| reclamo ejecutado, con hash y link al explorer          |

## 4. Retirar

1. Cuando el contador de la pila pasa el umbral, llega una notificación.
2. Verificá que la dirección de destino sea la tuya, carácter por carácter.
3. Pulsá **ENVIAR**. La pila se liquida a tu wallet.
4. Abrí el link del explorer y confirmá que la transacción entró.

## 5. Antes de cerrar

**Anotá o capturá la clave de la pila** que aparece debajo del campo de
dirección. Si cerrás la app con fondos adentro, esa es tu única recuperación.

Pulsá **PURGAR** al terminar: borra claves y deja todo limpio.

## 6. Problemas frecuentes

| síntoma | causa | solución |
|---------|-------|----------|
| "destino inválido" en Solana | pegaste una 0x | usá una dirección base58 de Phantom |
| todo rojo, nada verde | el corpus no tiene dust en ese momento | probá otra red o dejalo ciclar |
| "Saldo insuficiente para gas" | el hallazgo no cubre la comisión | normal, la app lo descarta solo |
| el saldo no aparece en MetaMask | falta agregar la red | agregala con la tabla de arriba |
| la pila quedó con fondos y cerré | clave en RAM perdida | recuperala con la clave anotada |
| Play Protect bloquea | APK fuera de la Play Store | "Instalar de todos modos" |
