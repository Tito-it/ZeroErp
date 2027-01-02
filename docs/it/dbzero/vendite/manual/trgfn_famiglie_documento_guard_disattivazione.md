## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_famiglie_documento_guard_disattivazione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — la tabella su cui è montato
>
> Approfondimento funzioni:
>
> * [script.fn_check_famiglia_documento_disattivabile](/dbzero/script/funzioni/fn_check_famiglia_documento_disattivabile) — la regola, che questo guard chiama
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — solleva il primo motivo
> * [anagrafiche.fn_ba_ha_storia_emittente](/dbzero/anagrafiche/funzioni/fn_ba_ha_storia_emittente) — il presidio che il guard difende
> * [anagrafiche.fn_get_storia_emittente_ba](/dbzero/anagrafiche/funzioni/fn_get_storia_emittente_ba) — lo stesso presidio, famiglia per famiglia

---

### 🎯 Scopo Principale

Impedisce di spegnere una famiglia di documento che è ancora la regola di qualcuno: che ha registri accesi, o documenti che portano
già un numero.

---

### ⛔ Non difende un catalogo: difende un presidio

Le due funzioni che rispondono «questo billing account ha già documenti?» scorrono le famiglie **accese**. Spegnere una
famiglia la fa uscire dal giro, e i suoi documenti smettono di trattenere il cliente presso l'azienda che li ha scritti.

⚠️ Non ci sarebbe nessun errore e nessuna traccia: il controllo guarderebbe in un posto in meno.

---

### Solo il passaggio verso spento

Riaccendere è sempre lecito per questo guard: rimette in gioco un presidio, non lo toglie. E una famiglia che **nasce** spenta è
legittima, perché si prepara prima e si accende dopo.

⭐ Conta il passaggio, non il valore: il seed riscrive l'interruttore a ogni migrazione, anche quando non cambia, e senza il confronto
fra vecchio e nuovo ogni migrazione che riscrive una famiglia spenta fallirebbe.

---

### ⭐ Chiama la regola, non la riscrive

La regola sta in `script.fn_check_famiglia_documento_disattivabile`, e il guard solleva il **primo** dei suoi motivi: prima i registri
accesi, a cui si rimedia, poi i documenti numerati, a cui non si rimedia. L'elenco delle famiglie spegne il pulsante leggendo la
stessa funzione: il rifiuto e il pulsante spento non possono divergere.

Il rifiuto non nomina un campo: l'operatore ha premuto un interruttore, non compilato una casella. Quello che non va è la situazione.

---

### Codici errore

* `E_ATTIVO_BLOCK_CHILDREN_ACTIVE` — la famiglia ha registri accesi.
* `E_ATTIVO_BLOCK_CHILDREN_EXIST` — la famiglia ha documenti numerati.

---

### Test

* `db/pgtap/vendite/test-famiglie-documento-crud-v1.sql` — lo spegnimento con e senza registri.

---

### Note di migrazione

* 2026-09-01 — nasce con l'amministrazione delle famiglie.

---

{% include-markdown "signature-core.md" %}
