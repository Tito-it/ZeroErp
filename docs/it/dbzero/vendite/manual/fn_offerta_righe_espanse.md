## 📘 Documentazione Concettuale – Funzione `vendite.fn_offerta_righe_espanse`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — listino e variazione globale
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — le eccezioni
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — dove queste righe vanno a finire
>
> Approfondimento funzioni:
>
> * [vendite.fn_genera_ordine_da_offerta](/dbzero/vendite/funzioni/fn_genera_ordine_da_offerta) — le copia in un ordine
> * [vendite.fn_documento_listino_operativo](/dbzero/vendite/funzioni/fn_documento_listino_operativo) — la versione di listino e la variazione
> * [vendite.fn_espandi_listino_versione](/dbzero/vendite/funzioni/fn_espandi_listino_versione) — le righe della versione
> * [vendite.fn_offerta_eccezione_componenti_espansi](/dbzero/vendite/funzioni/fn_offerta_eccezione_componenti_espansi) — i componenti negoziati di un kit
> * [vendite.fn_componente_override](/dbzero/vendite/funzioni/fn_componente_override) — chi legge i componenti che escono da qui
> * [script.fn_check_offerta_kit_con_componenti](/dbzero/script/funzioni/fn_check_offerta_kit_con_componenti) — il kit negoziato ha i suoi componenti
> * [vendite.fn_offerta_righe_preview](/dbzero/vendite/funzioni/fn_offerta_righe_preview) — la lista del drawer: un'altra domanda
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — dall'offerta all'ordine

---

### 🎯 Scopo Principale

Le righe che riceverebbe un ordine generato dall'offerta: il listino con la variazione globale e le eccezioni già applicate, pronte da copiare con prezzo, quantità, unità e aliquota.

Legge soltanto.

---

### Le righe, nell'ordine in cui escono

1. **Gli articoli del listino**, ciascuno col suo prezzo e quantità uno. Sopra si applicano le eccezioni: l'`OVERRIDE` porta il suo prezzo e la sua quantità, l'`ADESIONE` la sua quantità al prezzo del listino, l'`ESCLUSIONE` **toglie la riga**.
2. **Le aggiunte** fuori listino, prima gli articoli semplici e poi i kit, col loro prezzo.

La versione di listino è quella congelata nell'offerta; su una bozza, che non ne ha ancora una, quella in vigore oggi.

---

### Pronte per l'ordine

* L'**aliquota** è quella dell'articolo: il listino non ne porta una.
* Lo **sconto** è sempre vuoto: l'offerta lo esprime già nel prezzo.
* Quantità e unità di misura sono nella forma delle righe d'ordine.

Chi le copia non deve aggiungere niente. Non c'è invece nessun giudizio: la funzione espande un'offerta in qualunque stato, e che sia accettata e che le righe possano stare in un ordine lo controlla chi genera l'ordine.

---

### Da dove viene ogni prezzo

La riga d'ordine conserva la provenienza che trova qui:

| Riga | Provenienza del prezzo |
| --- | --- |
| dal listino, anche con l'adesione | il listino fissato dal documento (`CONTRATTO_LISTINO`), con la versione, il prezzo di partenza e la variazione globale. La riga di listino c'è solo se l'unità di misura è la sua |
| prezzo forzato, aggiunta semplice | quella dell'eccezione |
| kit | nessuna: il prezzo di un kit è la somma dei componenti, e ciascuno porta la sua |

Ogni riga dice anche da quale eccezione viene, o da nessuna se viene solo dal listino: l'ordine lo scrive come riga d'origine.

---

### I componenti di un kit

* **Kit aggiunto, o col prezzo forzato e componenti suoi**: quelli dell'eccezione, coi prezzi negoziati. Il prezzo forzato è la loro somma, e l'ordine la ritrova.
* **Kit del listino**: quelli del listino, ciascuno col prezzo che il listino gli dà dentro il kit, senza variazione globale.

Un kit col prezzo forzato e **senza** componenti suoi prenderebbe quelli del listino, e il prezzo negoziato si perderebbe. Non succede: un'offerta così non si emette, e fuori bozza i componenti non si toccano.

---

### ⚠️ Che cosa oggi non copre

* **I componenti spenti non escono**, e niente dice a chi riceve le righe che erano stati tolti: l'ordine li riaccende (OC-2).

---

### ⚠️ Non è la lista del drawer

Nel drawer gli articoli esclusi si vedono, e una riga del listino non ha quantità. Quella lista è `vendite.fn_offerta_righe_preview`.

Un'offerta che non c'è, o che chi chiama non vede, dà un elenco vuoto.

---

### Test

* `db/pgtap/vendite/test-offerta-righe-espanse.sql` — listino, eccezioni, aggiunte, kit.
* `db/pgtap/vendite/test-provenienza-prezzo-offerta-ordine-v1.sql` — la provenienza, e l'ordine che ne nasce.
* `db/pgtap/vendite/test-righe-adesione-v1.sql` — l'adesione.

---

### Note di migrazione

* 2026-06-04 — nasce con l'espansione del listino comune a contratto e offerta.
* 2026-10-04 — versione e variazione vengono dalla sede comune (brief-db-righe-esclusione-solo-non-si-vende).

---

{% include-markdown "signature-core.md" %}
