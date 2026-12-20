## 📘 Documentazione Concettuale – Funzione `script.fn_available_actions_lotto`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il documento
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — il vocabolario degli stati fiscali, comune a lotto e fattura
> * [config.stati_doc_fiscale_transizioni](/dbzero/config/tabelle/stati_doc_fiscale_transizioni) — la matrice dei passaggi
>
> Approfondimento funzioni:
>
> * [script.fn_doc_azioni_permesse](/dbzero/script/funzioni/fn_doc_azioni_permesse) — i passaggi manuali che l'utente può fare dallo stato corrente
> * [script.fn_check_lotto_annullabile](/dbzero/script/funzioni/fn_check_lotto_annullabile), [script.fn_check_lotto_riportabile_a_draft](/dbzero/script/funzioni/fn_check_lotto_riportabile_a_draft) — i motivi che spengono annullo e ritorno in bozza
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il lotto e il suo ciclo
> * [Modello del documento di vendita](/guide/modello-documento-di-vendita#6-chi-puo-il-permesso-sul-passaggio) — chi può: il permesso sul passaggio
> * [Linee guida SQL](/linee-guida-sql) — §12: la capability e le sue regole

---

### 🎯 Scopo Principale

La capability del lotto di fatturazione per il dettaglio dell'API: quali azioni proporre sul lotto, quali spegnere e perché.

Il pulsante e la funzione che esegue l'azione leggono la stessa precondizione: un'azione che il database rifiuterebbe arriva spenta, col motivo, invece di essere accesa e fallire.

---

### Le azioni vengono dalla matrice, filtrate dal permesso

Le azioni di stato sono i passaggi **manuali** della matrice fiscale dallo stato corrente del lotto, letti da `script.fn_doc_azioni_permesse`: righe ammesse, che non valgono per la sola fattura, `manuale`, con `action_key` e `label_key` nel `meta`.

Un passaggio che porta un'azione di processo sulla sua riga della matrice si **nasconde** a chi non ha l'azione. Uno stato che non lo permette, invece, **spegne** l'azione e dice perché.

Ogni azione porta la chiave e l'etichetta, la destinazione col suo codice e la sua descrizione leggibile, se chiede conferma, l'aspetto, `enabled` e l'elenco intero dei motivi (`reasons`).

---

### I motivi, per nome dell'azione

* L'azione `annulla` prende i motivi di `script.fn_check_lotto_annullabile`.
* L'azione `riporta_a_draft` prende quelli di `script.fn_check_lotto_riportabile_a_draft`.
* Le altre sono accese, senza motivi.

Sono le stesse check che le funzioni d'annullo e di ritorno in bozza usano per rifiutare.

---

### La ristampa non è un passaggio

La ristampa non nasce dalla matrice: stampare è leggere, non cambia lo stato. Si aggiunge in coda alle azioni, accesa e con conferma, quando il lotto è nello stato `DEFINITIVA`; negli altri stati non compare.

---

### Che cosa dice, oltre alle azioni

* `can_change_state` — vero se almeno un passaggio di stato è **acceso**; la ristampa non conta.
* `stato_codice` — il codice interno dello stato corrente.
* `tipo_lotto` — il tipo del lotto.

Restituisce `NULL` se il lotto non si legge.

---

### ⛔ Che cosa non espone: l'avanzamento degli step

L'avanzamento e il rilancio degli step del lotto non sono qui. Il loro verdetto (criticità attive, esistenza dello step successivo, avanzare contro rilanciare lo stesso step) vive per intero nel backend: ricostruirlo qui ne farebbe una seconda copia. Finché quella regola sta nel backend, il database non finge di possederla.

---

### ⚠️ Che cosa oggi non copre

* I motivi si scelgono dal **nome** dell'azione (`annulla`, `riporta_a_draft`), non dal significato della destinazione (lo stato d'annullo, lo stato iniziale) come nelle altre capability di vendita. Se nella matrice si rinomina un `action_key`, il motivo si stacca in silenzio e il pulsante appare acceso.
* La ristampa compare solo sullo stato `DEFINITIVA`, scritto nel corpo e non letto da una colonna del vocabolario: negli stati successivi del lotto numerato non compare.
* `can_change_state` conta le sole azioni accese, mentre la regola delle capability chiede di contare anche quelle spente, perché la barra compaia col pulsante grigio e il suo motivo; le capability dell'ordine, della bolla, del contratto, dell'offerta e del reso contano anche quelle spente.
* Le azioni non portano `reason` e `reason_key`, il primo motivo, che le altre capability di vendita (tranne la commessa) emettono accanto a `reasons`.

---

### Test

* `db/pgtap/vendite/test-available-actions-lotto-v1.sql` — il pulsante e la funzione dicono la stessa cosa: l'annullo e il ritorno in bozza spenti col motivo dove la funzione rifiuta.
* `db/pgtap/vendite/test-fattura-lotto-al-modello-v1.sql` — il lotto sul modello del documento: la matrice, il permesso sul passaggio, la capability.

---

### Note di migrazione

* 2026-08-04 — nasce: fino ad allora il pulsante «Annulla lotto» era visibile anche dove la funzione d'annullo rifiuta, e la precondizione era ricopiata nel frontend.
* 2026-09-27, 2026-09-28 — le azioni non portano più icona e colore: li sceglie il frontend dalla chiave.
* 2026-10-27 — i passaggi permessi arrivano da `script.fn_doc_azioni_permesse`, col permesso sul passaggio.

---

{% include-markdown "signature-core.md" %}
