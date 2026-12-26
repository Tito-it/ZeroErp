## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_documento_progressivo`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il tipo del documento
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — le famiglie numerate su un registro
>
> Approfondimento viste e funzioni:
>
> * [vendite.vw_dash_competenza_gruppi](/dbzero/vendite/views/vw_dash_competenza_gruppi) — i gruppi fatturabili, ordinati per riferimento
> * [vendite.fn_list_commessa_attivita](/dbzero/vendite/funzioni/fn_list_commessa_attivita) — le righe di una commessa, ordinate per origine
> * [vendite.fn_get_gruppo_fatturabile_riferimento](/dbzero/vendite/funzioni/fn_get_gruppo_fatturabile_riferimento) — il riferimento di un gruppo, per le segnalazioni di un lotto
> * [script.fn_sorgente_documento](/dbzero/script/funzioni/fn_sorgente_documento) — il BB che risolve il documento: id, uid, numero, data
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — §4, il progressivo

---

### 🎯 Scopo Principale

Di un documento d'origine dice **ciò che ne dà l'ordine**: anno, serie e progressivo del registro. Serve alle liste che
nominano documenti di tipo diverso nella stessa colonna: il numero scritto si legge, ma ordinato come testo mette
«1000» prima di «999» quando le cifre del registro aumentano.

Riceve il codice della sorgente e l'**id** del documento, cioè quello che il chiamante ha già da
`script.fn_sorgente_documento` o dal ponte delle chiavi in testo.

---

### Quando non dà niente

* **Zero righe**: il tipo non ha un registro (preventivo, offerta, contratto, consumo), il documento non c'è, oppure chi
  chiede non lo vede. ⚠️ Per questo si chiama in `LEFT JOIN LATERAL` o in una sottoquery, mai in `CROSS JOIN`: la riga del
  chiamante sparirebbe.
* **Una riga coi valori vuoti**: il documento c'è, ma il suo numero non l'ha dato il registro.

Chi ordina tratta i due casi allo stesso modo: in fondo.

---

### Le famiglie che copre

Ordine, bolla, reso, commessa e fattura: tutte quelle numerate su un registro che hanno una pagina. La fattura ha il
progressivo nudo nel suo numero. Una famiglia nuova si aggiunge qui con un ramo; se manca, non c'è un errore ma una
colonna vuota, e la ferma il caso 3 del test.

⛔ **Il `LIMIT 1` non si toglie.** Non sceglie niente: il tipo è uno e l'id è la chiave. Dentro una query la funzione si
espande e il suo `ROWS 1` non conta più: senza il limite il planner stima una riga per ramo e cambia il piano a valle.

---

### Test

* `db/pgtap/vendite/test-progressivo-liste-miste-v1.sql` — la copertura delle famiglie (3), i gruppi (9-12), le righe di
  una commessa (13, 14), le segnalazioni di un lotto (16, 17).
* `db/pgtap/vendite/test-srf-una-riga-rows-v1.sql` — `ROWS 1` (6).

---

{% include-markdown "signature-core.md" %}
