## 📘 Documentazione Concettuale – Vista `vendite.vw_ddt_righe_dettaglio`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — le righe
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro delle azioni di riga
>
> Approfondimento viste:
>
> * [vendite.vw_ordini_righe_dettaglio](/dbzero/vendite/views/vw_ordini_righe_dettaglio) — la gemella dell'ordine
> * [vendite.vw_preventivi_righe_dettaglio](/dbzero/vendite/views/vw_preventivi_righe_dettaglio) — la gemella del preventivo
> * [vendite.vw_resi_righe_dettaglio](/dbzero/vendite/views/vw_resi_righe_dettaglio) — la gemella del reso
>
> Approfondimento funzioni:
>
> * [script.fn_imponibile_riga](/dbzero/script/funzioni/fn_imponibile_riga) — l'importo di riga
> * [vendite.fn_ddt_riga_evasa](/dbzero/vendite/funzioni/fn_ddt_riga_evasa) — se la riga evade un ordine o un reso
> * [script.fn_check_ddt_riga_correggi_qta_evasa](/dbzero/script/funzioni/fn_check_ddt_riga_correggi_qta_evasa) — perché la quantità non si corregge
> * [script.fn_riga_sezione_documento](/dbzero/script/funzioni/fn_riga_sezione_documento) — articoli prima, oneri dopo
> * [script.fn_check_documento_riga_scambiabile](/dbzero/script/funzioni/fn_check_documento_riga_scambiabile) — perché una freccia è spenta
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — le righe viste dall'operatore
> * [Le righe del documento](/guide/righe-del-documento) — posizione e sezioni

---

### 🎯 Scopo Principale

Le righe di una bolla come si mostrano: articolo, unità di misura, IVA, importo, e che cosa si può fare su ciascuna.

È la sorgente della lista configurabile `vendite.ddt_righe` e del dettaglio. Sta nel database perché lista e dettaglio leggano le stesse colonne e lo stesso importo.

---

### ⭐ La riga senza prezzo non vale zero

Una riga di solo trasporto non ha importo: le due colonne dell'importo sono **vuote**, mai zero. Uno zero direbbe che la riga vale zero, ed è un'altra cosa.

`importo_riga` è arrotondato, da mostrare; `imponibile_riga_full` è pieno, per chi somma.

---

### Gli oneri, e l'ordine del documento

* `e_onere` dice che la riga è un addebito e non merce. Guarda la natura **scritta sulla riga**, non quella che l'articolo ha oggi.
* `causale_onere_id` è la causale dell'onere; vuota sulla merce.
* `sezione_documento` mette la riga fra gli articoli (1) o fra gli oneri (2), secondo l'articolo.

L'ordine della bolla, a video e in stampa, è **la sezione e poi il numero di riga**: gli oneri dopo gli articoli, come in fattura.

---

### Perché un'azione è spenta

Ogni colonna porta un motivo; vuota, l'azione è ammessa. I motivi vengono dalle stesse funzioni che i verbi interrogano, quindi il pulsante spento e l'errore dicono la stessa cosa.

| Colonna | L'azione | I motivi |
| --- | --- | --- |
| `correggi_qta_evasa_blocco` | correggere la quantità evasa | la bolla non è in bozza, la riga è un onere, è a mano, la bolla non ha un'origine, ci sono più legami |
| `sale_blocco_reason` | spostare la riga in su | è la prima della sua sezione |
| `scende_blocco_reason` | spostare la riga in giù | è l'ultima della sua sezione |

Le frecce cercano la riga vicina fra tutte, attive e no, e i buchi nella numerazione non contano. Che la bolla debba essere in bozza non è un motivo delle frecce: lo dice la bolla.

`evasa` dice se la riga consegna un ordine o un reso, e quindi è ferma. Un onere copiato dall'ordine è evaso come gli altri.

---

### Che cosa lascia a chi legge

* **Il filtro.** Ci sono tutte le righe, anche le non attive.
* **L'ordinamento.** La vista non ne ha uno: lo chiede chi legge.

Non ci sono date di consegna: la bolla **è** la consegna. Gira con i permessi di chi interroga.

---

### Test

* `db/pgtap/vendite/test-vw-righe-dettaglio-sorgente-lista-v1.sql` — le colonne, i permessi di chi legge, nessun ordinamento nel corpo.
* `db/pgtap/vendite/test-bolla-onere-partita-reso-v1.sql` — l'onere.
* `db/pgtap/vendite/test-ddt-righe-evase-dall-ordine-v1.sql` — la riga evasa e i motivi della correzione.

---

### Note di migrazione

* 2026-09-28 — nasce: prima le righe erano due interrogazioni del backend, con colonne diverse (brief-db-liste-righe-documento).
* 2026-11-03 — arrivano le colonne dell'onere (brief-db-addebito-trasporto-ordine).
* 2026-12-09 — la sezione si legge dall'articolo e non più dalla natura, che metteva fra gli oneri anche un servizio; arrivano le frecce.

---

{% include-markdown "signature-core.md" %}
