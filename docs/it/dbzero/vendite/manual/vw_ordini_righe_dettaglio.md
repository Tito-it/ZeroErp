## 📘 Documentazione Concettuale – Vista `vendite.vw_ordini_righe_dettaglio`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — le righe
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — ciò che è in bolla
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro delle azioni di riga
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi_righe_dettaglio](/dbzero/vendite/views/vw_preventivi_righe_dettaglio) — la gemella del preventivo
> * [vendite.vw_ddt_righe_dettaglio](/dbzero/vendite/views/vw_ddt_righe_dettaglio) — la gemella della bolla
> * [vendite.vw_resi_righe_dettaglio](/dbzero/vendite/views/vw_resi_righe_dettaglio) — la gemella del reso
>
> Approfondimento funzioni:
>
> * [script.fn_imponibile_riga](/dbzero/script/funzioni/fn_imponibile_riga) — l'importo di riga
> * [script.fn_riga_sezione_documento](/dbzero/script/funzioni/fn_riga_sezione_documento) — articoli e oneri
> * [script.fn_check_documento_riga_scambiabile](/dbzero/script/funzioni/fn_check_documento_riga_scambiabile) — perché una freccia è spenta
> * [vendite.fn_documento_riga_scambia](/dbzero/vendite/funzioni/fn_documento_riga_scambia) — il verbo che sposta una riga
> * [script.fn_check_ordine_riga_data_consegna_confermata](/dbzero/script/funzioni/fn_check_ordine_riga_data_consegna_confermata) — perché la data promessa è ferma
> * [vendite.fn_genera_ddt_da_ordine](/dbzero/vendite/funzioni/fn_genera_ddt_da_ordine) — la copia in bolla, che usa lo stesso residuo
>
> Guide:
>
> * [Le righe del documento](/guide/righe-del-documento) — posizione e sezioni

---

### 🎯 Scopo Principale

Le righe di un ordine come le leggono la lista e il dettaglio: con articolo, unità di misura, IVA, importo, quanto è evaso, quanto resta, e che cosa si può fare su ciascuna.

---

### Le regole stanno qui, non in chi legge

L'importo di riga, l'evaso, il residuo, «è un onere»: sono regole di dominio. Chi le ricalcolasse fuori dal database ne farebbe una seconda versione.

* **Importo**: `importo_riga` è arrotondato, per mostrarlo; `imponibile_riga_full` è pieno, per chi somma.
* **Evaso e residuo** escono nell'unità **operativa** della riga, e il residuo non è mai negativo. Un fattore di conversione a zero li lascia vuoti.

---

### ⚠️ Il residuo di questa vista non conta i resi

È l'ordinato meno l'evaso. Una merce tornata con un reso da rispedire **non** lo riapre, mentre riapre quello che decide lo stato dell'ordine e il «da spedire» della situazione merce.

Le due risposte servono a cose diverse. Questo residuo è quello che una bolla generata **dall'ordine** può portare, e la copia in bolla usa lo stesso conto: la finestra e la copia dicono la stessa cosa. La merce resa si rispedisce dal reso, col
suo verbo.

---

### La riga-onere

`e_onere` dice che la riga è un addebito, non merce: lo decide la natura congelata sulla riga. `causale_onere_id` dice quale, e sulla merce è vuota.

Un onere non si evade: evaso e residuo sono vuoti. Al loro posto c'è `onere_in_bolla`, che dice se è **già passato** in una bolla; sulla merce è vuoto. L'onere passa intero, una volta sola, nella prima bolla. Se la riga di bolla si ritira, torna da
passare.

---

### L'ordine del documento

Prima la sezione, poi la posizione: gli articoli, e dopo gli oneri, a video e in stampa. La vista non ordina: lo chiede chi legge.

⚠️ `sezione_documento` e `e_onere` non sono la stessa domanda. La sezione guarda se l'**articolo** è un articolo-onere; `e_onere` guarda la **natura** della riga.

---

### ⭐ I motivi delle azioni

Ogni azione di riga ha la sua colonna del motivo: vuota se l'azione è ammessa. I motivi vengono dalle stesse check che i verbi e i guard sollevano, quindi il pulsante spento e l'errore non possono dire due cose diverse.

| Azione | Motivi |
| --- | --- |
| cambiare la data promessa | `RIGA_ONERE`; `COLONNA_FERMA` (la data è bloccata su ogni riga); `RIGA_FERMA` (una regola la blocca su questa); `STATO_NON_AMMETTE`; `RIGA_SPEDITA` |
| spostare in su | `GIA_IN_CIMA`: è la prima della sua sezione |
| spostare in giù | `GIA_IN_FONDO`: è l'ultima della sua sezione |

La vicina si cerca fra tutte le righe, accese o spente, e i buchi nella numerazione non contano. Che le righe si spostino solo in bozza **non** è un motivo di queste colonne: lo dicono le azioni del documento.

---

### Che cosa si trova, e chi lo vede

* Ci sono **tutte** le righe, anche quelle spente: il filtro lo mette chi legge.
* `is_composito_caso_a` dice che la riga ha componenti accesi, da aprire.
* Gira con i permessi di chi interroga: le righe di un ordine fuori dal perimetro non compaiono.

⚠️ Le colonne nuove vanno in coda: la vista si ridefinisce solo aggiungendo.

---

### Test

* `db/pgtap/vendite/test-vw-righe-dettaglio-sorgente-lista-v1.sql` — la vista come sorgente della lista.
* `db/pgtap/vendite/test-ordine-onere-in-bolla-v1.sql` — l'onere già passato.
* `db/pgtap/vendite/test-data-consegna-confermata-riga-spedita-v1.sql` — i motivi della data promessa.
* `db/pgtap/vendite/test-righe-scambio-vicina-v1.sql` — i motivi delle frecce.
* `db/pgtap/vendite/test-onere-batch-e-sezione-documento-v1.sql` — la sezione.

---

### Note di migrazione

* 2026-09-28 — nasce al posto di due query del backend, già diverse fra loro (brief-db-liste-righe-documento).
* 2026-10-11 — il motivo della data promessa.
* 2026-11-03 — gli oneri, la sezione, «già in bolla» (brief-db-addebito-trasporto-ordine).
* 2026-12-09 — i motivi delle frecce; la sezione viene dall'articolo e non più dalla natura, che metteva fra gli oneri anche un servizio che onere non è.

---

{% include-markdown "signature-core.md" %}
