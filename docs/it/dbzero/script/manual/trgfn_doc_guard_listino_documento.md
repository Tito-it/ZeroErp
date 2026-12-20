## 📘 Documentazione Concettuale – Trigger function `script.trgfn_doc_guard_listino_documento`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini](/dbzero/vendite/tabelle/listini) — il listino, con la sua utility e il suo emittente
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — un documento su cui è montato
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — l'altro documento su cui è montato
>
> Approfondimento funzioni:
>
> * [script.fn_check_listino_documento](/dbzero/script/funzioni/fn_check_listino_documento) — la check pura: i motivi per cui il listino non va bene
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — il rubinetto che solleva il primo motivo
> * [vendite.fn_listini_selezionabili](/dbzero/vendite/funzioni/fn_listini_selezionabili) — la lettura del form, che propone solo i listini che passano la stessa check
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini#21-listino) — il listino è di una utility e di un emittente

---

### 🎯 Scopo Principale

Rifiuta un contratto o un'offerta il cui listino non è della utility o dell'azienda emittente del documento.

Un listino appartiene a una utility e a un emittente: un documento di quella utility, emesso da quell'azienda, può usare solo i suoi listini.

---

### Il predicato sta nella check, qui si solleva soltanto

Il giudizio lo dà `script.fn_check_listino_documento`, che restituisce i motivi del rifiuto senza sollevare; la stessa check la usa il form per proporre i listini selezionabili, così l'operatore non vede un listino che poi verrebbe rifiutato. Questo trigger chiama la check e solleva il primo motivo, col campo `listino_id` da accendere nel form.

* Prima la utility: un listino di un'altra utility è `E_DOC_LISTINO_UTILITY_DIVERSA`.
* Poi l'emittente: un listino di un'altra azienda è `E_DOC_LISTINO_EMITTENTE_DIVERSO`. Vale anche per un listino che chi agisce non può vedere: il documento è nel suo perimetro, il listino no, quindi è di un'altra azienda.
* Senza listino (il contratto negoziato puro) non c'è niente da giudicare.

---

### Quando gira

Alla creazione del documento, e alla modifica solo quando cambiano il listino, la utility o l'azienda emittente: un documento già scritto non diventa intoccabile se il listino cambia proprietario dopo. Gira dopo il default e il controllo dell'emittente, così giudica l'azienda definitiva del documento.

L'argomento del montaggio dice di quale documento si tratta, ed entra solo nel contesto dell'errore.

---

### Codici errore

* `E_DOC_LISTINO_UTILITY_DIVERSA` — il listino è di un'altra utility.
* `E_DOC_LISTINO_EMITTENTE_DIVERSO` — il listino è di un'altra azienda emittente, o chi agisce non lo vede.

---

### Test

* `db/pgtap/vendite/test-doc-listino-documento-v1.sql` — la check, l'offerta e il contratto con listino buono, di un'altra utility, di un'altra azienda, senza listino; la modifica del listino e quella di un'altra colonna; i montaggi.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — il rubinetto del primo motivo, condiviso coi guard dello stesso disegno.

---

### Note di migrazione

* 2026-10-08 — nasce con la regola «il listino di un documento è della sua utility e del suo emittente».

---

{% include-markdown "signature-core.md" %}
