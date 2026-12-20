## 📘 Documentazione Concettuale – Trigger function `script.trgfn_doc_guard_listino_con_righe`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — testata su cui è montato
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — testata su cui è montato
>
> Approfondimento funzioni:
>
> * [script.fn_check_listino_cambiabile](/dbzero/script/funzioni/fn_check_listino_cambiabile) — la regola, scritta una volta
> * [vendite.trgfn_doc_testata_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_testata_lock_fuori_bozza) — il lock di testata, che parla prima
> * [script.trgfn_doc_guard_listino_documento](/dbzero/script/funzioni/trgfn_doc_guard_listino_documento) — il listino nuovo è quello giusto, e parla dopo
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il listino del contratto
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — il listino dell'offerta

---

### 🎯 Scopo Principale

Il guard che impedisce di cambiare il listino di un contratto o di un'offerta sotto righe già
caricate, e di toglierlo sotto eccezioni che ne dipendono. Solleva il primo motivo di
`script.fn_check_listino_cambiabile`, col campo `listino_id`: la regola non è scritta qui.

---

### Le righe sono state caricate contro il listino di prima

Le righe del documento (le righe del contratto, le eccezioni dell'offerta) sono state scritte
contro un listino. Un listino nuovo, messo dove non c'era o al posto di un altro, su un documento con
righe attive le lascerebbe a parlare di prezzi che non sono più i suoi. Togliere il listino sotto
eccezioni che lo sostituiscono, lo escludono o vi aderiscono le lascerebbe senza senso; le aggiunte
valgono anche senza listino. Un listino invariato non dice niente.

Il documento arriva dal montaggio: `CONTRATTO` sui contratti, `OFFERTA_COMMERCIALE` sulle offerte.

---

### L'ordine dei rifiuti è voluto

È montato prima della scrittura e solo quando il listino cambia, su `vendite.contratti` e
`vendite.offerte_commerciali`:

1. fuori bozza parla prima il lock di testata (`E_DOC_CONDIZIONI_FUORI_BOZZA`): il listino non si
   cambia comunque;
2. poi questo guard: il listino non si cambia sotto le righe;
3. infine il guard del listino del documento: il listino nuovo è della utility e dell'azienda
   giuste?

Prima si dice che una cosa non si può cambiare, poi se il valore nuovo era buono.

---

### Codici errore

* `E_DOC_LISTINO_CAMBIO_CON_RIGHE` — un listino nuovo sotto righe attive.
* `E_DOC_LISTINO_RIMOZIONE_CON_ECCEZIONI` — il listino tolto sotto eccezioni che ne dipendono.

---

### Test

* `db/pgtap/vendite/test-testata-dopo-emissione-rdb-v1.sql` — il cambio e la rimozione del listino
  sotto le righe, su contratto e offerta.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — il guard solleva il primo motivo della
  check.

---

### Note di migrazione

* 2026-10-11 — nasce con la revisione della testata dopo l'emissione, che porta la stessa regola
  sulle righe del contratto e sulle eccezioni dell'offerta.

---

{% include-markdown "signature-core.md" %}
