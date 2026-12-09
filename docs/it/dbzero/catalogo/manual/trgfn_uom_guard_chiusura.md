## 📘 Documentazione Concettuale – Funzione `catalogo.trgfn_uom_guard_chiusura`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli_uom_operativa](/dbzero/catalogo/tabelle/articoli_uom_operativa) — la mappatura, una delle due tabelle
> * [catalogo.unita_misura_conversioni](/dbzero/catalogo/tabelle/unita_misura_conversioni) — la conversione generale, l'altra
>
> Approfondimento funzioni:
>
> * [script.fn_storia_datata_chiusura](/dbzero/script/funzioni/fn_storia_datata_chiusura) — la regola della chiusura, la stessa della distinta
> * [catalogo.trgfn_uom_guard_storia](/dbzero/catalogo/funzioni/trgfn_uom_guard_storia) — ciò che non si tocca mai: parla prima, in `a03`
> * [catalogo.trgfn_articoli_componenti_guard_chiusura](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_guard_chiusura) — la stessa chiusura, sulla distinta
> * [catalogo.fn_uom_conversione_nome](/dbzero/catalogo/funzioni/fn_uom_conversione_nome) — il nome della conversione nel messaggio

---

### 🎯 Scopo Principale

La fine nuova di una conversione ancora aperta (la mappatura di un articolo o una conversione generale) **non toglie
giorni già passati**: è vuota, oppure da ieri in avanti, e mai prima dell'inizio. Chiudere a ieri lascia la storia
com'era e permette alla riga nuova di valere da oggi.

---

### Quando parla

* **Montaggio**: una funzione sola sulle due tabelle, BEFORE UPDATE OF `valido_al`:
  `trg_articoli_uom_operativa_a10_guard_chiusura_upd` (con `WHEN (NOT OLD.is_base)`: la riga base non ha date da
  chiudere) e `trg_unita_misura_conversioni_a10_guard_chiusura_upd`.
* **Fase `a10`**: giudica il valore scritto. Che la conversione non sia già finita lo ha detto prima
  `catalogo.trgfn_uom_guard_storia` (`a03`, `E_UOM_STORIA_CHIUSA`), che il periodo sia in ordine lo dice la regola
  del periodo (`script.trgfn_guard_date_validita`): una fine prima dell'inizio qui non si giudica.
* **La data minima** viene da `script.fn_storia_datata_chiusura`, sulle date di prima e sul giorno aziendale: la
  stessa che la capability delle viste di dettaglio pubblica (`catalogo.fn_uom_conversione_capability`), quindi il
  form propone la data che il guard ammette.

---

### Codici errore

* `E_UOM_STORIA_CHIUSURA_RETROATTIVA` — campo `valido_al`: il messaggio dice la conversione e la prima data ammessa;
  sulla mappatura il bersaglio è l'articolo.

---

### Test

* `db/pgtap/catalogo/test-uom-storia-v1.sql` — la chiusura prima di ieri è rifiutata, quella a ieri passa; i
  montaggi per funzione, con la riga base fuori.
* `db/pgtap/catalogo/test-uom-conversione-capability-v1.sql` — il guard e la capability rispondono allo stesso modo.
* `db/pgtap/script/test-fn-storia-datata-chiusura-v1.sql` — la regola condivisa, e il guard che la chiama.

---

### Note di migrazione

* 2026-12-08 — nasce dalla divisione per fase di `catalogo.trgfn_uom_guard_storia` (brief-db-immutabilita-parla-per-prima,
  giro 4b): la chiusura retroattiva, un giudizio di valore, esce dalla `a03` e legge la regola condivisa con la
  distinta.

---

{% include-markdown "signature-core.md" %}
