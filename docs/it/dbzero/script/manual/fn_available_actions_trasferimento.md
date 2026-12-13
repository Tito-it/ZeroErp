## 📘 Documentazione Concettuale – Funzione `script.fn_available_actions_trasferimento()`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> • [script.fn_available_actions_documento_interno](/dbzero/script/funzioni/fn_available_actions_documento_interno) — **dove sta la regola**: le chiavi del blob, da dove vengono le azioni e la terna di «Registra»
> • [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — il documento
> • le gemelle: [script.fn_available_actions_inventario](/dbzero/script/funzioni/fn_available_actions_inventario), [script.fn_available_actions_rettifica](/dbzero/script/funzioni/fn_available_actions_rettifica)

---

### 🎯 Scopo Principale

La capability di un trasferimento interno di magazzino per il dettaglio API: quali azioni
proporre, quali spegnere e perché, che cosa si può ancora modificare.

**È un involucro**, e non ha una regola propria: chiama
`script.fn_available_actions_documento_interno('TRASFERIMENTO', id)`, dove la regola sta una
volta sola per le tre famiglie di documenti interni. Esiste perché il backend chiama per
**entità**, come negli altri domini, e perché il giorno in cui il trasferimento avesse una
chiave in più si sdoppia l'involucro, non la regola.

`NULL` se il documento non si legge: il 404 lo dà il backend sulla testata. `STABLE` e
`SECURITY INVOKER`, eseguibile dall'applicazione come le gemelle.

---

### ⚠️ Che cosa oggi non copre

Il backend non conosce ancora la famiglia del trasferimento: oggi questa capability non la legge
nessuno.

---

### Test

`db/pgtap/magazzino/test-documenti-interni-merce-e-identita-v1.sql` (test 5): «Registra» spento
col motivo della merce, letto da questo involucro.

---

### Note di migrazione

* 2026-12-12 — nasce con `brief-db-revisione-magazzino` (Q8 (a)): il corpo accettava il
  trasferimento dal 2026-09-28, l'involucro mancava.

---

{% include-markdown "signature-core.md" %}
