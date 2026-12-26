## 📘 Documentazione Concettuale – Trigger function `script.trgfn_righe_guard_quantita_per_fonte`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — una delle due tabelle su cui è montato
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — l'altra
>
> Approfondimento funzioni:
>
> * [script.fn_fonte_porta_quantita](/dbzero/script/funzioni/fn_fonte_porta_quantita) — quali fonti portano la quantità sulla riga
> * [script.trgfn_qta_from_operativa](/dbzero/script/funzioni/trgfn_qta_from_operativa) — gira dopo: con una fonte a valle porta la quantità base a vuoto
> * [script.trgfn_righe_guard_erogazione_perimetro](/dbzero/script/funzioni/trgfn_righe_guard_erogazione_perimetro) — gira prima: una fonte fuori perimetro la rifiuta lui
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — la quantità la porta la fonte
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — la stessa regola sulle eccezioni

---

### 🎯 Scopo Principale

Rifiuta una riga di contratto o di offerta che porta una quantità operativa con una fonte che non la porta. Con una fonte a valle la quantità arriva periodo per periodo, e la riga non ne dichiara una.

La fonte dice da dove arriva la quantità che si fattura: con la fonte fissa è quella della
riga, con ogni altra (letture, timesheet, inserimento manuale a ogni periodo) arriva a valle.
L'elenco delle fonti che portano la quantità sta in un posto solo,
[`fn_fonte_porta_quantita`](/dbzero/script/funzioni/fn_fonte_porta_quantita).

---

### Rifiuta solo ciò che l'operatore scrive

Il guard guarda la **quantità operativa**, l'unico dato che l'operatore scrive. La quantità base
è calcolata: con una fonte a valle la porta a vuoto
[`trgfn_qta_from_operativa`](/dbzero/script/funzioni/trgfn_qta_from_operativa), che gira dopo.
Una riga che arriva con la sola quantità base e una fonte a valle si salva, e la quantità base
si svuota.

* **Fonte vuota**: non giudica. La riga senza fonte la giudicano il guard dell'erogazione e i
  vincoli di tabella.
* **L'esclusione**: non passa di qui, non porta dati di vendita.

---

### Scatta su ogni aggiornamento

Il montaggio non elenca colonne sull'aggiornamento: la fonte la può cambiare un altro trigger
prima di lui (il cambio d'erogazione riallinea la fonte a quella che l'articolo ammette), e una
quantità rimasta da prima va rifiutata anche quando l'operatore ha toccato solo l'erogazione.
Per passare da una fonte fissa a una a valle si manda la quantità operativa vuota insieme alla
fonte nuova.

Il nome lo mette dopo il guard del perimetro: a una fonte che l'articolo non ammette parla
prima il perimetro.

---

### La rete

I vincoli `chk_contrighe_quantita_per_fonte` e `chk_offerte_eccezioni_quantita_per_fonte`
dicono la stessa regola sulle due tabelle, e restano la rete per le strade che il trigger non
percorre. Gli obblighi dell'erogazione e della periodicità hanno guard fatti allo stesso modo,
ognuno col suo predicato, il suo codice e il suo campo.

---

### Codici errore

* `E_RIGA_QUANTITA_CON_FONTE_A_VALLE` — quantità operativa con una fonte che non la porta. Dato
  errato, campo `qta_operativa`; il contesto porta la fonte, la riga, il documento padre e
  l'articolo.

---

### Test

* `db/pgtap/vendite/test-righe-quantita-per-fonte-v1.sql` — la quantità operativa rifiutata con
  una fonte a valle, la sola quantità base ammessa e svuotata, l'aggiornamento che cambia
  l'erogazione e lascia la quantità, il perimetro che parla prima, i vincoli che dicono le stesse
  fonti di `fn_fonte_porta_quantita`, il montaggio sulle due tabelle.

---

### Note di migrazione

* 2026-10-07 — nasce.
* 2026-10-08 — rifiuta solo la quantità operativa: la quantità base la svuota il calcolo.
* 2026-10-21 — ritirata la fonte derivata dai componenti.

---

{% include-markdown "signature-core.md" %}
