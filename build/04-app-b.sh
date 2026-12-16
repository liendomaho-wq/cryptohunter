#!/usr/bin/env bash
set -euo pipefail

cat >> App.js <<'X'

  return (
    <SafeAreaView style={s.root}>
      <View style={s.hd}>
        <View>
          <Text style={s.brand}>CRYPTO<Text style={{ color: C.blue }}>HUNTER</Text></Text>
          <Text style={s.sub}>{run ? (prog ? `AUDITANDO ${prog}` : 'AUDITANDO…') : 'EN ESPERA'}</Text>
        </View>
        <View style={{ alignItems: 'flex-end' }}>
          <Text style={s.lb}>PILA</Text>
          <Text style={s.usd}>${pile.usd.toFixed(4)}</Text>
          <Text style={s.cn}>{pile.n} reclamo(s)</Text>
        </View>
      </View>

      <View style={{ padding: 12 }}>
        <TextInput style={s.inp} placeholder="0x… dirección destino (MetaMask)"
          placeholderTextColor={C.dim} autoCapitalize="none" autoCorrect={false}
          value={dest} onChangeText={setDest} editable={!run} />
        <TouchableOpacity onPress={verify} disabled={run} style={s.vf}>
          <Text style={s.vfT}>VERIFICAR DESTINO EN LAS 5 REDES</Text>
        </TouchableOpacity>
        {pkey.e ? <Text style={s.pk} selectable>clave EVM pila: {pkey.e}</Text> : null}
        {pkey.s ? <Text style={s.pk} selectable>clave SOL pila: {pkey.s}</Text> : null}
      </View>

      <View style={s.grid}>
        {ORDER.map((k) => (
          <TouchableOpacity key={k} disabled={run} onPress={() => scan(k)}
            style={[s.coin, active === k && run && { borderColor: ACC[CHAINS[k].label] }]}>
            <View style={[s.ring, { borderColor: ACC[CHAINS[k].label] }]}>
              <Text style={[s.ringT, { color: ACC[CHAINS[k].label] }]}>{CHAINS[k].label}</Text>
            </View>
          </TouchableOpacity>
        ))}
      </View>

      {run ? <ActivityIndicator color={C.blue} style={{ marginVertical: 6 }} /> : null}

      <ScrollView ref={ref} style={s.con} contentContainerStyle={{ paddingBottom: 20 }}
        keyboardShouldPersistTaps="handled"
        onContentSizeChange={() => ref.current?.scrollToEnd({ animated: false })}>
        {logs.map((l) => (
          <View key={l.id} style={{ flexDirection: 'row', marginBottom: 2 }}>
            <Text style={s.ts}>{l.ts}</Text>
            <Text selectable style={[s.msg, { color: l.k === 'i' ? C.blue : l.k === 'r' ? C.red :
              l.k === 'g' ? C.green : C.bright }]}>{l.m}</Text>
          </View>
        ))}
      </ScrollView>

      <View style={s.ft}>
        <TouchableOpacity style={[s.btn, { backgroundColor: C.green }]} onPress={send} disabled={run}>
          <Text style={s.btnT}>ENVIAR</Text>
        </TouchableOpacity>
        <TouchableOpacity style={[s.btn, { backgroundColor: C.red }]} onPress={halt}>
          <Text style={s.btnT}>STOP</Text>
        </TouchableOpacity>
        <TouchableOpacity style={[s.btn, { backgroundColor: '#2a2a30' }]} onPress={purgeAsk}>
          <Text style={[s.btnT, { color: C.tx }]}>PURGAR</Text>
        </TouchableOpacity>
      </View>
    </SafeAreaView>
  );
}

const s = StyleSheet.create({
  root: { flex: 1, backgroundColor: C.bg },
  hd: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center',
    padding: 14, borderBottomWidth: 1, borderColor: C.bd },
  brand: { color: '#fff', fontSize: 19, fontWeight: '900', letterSpacing: 1.5 },
  sub: { color: C.dim, fontSize: 8, letterSpacing: 2, marginTop: 2 },
  lb: { color: C.dim, fontSize: 8, letterSpacing: 2 },
  usd: { color: C.bright, fontSize: 21, fontWeight: '700', fontFamily: 'monospace' },
  cn: { color: C.dim, fontSize: 9 },
  inp: { backgroundColor: '#000', borderWidth: 1, borderColor: C.bd, borderRadius: 8,
    color: C.tx, padding: 10, fontSize: 11, fontFamily: 'monospace' },
  vf: { marginTop: 6, borderWidth: 1, borderColor: C.bd, borderRadius: 6, paddingVertical: 7,
    alignItems: 'center', backgroundColor: C.p },
  vfT: { color: C.blue, fontSize: 9, letterSpacing: 1, fontWeight: '700' },
  pk: { color: '#3a3a42', fontSize: 9, marginTop: 6, fontFamily: 'monospace' },
  grid: { flexDirection: 'row', gap: 6, paddingHorizontal: 12 },
  coin: { flex: 1, alignItems: 'center', paddingVertical: 8, borderWidth: 1,
    borderColor: C.bd, borderRadius: 10, backgroundColor: C.p },
  ring: { width: 38, height: 38, borderRadius: 19, borderWidth: 2,
    alignItems: 'center', justifyContent: 'center' },
  ringT: { fontSize: 9, fontWeight: '900' },
  con: { flex: 1, backgroundColor: '#000', borderTopWidth: 1, borderColor: C.bd,
    borderBottomWidth: 1, padding: 8, marginTop: 8 },
  ts: { color: '#2e2e36', fontSize: 9, marginRight: 6, marginTop: 2 },
  msg: { fontSize: 10, flex: 1 },
  ft: { flexDirection: 'row', gap: 8, padding: 12, borderTopWidth: 1, borderColor: C.bd },
  btn: { flex: 1, borderRadius: 8, paddingVertical: 14, alignItems: 'center' },
  btnT: { color: '#000', fontWeight: '900', fontSize: 11, letterSpacing: 1 },
});
X

echo "  ok: 04-app-b"
