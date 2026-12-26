## 📘 Documentazione Concettuale – Funzione `script.fn_check_esclusione_articolo_documento`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_righe_componenti](/dbzero/vendite/tabelle/listini_righe_componenti) — i componenti dei kit del listino
>
> Approfondimento funzioni:
>
> * [script.fn_check_articolo_riga](/dbzero/script/funzioni/fn_check_articolo_riga) — la check per tipo di riga, che la compone come primo motivo dell'ESCLUSIONE
> * [script.trgfn_righe_guard_articolo_ammesso](/dbzero/script/funzioni/trgfn_righe_guard_articolo_ammesso) — il guard delle righe, che ne solleva il primo motivo
> * [vendite.fn_documento_righe_preview](/dbzero/vendite/funzioni/fn_documento_righe_preview) — la lista delle righe, che spegne «Escludi»
> * [vendite.fn_documento_listino_operativo](/dbzero/vendite/funzioni/fn_documento_listino_operativo) — la versione del listino che vale per il documento
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — le eccezioni al listino
> * [Distinta dei kit](/guide/distinta-dei-kit) — il kit si vende come unità

---

### 🎯 Scopo Principale

I motivi per cui un articolo non si può escludere da un contratto o da un'offerta commerciale:
`[]` se si può, altrimenti l'elenco ordinato dei motivi.

Il documento si sceglie col primo argomento, il codice del tipo di documento (`CONTRATTO` oppure
`OFFERTA_COMMERCIALE`). Vale per i due documenti perché l'offerta passa le sue righe al contratto
così come sono: la regola deve essere la stessa ai due capi.

---

### Un componente di un kit non si esclude: si esclude il kit

| # | `reason` | Codice | Quando |
| --- | --- | --- | --- |
| 1 | `FIGLIO_DI_BUNDLE` | `E_CONTRATTO_ESCLUSIONE_FIGLIO_BUNDLE_VIETATA` | l'articolo è componente di un kit nella versione del listino che vale per il documento |

Il kit si vende come unità: togliere un suo componente cambierebbe il kit senza cambiarne il
prezzo. La `reason_key` è `vendite.contratti.escludi_blocco.figlio_di_bundle`, la stessa per
l'offerta; i `valori` portano l'articolo, il `dettaglio` documento, articolo, listino e versione.

---

### Quale versione del listino, e a che data

La versione la dice
[vendite.fn_documento_listino_operativo](/dbzero/vendite/funzioni/fn_documento_listino_operativo):
la versione fissata sul documento, altrimenti quella in vigore. Senza una versione (nessun
listino, documento che non c'è o che chi chiama non vede) non c'è un kit da cui escludere, e la
risposta è `[]`: chi scrive passa comunque da policy e FK.

Il legame del componente si legge alla **data operativa**, oppure al primo giorno della versione se
la versione deve ancora cominciare: è come la versione espansa mostra i kit
([vendite.fn_espandi_listino_versione](/dbzero/vendite/funzioni/fn_espandi_listino_versione)).

---

### Prende i valori, non una riga

La check riceve documento e articolo, non l'id di una riga: una riga «dal listino» non esiste fra
le eccezioni finché non la si esclude. Così la stessa domanda serve alla lista, prima del clic, e
al guard, quando la riga nasce. `STABLE`, `SECURITY INVOKER`, nessuna scrittura.

---

### Test

* `db/pgtap/vendite/test-guard-esclusione-figlio-bundle-v1.sql` — il rifiuto dal guard.
* `db/pgtap/vendite/test-contratto-righe-lista-v1.sql` — «Escludi» spento nella lista.
* `db/pgtap/vendite/test-righe-esclusione-solo-non-si-vende-v1.sql` — l'esclusione sull'offerta.
* `db/pgtap/vendite/test-grammatica-eccezioni-codice-sorgente-v1.sql` — il codice del documento.
* `db/pgtap/vendite/test-listino-versione-in-vigore-v1.sql` — la versione che vale.

---

### Note di migrazione

* 2026-10-04 — prende il posto di `script.fn_check_esclusione_articolo_contratto`, che valeva per
  il solo contratto, ritirata nello stesso giro.
* 2026-10-13 — il guard dedicato all'esclusione del componente si ritira: la regola arriva al guard
  attraverso `script.fn_check_articolo_riga`.

---

{% include-markdown "signature-core.md" %}
