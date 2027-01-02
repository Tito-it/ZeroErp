## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_contratti_freeze_listino_versione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — la tabella su cui è montato
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — le aggiunte di un contratto senza listino
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — le versioni del listino
>
> Approfondimento funzioni:
>
> * [script.fn_check_listino_congelabile](/dbzero/script/funzioni/fn_check_listino_congelabile) — se c'è una versione con cui partire: la stessa check spegne «Attiva»
> * [vendite.fn_listino_versione_operativa](/dbzero/vendite/funzioni/fn_listino_versione_operativa) — quale versione si fissa
> * [vendite.trgfn_contratti_guard_transizione_stato](/dbzero/vendite/funzioni/trgfn_contratti_guard_transizione_stato) — le altre condizioni dell'attivazione
> * [vendite.trgfn_contratti_versione_solo_se_bloccata](/dbzero/vendite/funzioni/trgfn_contratti_versione_solo_se_bloccata) — toglie la versione a chi non ha i prezzi bloccati
> * [vendite.trgfn_doc_testata_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_testata_lock_fuori_bozza) — dopo l'attivazione la versione non si cambia
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il contratto segue il listino, salvo i prezzi bloccati

---

### 🎯 Scopo Principale

Quando un contratto si attiva, controlla che abbia dei prezzi con cui partire e, se è a prezzi bloccati, fissa la versione di listino che terrà per tutta la durata.

---

### Solo all'attivazione

Lavora sul passaggio dalla bozza allo stato attivo, che riconosce dalle marche del vocabolario. Su ogni altro cambio di stato non fa niente.

---

### Che cosa controlla, e che cosa scrive

| Il contratto | Che cosa succede |
| --- | --- |
| senza listino | deve avere almeno un'`AGGIUNTA` accesa col suo prezzo, o non si attiva |
| con listino | il listino deve avere una versione in vigore alla più tarda fra oggi e l'inizio del contratto, o non si attiva |
| …che segue il listino | la versione resta vuota |
| …a prezzi bloccati | si fissa quella versione |
| …a prezzi bloccati, con la versione già portata dall'offerta | resta quella, anche se nel frattempo è finita: è quella che il cliente ha firmato |

⭐ Il controllo vale anche per chi segue il listino e non fissa niente: senza una versione quel giorno non avrebbe prezzi. Contro il giorno d'inizio, e non solo oggi, perché un contratto futuro può contare su una versione che deve ancora cominciare.

---

### Parla prima delle altre condizioni

Fra i controlli dell'attivazione questo viene per primo: se manca il listino, l'operatore legge quello, e non un problema sulle righe. È lo stesso ordine con cui il pulsante dice il suo motivo.

---

### Chi tiene pulita la versione in bozza

Un altro trigger fa in modo che la versione ci sia solo quando serve: la toglie a un contratto che non ha i prezzi bloccati, e a prezzi bloccati la toglie se cambia il listino, perché era di quello vecchio. Su questo si reggono i lettori che chiedono «la versione fissata,
altrimenti quella in vigore».

---

### ⚠️ Che cosa oggi non copre

* Il rifiuto di un contratto senza listino e senza righe mostra l'id del contratto invece del numero (OC-10).

---

### Codici errore

* `E_CONTRATTO_NEGOZIATO_PURO_SENZA_RIGHE` — senza listino, e senza un'aggiunta col prezzo.
* `E_CONTRATTO_ATTIVAZIONE_SENZA_VERSIONE_LISTINO` — il listino non ha una versione in vigore a quella data.

---

### Test

* `db/pgtap/vendite/test-contratto-prezzi-bloccati-v1.sql` — la versione fissata, e quella portata dall'offerta.
* `db/pgtap/vendite/test-contratto-segue-listino-v1.sql` — chi segue il listino, e il listino che comincia col contratto.
* `db/pgtap/vendite/test-contratto-stati-dal-vocabolario-v1.sql` — il passaggio riconosciuto dalle marche.

---

### Note di migrazione

* 2026-05-15 — nasce, e fissa la versione di ogni contratto all'attivazione (brief-db-refactor-contratti-completo).
* 2026-12-17 — la versione si fissa solo a prezzi bloccati (brief-db-listino-versione-chiusa-dalle-date).

---

{% include-markdown "signature-core.md" %}
