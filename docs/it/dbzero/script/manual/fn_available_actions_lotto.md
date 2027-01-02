## 📘 Documentazione Concettuale – Funzione `script.fn_available_actions_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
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
> * [script.fn_lotto_ristampabile](/dbzero/script/funzioni/fn_lotto_ristampabile) — gli stati in cui il lotto si ristampa
> * [script.fn_check_lotto_annullabile](/dbzero/script/funzioni/fn_check_lotto_annullabile), [script.fn_check_lotto_riportabile_a_draft](/dbzero/script/funzioni/fn_check_lotto_riportabile_a_draft) — i motivi che spengono annullo e ritorno in bozza
> * [script.fn_check_lotto_dichiarabile_inviato](/dbzero/script/funzioni/fn_check_lotto_dichiarabile_inviato) — i motivi che spengono «dichiara inviate»
> * [vendite.fn_dichiara_lotto_inviato](/dbzero/vendite/funzioni/fn_dichiara_lotto_inviato) — il verbo di «dichiara inviate», che legge la stessa check
> * [script.fn_check_azione_processo](/dbzero/script/funzioni/fn_check_azione_processo) — chi ha l'azione `dichiara_fatture_inviate`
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

### I motivi, dal significato della destinazione

* Verso lo stato d'annullo (`is_abortito`) valgono i motivi di `script.fn_check_lotto_annullabile`.
* Verso lo stato iniziale (`iniziale`) valgono quelli di `script.fn_check_lotto_riportabile_a_draft`.
* Le altre sono accese, senza motivi.

Sono le stesse check che le funzioni d'annullo e di ritorno in bozza usano per rifiutare.

---

### La ristampa non è un passaggio

La ristampa non nasce dalla matrice: stampare è leggere, non cambia lo stato. Si aggiunge in coda alle azioni, accesa e con conferma, quando le fatture del lotto sono numerate, cioè negli stati di `script.fn_lotto_ristampabile`: il lotto definitivo e quello inviato. Sul lotto annullato non compare.

---

### «Dichiara inviate» non è un passaggio

Nemmeno «dichiara inviate» (chiave `dichiara_inviate`) nasce dalla matrice: dichiara inviate le fatture del lotto e non
ne cambia lo stato. Si aggiunge in coda, con conferma.

* **Il permesso nasconde.** Compare solo a chi ha l'azione di processo `dichiara_fatture_inviate`; per gli altri la
  sua check non si calcola nemmeno.
* **Lo stato spegne, col motivo.** È accesa quando `script.fn_check_lotto_dichiarabile_inviato` non ha motivi. Altrimenti
  è spenta e `reasons` porta il motivo: quello di una fattura del lotto ferma per una ragione diversa da «già inviata»
  (senza numero, in correzione, scartata, invio in corso), con la chiave e i valori della fattura, oppure «niente da
  dichiarare» per il lotto vuoto o già tutto inviato.

È la stessa check con cui il verbo `vendite.fn_dichiara_lotto_inviato` rifiuta. Il suo costo cresce con le fatture del
lotto, perché chiede il giudizio fattura per fattura.

---

### Che cosa dice, oltre alle azioni

* `can_change_state` — vero se almeno un passaggio di stato è **acceso**; la ristampa e «dichiara inviate» non contano.
* `stato_codice` — il codice interno dello stato corrente.
* `tipo_lotto` — il tipo del lotto.

Restituisce `NULL` se il lotto non si legge.

---

### ⛔ Che cosa non espone: l'avanzamento degli step

L'avanzamento e il rilancio degli step del lotto non sono qui. Il loro verdetto (criticità attive, esistenza dello step successivo, avanzare contro rilanciare lo stesso step) vive per intero nel backend: ricostruirlo qui ne farebbe una seconda copia. Finché quella regola sta nel backend, il database non finge di possederla.

---

### ⚠️ Che cosa oggi non copre

* `can_change_state` conta le sole azioni accese, mentre la regola delle capability chiede di contare anche quelle spente, perché la barra compaia col pulsante grigio e il suo motivo; le capability dell'ordine, della bolla, del contratto, dell'offerta e del reso contano anche quelle spente.
* Le azioni non portano `reason` e `reason_key`, il primo motivo, che le altre capability di vendita (tranne la commessa) emettono accanto a `reasons`.

---

### Test

* `db/pgtap/vendite/test-available-actions-lotto-v1.sql` — il pulsante e la funzione dicono la stessa cosa: l'annullo e il ritorno in bozza spenti col motivo dove la funzione rifiuta; la ristampa sul lotto inviato e non sull'annullato.
* `db/pgtap/vendite/test-fattura-lotto-al-modello-v1.sql` — il lotto sul modello del documento: la matrice, il permesso sul passaggio, la capability.
* `db/pgtap/vendite/test-dichiara-lotto-inviato-v1.sql` — «dichiara inviate»: nascosta senza il permesso, accesa o spenta con lo stesso motivo che solleva il verbo.

---

### Note di migrazione

* 2026-08-04 — nasce: fino ad allora il pulsante «Annulla lotto» era visibile anche dove la funzione d'annullo rifiuta, e la precondizione era ricopiata nel frontend.
* 2026-09-27, 2026-09-28 — le azioni non portano più icona e colore: li sceglie il frontend dalla chiave.
* 2026-10-27 — i passaggi permessi arrivano da `script.fn_doc_azioni_permesse`, col permesso sul passaggio.
* 2026-12-26 — la ristampa anche sul lotto inviato; i motivi dal significato della destinazione, non dal nome dell'azione.
* 2027-01-02 — l'azione «dichiara inviate», col permesso e coi motivi della sua check.

---

{% include-markdown "signature-core.md" %}
