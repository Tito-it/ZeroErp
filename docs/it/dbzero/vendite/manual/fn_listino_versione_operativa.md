## 📘 Documentazione Concettuale – Funzione `vendite.fn_listino_versione_operativa`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — le versioni fra cui sceglie
>
> Approfondimento funzioni:
>
> * [vendite.fn_listino_versione_alla_data](/dbzero/vendite/funzioni/fn_listino_versione_alla_data) — la regola di fondo, per un giorno qualunque
> * [vendite.fn_documento_listino_operativo](/dbzero/vendite/funzioni/fn_documento_listino_operativo) — la stessa risposta a partire dal documento
> * [script.fn_check_listino_congelabile](/dbzero/script/funzioni/fn_check_listino_congelabile) — se il documento ha una versione con cui partire
> * [vendite.trgfn_contratti_freeze_listino_versione](/dbzero/vendite/funzioni/trgfn_contratti_freeze_listino_versione) — l'attivazione del contratto
> * [vendite.trgfn_offerte_commerciali_guard_transizione](/dbzero/vendite/funzioni/trgfn_offerte_commerciali_guard_transizione) — l'emissione dell'offerta
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il contratto segue il listino, salvo i prezzi bloccati
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — l'offerta emessa tiene i suoi prezzi

---

### 🎯 Scopo Principale

Dice su quale versione di listino si lavora **adesso** a un contratto o a un'offerta: per mostrarne le righe, accendere i pulsanti, fissare i
prezzi.

---

### Oggi, o il giorno in cui il documento comincia

È la versione che dà i prezzi al documento (`vendite.fn_listino_versione_alla_data`) nel giorno **più tardo** fra oggi e la sua decorrenza:

* un contratto già cominciato si guarda a oggi;
* uno che comincia fra un mese si guarda al suo primo giorno: avrà i prezzi di allora, e mostrare quelli di oggi sarebbe sbagliato;
* l'offerta non passa una decorrenza, e vale oggi.

Una versione fissata vince in ogni caso.

---

### ⭐ La stessa risposta a video e al momento di fissare

L'emissione dell'offerta e l'attivazione del contratto a prezzi bloccati fissano **questa** versione. Chi compone il documento vede quindi le
righe della versione che verrà fissata, non di un'altra.

Per questo riceve i valori della testata e non il suo id: al momento del passaggio il controllo ha in mano la riga nuova, che nella tabella
non c'è ancora. Una funzione per id leggerebbe quella di prima.

---

### ⛔ Non è la versione di un addebito

Quella si chiede alla data dell'addebito, con `vendite.fn_listino_versione_alla_data`.

---

### Test

* `db/pgtap/vendite/test-listino-versione-in-vigore-v1.sql` — la regola sta in una sede sola.
* `db/pgtap/vendite/offerte_commerciali/test-offerta-emissione-congela-listino-v1.sql` — la versione fissata all'emissione.
* `db/pgtap/vendite/test-contratto-prezzi-bloccati-v1.sql` — la versione fissata all'attivazione, solo a chi blocca i prezzi.

---

### Note di migrazione

* 2026-10-07 — nasce, per dare la stessa risposta alla lista delle righe e al momento in cui la versione si fissa.
* 2026-12-17 — entra la decorrenza: un contratto futuro si guarda al suo primo giorno.

---

{% include-markdown "signature-core.md" %}
