## 📘 Documentazione Concettuale – Funzione `script.fn_storia_datata_chiusura`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — il legame di distinta, una storia datata
> * [catalogo.articoli_uom_operativa](/dbzero/catalogo/tabelle/articoli_uom_operativa) — la mappatura delle unità, un'altra
> * [catalogo.unita_misura_conversioni](/dbzero/catalogo/tabelle/unita_misura_conversioni) — la conversione generale, la terza
>
> Approfondimento funzioni:
>
> * [catalogo.trgfn_articoli_componenti_guard_legame_chiuso](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_guard_legame_chiuso) — il legame già finito, che la legge
> * [catalogo.trgfn_articoli_componenti_guard_chiusura](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_guard_chiusura) — la chiusura del legame, che la legge
> * [catalogo.trgfn_uom_guard_chiusura](/dbzero/catalogo/funzioni/trgfn_uom_guard_chiusura) — la chiusura delle conversioni, che la legge
> * [catalogo.fn_uom_conversione_capability](/dbzero/catalogo/funzioni/fn_uom_conversione_capability) — la capability delle conversioni, che la legge
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — il giorno che chi chiama le passa
>
> Approfondimento viste:
>
> * [catalogo.vw_articoli_componenti_dettaglio](/dbzero/catalogo/views/vw_articoli_componenti_dettaglio) — la capability della distinta, che la legge
>
> Guide:
>
> * [La distinta dei kit](/guide/distinta-dei-kit#4-la-distinta-e-una-storia) — chiudi e nuova versione

---

### 🎯 Scopo Principale

È **la regola della chiusura** di una riga che vale per i suoi giorni (un legame di distinta, una conversione di
unità), in una sede sola. Una riga così non si corregge: si chiude spostando la fine (`valido_al`), e se ne apre
un'altra. Dalle date della riga e dal giorno rende tre cose:

| Colonna | Che cosa dice |
| --- | --- |
| `chiudibile` | se la fine si può ancora cambiare: no quando la fine è già passata (prima del giorno) |
| `data_min_chiusura` | la prima fine ammessa: ieri, o l'inizio della riga se viene dopo; vuota se non si chiude |
| `data_default_chiusura` | la fine da proporre: oggi, o l'inizio della riga se viene dopo; vuota se non si chiude |

Una fine prima di ieri toglierebbe alla riga giorni in cui era in vigore, e i documenti di quei giorni la rileggono.
Chiudere a ieri lascia la storia com'era, e permette a una riga nuova di valere già da oggi, perché il periodo
comprende i due estremi. Una riga senza inizio vale «da sempre», e si chiude da ieri.

---

### ⭐ Chi la legge

La regola era scritta tre volte, e una copia divergeva: la vista di dettaglio della distinta diceva chiudibile solo un
legame senza fine, e il form rifiutava una fine futura che il guard accettava. Ora la leggono tutti:

* i **guard** che rifiutano: il legame già finito (`a03`), la chiusura del legame e quella delle conversioni
  (`a10`);
* le **capability** che il form legge: la vista di dettaglio della distinta e
  `catalogo.fn_uom_conversione_capability`, che pubblicano ciò che il guard ammette.

La **cancellazione** resta per tabella: un legame di distinta non si cancella mai, una conversione finché non è in
vigore.

---

### Come è fatta

`LANGUAGE sql IMMUTABLE`, nessuna tabella: il giorno lo passa chi chiama, ed è il giorno operativo
(`script.fn_data_operativa`). La regola non legge l'orologio, e per le stesse date e lo stesso giorno dice sempre la
stessa cosa. Una fine prima dell'inizio non la giudica: è la regola del periodo
(`script.trgfn_guard_date_validita`).

---

### Test

* `db/pgtap/script/test-fn-storia-datata-chiusura-v1.sql` — i casi della regola su un giorno fisso; i lettori la
  chiamano (le dipendenze della capability e della vista, il corpo dei tre guard).
* `db/pgtap/catalogo/test-vw-articoli-componenti-dettaglio-capabilities-v1.sql` — la vista della distinta, anche su
  un legame con la fine futura.
* `db/pgtap/catalogo/test-uom-conversione-capability-v1.sql` — la capability delle conversioni e il guard rispondono
  allo stesso modo.

---

### Note di migrazione

* 2026-12-08 — nasce (brief-db-immutabilita-parla-per-prima, giro 4b): la regola, scritta nel guard della
  distinta, nella capability delle conversioni e nella vista della distinta, passa in una sede sola.

---

{% include-markdown "signature-core.md" %}
