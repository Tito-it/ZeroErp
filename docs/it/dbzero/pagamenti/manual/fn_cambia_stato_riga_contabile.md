## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_cambia_stato_riga_contabile`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — `richiede_abbinamento` e `ha_movimento`, che dicono quali stati non si chiedono qui
> * [pagamenti.transizioni_stati_contabile_riga](/dbzero/pagamenti/tabelle/transizioni_stati_contabile_riga) — i passaggi ammessi
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_abbina_riga_contabile](/dbzero/pagamenti/funzioni/fn_abbina_riga_contabile) — la decisione di abbinare
> * [pagamenti.fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna) — chi scrive gli stati col movimento
> * [pagamenti.fn_prendi_riga_contabile](/dbzero/pagamenti/funzioni/fn_prendi_riga_contabile) — la riga bloccata e nel perimetro
> * [script.fn_check_riga_contabile_lavorabile](/dbzero/script/funzioni/fn_check_riga_contabile_lavorabile) — se la riga si lavora
> * [pagamenti.trgfn_vendite_contabili_righe_guard_transizione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_transizione) — il guard che legge la matrice
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il percorso della riga

---

### 🎯 Scopo Principale

Raccoglie le decisioni su una riga che non sono l'abbinamento: **sospendi**, **scarta**,
**riprendi**, **riporta da abbinare**. Riceve la riga, il `codice_interno` dello stato voluto e un
motivo facoltativo; scrive stato e motivo insieme e rende l'id.

---

### Che cosa non si chiede qui

* Uno stato che **pretende l'abbinamento** (`ABBINATA`): vuole una fattura, e ha il suo verbo.
* Uno stato **con movimento** (`POSTATA`, `DA_ATTRIBUIRE`): lo scrive la registrazione.
* Uno stato che il catalogo non ha, o spento.

Sono chiamate non valide. La regola la dicono le bandiere del catalogo, non un elenco di nomi. Se
il passaggio è ammesso lo dice la matrice delle transizioni.

---

### Che cosa succede agli altri dati della riga

* **Il motivo**, se c'è, si scrive in `motivo_sospeso`; se manca, quello di prima resta. Chiedere lo
  stato che la riga ha già cambia il solo motivo.
* **La forzatura cade**: valeva per l'abbinamento da cui si esce.
* **La fattura resta** come proposta, e il cliente si rilegge da lei: così, se la fattura ha
  cambiato cliente, la riga si sospende lo stesso.

Vale anche sotto una distinta validata: è una decisione, non un cambio del contenuto.

---

### 🔐 Chi la esegue

È un verbo: `SECURITY DEFINER` col `search_path` fissato, eseguibile dall'applicazione e non da
`PUBLIC`.

* **Il permesso** è la prima riga: il livello `TUTTO` sull'area `pagamenti`. Sotto il livello, o
  senza utente in sessione, `E_PERMESSO_NEGATO`.
* **Le porte «GUC + proprietario»** (`zeroerp.allow_contabile_riga_delete_override`,
  `zeroerp.maintenance_reset_lotto_draft`) si spengono in entrata.
* **Il perimetro** lo rimette la funzione, perché il proprietario non è filtrato dalla row
  security: la riga si prende con
  [fn_prendi_riga_contabile](/dbzero/pagamenti/funzioni/fn_prendi_riga_contabile),
  che la blocca con la sua distinta e la giudica sul perimetro di chi agisce. Una riga che non
  esiste, una eliminata e una fuori perimetro rispondono allo stesso modo.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha il livello `TUTTO` sull'area `pagamenti`.
* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` — lo stato non si chiede da qui, o non esiste (tecnico).
* `E_RIGA_CONTABILE_NON_TROVATA` — la riga non esiste, è stata eliminata o è fuori dal perimetro.
* Il primo motivo di [fn_check_riga_contabile_lavorabile](/dbzero/script/funzioni/fn_check_riga_contabile_lavorabile):
  `E_RIGA_CONTABILE_DISTINTA_REGISTRATA`, `E_RIGA_CONTABILE_DISTINTA_ANNULLATA`,
  `E_RIGA_CONTABILE_DISTINTA_GENERATA`.
* Dal guard della transizione: `E_RIGA_CONTABILE_TRANSIZIONE_NON_AMMESSA`.

---

### Test

* `db/pgtap/pagamenti/test-righe-contabili-verbi-v1.sql` — i passaggi, il motivo, la
  forzatura che cade, gli stati che non si chiedono da qui.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — eseguibile dall'applicazione, non da
  `PUBLIC`.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, giro 3. Fino ad allora
  l'applicazione scriveva motivo e stato in due aggiornamenti.

---

{% include-markdown "signature-core.md" %}
