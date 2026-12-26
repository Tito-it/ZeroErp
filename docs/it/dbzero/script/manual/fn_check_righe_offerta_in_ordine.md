## 📘 Documentazione Concettuale – Funzione `script.fn_check_righe_offerta_in_ordine`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — le eccezioni dell'offerta
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — le righe che l'ordine avrà
>
> Approfondimento funzioni:
>
> * [vendite.fn_offerta_righe_espanse](/dbzero/vendite/funzioni/fn_offerta_righe_espanse) — le righe che diventano ordine
> * [script.fn_check_riga_documento_su_contesto](/dbzero/script/funzioni/fn_check_riga_documento_su_contesto) — la regola, giudicata come riga d'ordine
> * [vendite.fn_genera_ordine_da_offerta](/dbzero/vendite/funzioni/fn_genera_ordine_da_offerta) — il verbo, che rifiuta col primo motivo prima di scrivere
> * [script.fn_available_actions_offerta](/dbzero/script/funzioni/fn_available_actions_offerta) — spegne «Genera ordine»
> * [script.trgfn_righe_guard_articolo_ammesso](/dbzero/script/funzioni/trgfn_righe_guard_articolo_ammesso) — il guard delle righe d'ordine, la rete
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — «Genera ordine»

---

### 🎯 Scopo Principale

Le righe di un'offerta commerciale che non possono diventare righe d'ordine: un motivo per riga,
`[]` se l'ordine si può generare.

---

### ⭐ «Genera ordine» dice il motivo prima del clic

È la stessa domanda che il guard delle righe d'ordine farà quando le righe nasceranno. La
capability dell'offerta e il verbo che genera l'ordine la leggono da qui: il pulsante si spegne
col motivo, e il verbo rifiuta col primo motivo prima di scrivere qualcosa. Il guard resta la
rete.

---

### Le righe dell'offerta giudicate come righe d'ordine

* Le righe sono quelle espanse dell'offerta
  ([vendite.fn_offerta_righe_espanse](/dbzero/vendite/funzioni/fn_offerta_righe_espanse)): le
  stesse che il verbo copia nell'ordine.
* Ognuna si giudica come una riga di ordine di vendita: il solo componente, il kit senza distinta,
  la natura che non è merce né onere.
* L'ordine non esiste ancora: il contesto è quello dell'ordine senza testata, perché le regole
  dell'ordine non leggono la testata.
* La natura giudicata è quella dell'articolo, come la erediterà la riga d'ordine.

---

### Il motivo nomina la posizione della riga

Ogni riga non ammessa dà un motivo `E_DOC_RIGA_NON_AMMESSA` (`reason` `RIGA_NON_AMMESSA`,
`reason_key` `common.azione_reason.riga_non_ammessa`). I `valori` sono «Ordine dall'offerta» col
codice dell'offerta e il codice dell'articolo. Le righe espanse non hanno un id: il `dettaglio`
porta la posizione (`riga_nr`, 1 per la prima), l'origine della riga, il tipo d'eccezione,
l'articolo e, in `motivo_riga`, il primo motivo della riga. I motivi seguono l'ordine delle righe
espanse.

`STABLE`, `SECURITY INVOKER`: legge l'offerta sotto le policy di chi chiama.

---

### Test

* `db/pgtap/vendite/offerte_commerciali/test-righe-ammesse-ai-passi-e-annullo-v1.sql` —
  «Genera ordine» spento e il verbo che rifiuta.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — il primo motivo, sollevato dal verbo.

---

### Note di migrazione

* 2026-10-21 — nasce, perché «Genera ordine» spieghi il rifiuto prima del clic.

---

{% include-markdown "signature-core.md" %}
