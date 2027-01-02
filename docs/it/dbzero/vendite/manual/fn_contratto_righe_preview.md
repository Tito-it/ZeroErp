## 📘 Documentazione Concettuale – Funzione `vendite.fn_contratto_righe_preview`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — le eccezioni del contratto
> * [vendite.contratti_righe_componenti](/dbzero/vendite/tabelle/contratti_righe_componenti) — i componenti dei kit aggiunti
> * [vendite.listini_righe_componenti](/dbzero/vendite/tabelle/listini_righe_componenti) — i componenti dei kit del listino
>
> Approfondimento funzioni:
>
> * [vendite.fn_documento_righe_preview](/dbzero/vendite/funzioni/fn_documento_righe_preview) — il corpo comune con l'offerta
> * [vendite.fn_offerta_righe_preview](/dbzero/vendite/funzioni/fn_offerta_righe_preview) — la gemella dell'offerta
> * [vendite.fn_documento_listino_operativo](/dbzero/vendite/funzioni/fn_documento_listino_operativo) — la versione di listino che si mostra
> * [vendite.fn_espandi_listino_versione](/dbzero/vendite/funzioni/fn_espandi_listino_versione) — le righe di quella versione
> * [script.fn_check_esclusione_articolo_documento](/dbzero/script/funzioni/fn_check_esclusione_articolo_documento) — quando «Escludi» è spento
> * [vendite.fn_prezzo_listino_a_periodicita](/dbzero/vendite/funzioni/fn_prezzo_listino_a_periodicita) — il prezzo alla periodicità dell'adesione
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — le eccezioni del contratto

---

### 🎯 Scopo Principale

Le righe di un contratto come le vede l'operatore: tutti gli articoli del listino con sopra le eccezioni del contratto, poi le aggiunte fuori listino, ciascuna col prezzo effettivo e con ciò che ci si può fare.

È la sorgente della lista delle righe del contratto. Il corpo è comune con l'offerta, in `vendite.fn_documento_righe_preview`: questa funzione è solo l'ingresso per il contratto, e le regole qui sotto valgono per tutti e due.

---

### Quale listino si vede

La versione fissata, se il contratto ne porta una; altrimenti quella in vigore oggi, o all'inizio del contratto se deve ancora cominciare. Un contratto attivo che segue il listino mostra quindi i prezzi **di oggi**: solo quello a prezzi bloccati mostra
sempre gli stessi.

Un contratto senza listino ha solo le aggiunte. Un contratto che non c'è, o che chi chiama non vede, dà un elenco vuoto.

---

### Da dove viene ogni riga, e che cosa ci si può fare

| Origine | Prezzo mostrato | Verbi |
| --- | --- | --- |
| `DA_LISTINO` | quello del listino, con la variazione globale | `SOVRASCRIVI_PREZZO`, `ESCLUDI`, `ADERISCI` |
| `OVERRIDE` | quello della riga | `MODIFICA`, `RIPRISTINA_LISTINO` |
| `ESCLUSIONE` | nessuno | `RIPRISTINA_ARTICOLO` |
| `ADESIONE` | quello del listino, alla periodicità della riga: lo stesso che si addebita | `MODIFICA`, `RIMUOVI_ADESIONE` |
| `AGGIUNTA` | quello della riga | `MODIFICA`, `RIMUOVI` |

⭐ **I verbi li dice il database**: il drawer li mostra e non li deduce. Un'esclusione **non si modifica**, si crea e si toglie: un form di modifica su un articolo che non si vende finirebbe per scriverci dati che nessuno ha scelto. Quando «Escludi»
è spento, la riga porta anche il motivo, lo stesso con cui il salvataggio lo rifiuterebbe.

Il blocco «fuori bozza» non è qui: riguarda il documento, non la riga.

---

### I kit

Un kit del listino costa la somma dei suoi componenti, senza la variazione globale, e li porta con sé. Se il contratto ne forza il prezzo cambia il prezzo mostrato, non l'elenco: i componenti in vista restano quelli del listino.

Un kit aggiunto fuori listino mostra i componenti scritti sulla riga, accesi, ciascuno nella sua unità di misura.

---

### L'unità di misura è quella della riga

Un'aggiunta esce nell'unità in cui è quotata, perché quantità e prezzo si leggono insieme a quella. Se la riga non ne ha una, e succede quando non ha una quantità, vale quella di base dell'articolo.

---

### Le colonne vuote sulle righe del listino

Quantità, erogazione, fonte, ordine e unità operativa esistono solo se c'è un'eccezione: su una riga che viene dal solo listino sono vuote, e vuol dire «come dice il listino». Fa eccezione la **periodicità**: lì c'è quella del listino, perché è la proposta di
chi aderisce.

Ordine e unità operativa servono al form di modifica, che li rimanda al salvataggio: senza, ogni modifica li cancellerebbe.

---

### La chiave della riga

Ogni riga ha una chiave stabile per la lista: articolo e unità per le righe del listino, l'id per le aggiunte. Le due specie non si confondono, e nessun articolo compare due volte: un'aggiunta è per definizione fuori listino, e lo controlla il salvataggio.

---

### Test

* `db/pgtap/vendite/test-contratto-righe-lista-v1.sql` — le righe, le chiavi e i verbi.
* `db/pgtap/vendite/test-contratto-righe-lista-uom-riga-v1.sql` — l'unità di misura della riga.
* `db/pgtap/vendite/test-contratto-esclusione-non-modificabile-v1.sql` — l'esclusione.
* `db/pgtap/vendite/test-canoni-sconto-e-periodicita-v1.sql` — l'anteprima dice i prezzi che si addebitano.
* `db/pgtap/vendite/test-contratto-segue-listino-v1.sql` — il contratto che deve ancora cominciare.

---

### Note di migrazione

* 2026-06-04 — l'espansione del listino diventa un pezzo comune con l'offerta.
* 2026-09-28 — diventa la sorgente della lista configurabile, con chiave e verbi (brief-db-liste-righe-documento).
* 2026-10-04 — il corpo passa alla funzione comune con l'offerta (brief-db-righe-esclusione-solo-non-si-vende).
* 2026-10-29 — arriva l'adesione, e poi periodicità e generazione del canone (brief-db-contratto-righe-periodiche-in-commessa).

---

{% include-markdown "signature-core.md" %}
