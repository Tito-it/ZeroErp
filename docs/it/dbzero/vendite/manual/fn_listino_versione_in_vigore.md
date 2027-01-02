## 📘 Documentazione Concettuale – Funzione `vendite.fn_listino_versione_in_vigore`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — le versioni, e il vincolo che le tiene separate
> * [config.stati_doc_listino_versioni](/dbzero/config/tabelle/stati_doc_listino_versioni) — il vocabolario, che dice qual è la bozza
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_prezzo_listino_v2_esito](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2_esito) — il risolutore del prezzo, alla data del documento
> * [vendite.fn_listino_versione_alla_data](/dbzero/vendite/funzioni/fn_listino_versione_alla_data) — la fissata, altrimenti quella in vigore
> * [vendite.fn_listino_versione_operativa](/dbzero/vendite/funzioni/fn_listino_versione_operativa) — la versione su cui si lavora a un documento
> * [vendite.fn_listini_in_scadenza_senza_successore](/dbzero/vendite/funzioni/fn_listini_in_scadenza_senza_successore) — le versioni in vigore che finiscono
> * [script.fn_check_listino_riga_rettificabile](/dbzero/script/funzioni/fn_check_listino_riga_rettificabile) — si rettifica solo il listino in vigore
> * [shop.fn_articoli_in_vista](/dbzero/shop/funzioni/fn_articoli_in_vista) — che cosa si vede nel negozio
> * [vendite.trgfn_listini_versioni_guard_per_stato](/dbzero/vendite/funzioni/trgfn_listini_versioni_guard_per_stato) — le date di una versione attivata
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — la vita di una versione

---

### 🎯 Scopo Principale

Dice quale versione di un listino è in vigore in un giorno: quella accesa, fuori dalla bozza, il cui periodo contiene quel giorno. Se non ce n'è
una, non risponde niente.

È la sede unica della domanda: chi la riscrive rischia di rispondere in un altro modo.

---

### Una bozza non è mai in vigore

Qualunque siano le sue date: si sta ancora preparando. La bozza è lo stato che il vocabolario marca come iniziale, letto allo stesso modo da chi
chiede se un listino ha storia e dal risolutore dei prezzi.

---

### ⭐ Al più una versione, per costruzione

| Regola | Chi la tiene |
| --- | --- |
| due versioni **attivate** dello stesso listino non si sovrappongono, nemmeno se sono finite | il vincolo `ex_listini_versioni_no_overlap` |
| di una versione attivata si cambia la sola fine, e solo dai verbi; di una finita con una successiva niente | `vendite.trgfn_listini_versioni_guard_per_stato` |

Per questo la funzione **non ordina e non sceglie**. Se un giorno le versioni fossero due, il difetto sarebbe nel vincolo, e andrebbe corretto lì.

⚠️ Un vincolo non può leggere un'altra tabella: nel suo predicato c'è l'id dello stato «attivata», scritto a mano. Un test lo confronta col codice
del vocabolario.

---

### ⭐ Risponde anche per il passato

Una versione finita è stata in vigore per il suo periodo, e per quei giorni la risposta è lei. Serve al risolutore del prezzo, che lavora sulla data
del documento e non su oggi. La data la dà sempre chi chiama.

---

### Test

* `db/pgtap/vendite/test-listino-versione-in-vigore-v1.sql` — la risposta nel presente e nel passato, la bozza esclusa, il vincolo, la regola
  non riscritta altrove.
* `db/pgtap/vendite/test-listino-versione-al-modello-v1.sql` — l'id scritto nel vincolo è quello dello stato giusto.
* `db/pgtap/vendite/test-listino-stati-dal-vocabolario-v1.sql` — la bozza è quella che dice il vocabolario.

---

### Note di migrazione

* 2026-09-28 — nasce: la stessa domanda era scritta sette volte, e non sempre con la stessa risposta. Il vincolo si allarga alle versioni finite,
  così la risposta è una sola anche nel passato.

---

{% include-markdown "signature-core.md" %}
