## 📘 Documentazione Concettuale – Trigger function `script.trgfn_righe_guard_periodicita_canone`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — una delle due tabelle su cui è montato
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — l'altra
> * [config.periodicita](/dbzero/config/tabelle/periodicita) — le periodicità ammesse
>
> Approfondimento funzioni:
>
> * [script.trgfn_righe_default_periodicita_da_listino](/dbzero/script/funzioni/trgfn_righe_default_periodicita_da_listino) — il default che viene prima
> * [vendite.fn_contratti_addebiti_maturati](/dbzero/vendite/funzioni/fn_contratti_addebiti_maturati) — chi legge la periodicità per addebitare il canone
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il canone e i tre dati che lo addebitano

---

### 🎯 Scopo Principale

Rifiuta una riga di contratto o di offerta a canone che non dice ogni quanto si addebita. Senza la periodicità il canone non si può addebitare.

---

### Che cosa rifiuta

Un inserimento, o un aggiornamento dell'erogazione o della periodicità, che lascia senza
periodicità una riga `CANONE` → `E_RIGA_CANONE_SENZA_PERIODICITA`, sul campo `periodicita`.

* L'adesione e il prezzo forzato la ereditano dal listino, se il listino la dice: il default
  scatta prima. Se il listino non la dice, la riga la deve scrivere.
* L'articolo aggiunto (fuori listino) non eredita niente: la periodicità la sceglie
  l'operatore. Un «mensile» d'ufficio farebbe passare un canone annuale fatturato dodici volte.
* L'esclusione non ha erogazione e non si giudica; una riga che non è a canone nemmeno.
* Dietro il guard ci sono i vincoli `chk_contrighe_canone_periodicita` e
  `chk_offerte_eccezioni_canone_periodicita`, con la stessa regola: il guard parla prima e dice
  quale campo correggere, il vincolo copre le strade che il trigger non percorre.

---

### L'ordine è il nome

Il guard sta nella fascia `_a10_` e il nome lo mette dopo i default dell'erogazione e della
periodicità e dopo i guard dell'erogazione (a una riga che non può essere a canone parla prima
il perimetro), prima della quantità per fonte.

Il montaggio scatta solo su una riga a canone senza periodicità; il corpo ripete la stessa
condizione, così la funzione resta corretta anche montata senza quel filtro.

---

### Una sola regola ai due capi

Una funzione sola per le due tabelle gemelle: il passaggio dall'offerta al contratto e la
revisione dell'offerta copiano la periodicità, e la regola deve essere la stessa ai due capi.
L'argomento del trigger è la colonna del documento padre (`contratto_id`, `offerta_id`), solo
per il contesto dell'errore. Gli obblighi dell'erogazione e della quantità per fonte hanno guard
fatti allo stesso modo, ognuno col suo predicato, il suo codice e il suo campo.

---

### Codici errore

* `E_RIGA_CANONE_SENZA_PERIODICITA` — riga a canone senza periodicità. Campo `periodicita`.

---

### Test

* `db/pgtap/vendite/test-righe-canone-periodicita-obbligatoria-v1.sql` — i vincoli, il
  montaggio e il suo ordine, il rifiuto sulle due tabelle col codice e col campo, la riga a una
  tantum che passa senza periodicità.

---

### Note di migrazione

* 2026-11-01 — nasce col vincolo di tabella: prima la riga si salvava, e il push la scartava
  a ogni giro (`SENZA_PERIODICITA`), visibile solo dal cruscotto.

---

{% include-markdown "signature-core.md" %}
