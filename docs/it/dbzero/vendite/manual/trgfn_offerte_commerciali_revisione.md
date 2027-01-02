## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_offerte_commerciali_revisione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — la tabella su cui è montato
>
> Approfondimento funzioni:
>
> * [vendite.fn_offerta_proietta_stato_revisione](/dbzero/vendite/funzioni/fn_offerta_proietta_stato_revisione) — la regola, e chi scrive lo stato
> * [vendite.trgfn_offerte_commerciali_rientro_padre](/dbzero/vendite/funzioni/trgfn_offerte_commerciali_rientro_padre) — l'inverso: la revisione che si annulla o si cancella
> * [vendite.trgfn_offerte_commerciali_guard_transizione](/dbzero/vendite/funzioni/trgfn_offerte_commerciali_guard_transizione) — giudica il passaggio
> * [vendite.fn_crea_revisione_offerta](/dbzero/vendite/funzioni/fn_crea_revisione_offerta) — il verbo che crea la revisione
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — i passaggi di processo

---

### 🎯 Scopo Principale

Quando nasce la revisione di un'offerta, fa passare a superata l'offerta di partenza.

---

### ⭐ Prende la causa, non la regola

Il trigger si accorge che è nata una revisione, da qualunque strada arrivi, e chiede alla proiezione di portare l'offerta di partenza nello stato che le sue revisioni vive dicono. Quale stato sia, e se ci si possa arrivare, non lo decide lui.

Una prima offerta, senza una precedente, non fa succedere niente.

---

### Se l'offerta di partenza non è emessa

Il trigger non la giudica. Una revisione inserita a mano su un'offerta in bozza chiederebbe un superamento che la matrice non ammette: è rifiutata con `E_OFFERTA_TRANSIZIONE_NON_AMMESSA`, e non nasce. Il verbo che crea le revisioni lo rifiuta già prima, con un errore suo.

---

### Il ritorno

Se la revisione si annulla, o si cancella da bozza, e non ne resta un'altra viva, l'offerta di partenza torna emessa. Lo chiede il trigger inverso, alla stessa proiezione.

---

### Test

* `db/pgtap/vendite/offerte_commerciali/test_offerte_commerciali_revisione_trigger.sql` — il superamento alla nascita.
* `db/pgtap/vendite/offerte_commerciali/test-trgfn-offerte-revisione-guard-config.sql` — il vocabolario senza uno stato di superamento.
* `db/pgtap/vendite/test-offerta-al-modello-v1.sql` — il passaggio di processo.

---

### Note di migrazione

* 2026-10-26 — lo stato lo scrive la proiezione. Prima lo scriveva il trigger, e la porta sulla colonna di stato lo fermerebbe (brief-modello-documento-vendita).

---

{% include-markdown "signature-core.md" %}
