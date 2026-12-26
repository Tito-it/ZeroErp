## 📘 Documentazione Concettuale – Funzione `script.fn_check_listino_cambiabile`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — le righe del contratto
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — le righe dell'offerta
>
> Approfondimento funzioni:
>
> * [script.trgfn_doc_guard_listino_con_righe](/dbzero/script/funzioni/trgfn_doc_guard_listino_con_righe) — il guard che la chiama e solleva il primo motivo
> * [script.fn_check_listino_documento](/dbzero/script/funzioni/fn_check_listino_documento) — l'altra regola sul listino: utility ed emittente
> * [script.fn_get_stato_testata_documento](/dbzero/script/funzioni/fn_get_stato_testata_documento) — dà l'etichetta del documento per la frase
>
> Guide:
>
> * [Gestione dei listini](/guide/gestione-listini) — listini, versioni ed eccezioni
> * [Gestione dei contratti](/guide/gestione-contratti) — le righe del contratto come eccezioni al listino

---

### 🎯 Scopo Principale

Dice perché il listino di un contratto o di un'offerta commerciale non può passare da un valore a un altro; se può,
risponde con un elenco vuoto.

Non solleva errori di dominio: la chiama il guard sulle due testate quando il listino cambia, e il guard rifiuta col
primo motivo. Fuori bozza il listino è già fermo per il blocco della testata: queste regole contano in bozza.

---

### Le righe sono state scelte contro il listino di prima

| Ordine | Motivo | Quando | Codice |
| --- | --- | --- | --- |
| 1 | `LISTINO_CON_RIGHE` | si mette o si sostituisce il listino, e il documento ha righe attive | `E_DOC_LISTINO_CAMBIO_CON_RIGHE` |
| 2 | `LISTINO_RIMOZIONE_CON_ECCEZIONI` | si toglie il listino, e restano righe attive che dipendono da lui | `E_DOC_LISTINO_RIMOZIONE_CON_ECCEZIONI` |

Un listino invariato non produce motivi, e nemmeno un documento senza righe attive. I due motivi non convivono: il
primo riguarda un listino che arriva, il secondo un listino che se ne va.

---

### ⭐ Alla rimozione trattiene ogni eccezione tranne l'aggiunta

Le righe del documento sono eccezioni al listino, di quattro tipi. Tre dipendono dal listino e senza di lui non
vogliono dire niente:

* l'**override**, che cambia il prezzo di un articolo del listino;
* l'**esclusione**, che toglie un articolo del listino;
* l'**adesione**, che accetta un articolo del listino al suo prezzo.

L'**aggiunta** porta un articolo fuori listino col proprio prezzo, vale anche senza listino e non ferma la rimozione.

---

### Il documento è un selettore

Il primo parametro dice quale testata: `CONTRATTO` oppure `OFFERTA_COMMERCIALE`, i codici delle sorgenti. Le righe si
leggono dalla tabella delle righe di quella testata. Un altro valore è un errore del chiamante, non del dato.

Ogni motivo porta il codice, il motivo, un **dettaglio** col campo da accendere (`listino_id`), il documento, i due
listini e il conteggio, e i **valori** della frase: l'etichetta del documento e quante righe o eccezioni lo trattengono.
La **reason_key** è `vendite.documenti.listino_reason.con_righe` per il primo motivo e
`vendite.documenti.listino_reason.rimozione_con_eccezioni` per il secondo.

---

### Codici errore

* `E_DOC_TIPO_NON_GESTITO` — il documento indicato non è né un contratto né un'offerta commerciale.
* `E_DOC_LISTINO_CAMBIO_CON_RIGHE`, `E_DOC_LISTINO_RIMOZIONE_CON_ECCEZIONI` — non li solleva: sono i codici che porta nei
  motivi, e che il guard solleva.

---

### Test

* `test-testata-dopo-emissione-rdb-v1.sql` — su un contratto in bozza con righe un altro listino è rifiutato, e con
  un'esclusione togliere il listino è rifiutato; i due motivi portano la loro reason_key.
* `test-righe-adesione-v1.sql` — anche l'adesione ferma la rimozione del listino.
* `test-rubinetto-primo-motivo-v1.sql` — il guard solleva il primo motivo.

---

### Note di migrazione

* 2026-10-11 — nasce portando nel database due regole che vivevano solo nel backend del contratto, ed estendendole
  all'offerta, che ha le stesse righe.
* 2026-10-19 — il selettore passa ai codici delle sorgenti: l'offerta si chiama `OFFERTA_COMMERCIALE`.
* 2026-12-21 — i due motivi portano la reason_key.

---

{% include-markdown "signature-core.md" %}
