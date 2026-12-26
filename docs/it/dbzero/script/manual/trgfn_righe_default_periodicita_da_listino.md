## 📘 Documentazione Concettuale – Trigger function `script.trgfn_righe_default_periodicita_da_listino`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — una delle due tabelle su cui è montata
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — l'altra
> * [vendite.listini_kit](/dbzero/vendite/tabelle/listini_kit) — la periodicità di un kit, che sul listino non ha una riga
>
> Approfondimento funzioni:
>
> * [vendite.fn_documento_listino_operativo](/dbzero/vendite/funzioni/fn_documento_listino_operativo) — la versione di listino del documento
> * [vendite.fn_listino_periodicita_articolo](/dbzero/vendite/funzioni/fn_listino_periodicita_articolo) — la periodicità di un articolo su quella versione, kit compresi
> * [script.trgfn_righe_guard_periodicita_canone](/dbzero/script/funzioni/trgfn_righe_guard_periodicita_canone) — gira dopo: la riga a canone ancora senza periodicità si rifiuta
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il canone e la sua periodicità

---

### 🎯 Scopo Principale

Dà a una riga a canone di contratto o di offerta, che riprende un articolo del listino e non dice la periodicità, quella che il listino dell'articolo dice. Riempie solo il vuoto: una periodicità scritta dall'operatore vince.

---

### Chi eredita e da dove

* **Adesione e prezzo forzato** riprendono un articolo del listino, e ne ereditano la
  periodicità.
* **L'articolo aggiunto** sta fuori listino e non eredita niente: la periodicità la sceglie
  l'operatore. Un default d'ufficio farebbe passare un canone annuale fatturato dodici volte.
* La periodicità si legge sulla **versione di listino operativa del documento**, dalla riga di
  listino dell'articolo o, per un kit, dal kit. Un documento senza listino operativo, o un
  listino che non dice la periodicità, lascia la riga com'è.

Che cosa succede dopo lo dice il guard che viene dopo: una riga a canone rimasta senza
periodicità si rifiuta.

---

### Montaggio

Una funzione sola per le due tabelle gemelle, `BEFORE INSERT OR UPDATE OF tipo_erogazione`, per
riga, e solo quando la riga è a canone senza periodicità: il «solo il vuoto» lo dice il filtro
del trigger. Gli argomenti del trigger sono il documento, col codice della sorgente
(`CONTRATTO`, `OFFERTA_COMMERCIALE`), e la colonna della riga che punta la testata.

Il montaggio non scatta quando un aggiornamento svuota la sola periodicità: togliere la
periodicità a una riga a canone è una scelta, e la rifiuta il guard.

---

### Test

* `db/pgtap/vendite/test-righe-periodicita-da-listino-v1.sql` — l'adesione eredita dal listino;
  il prezzo forzato su un listino senza periodicità e l'articolo aggiunto non ereditano.
* `db/pgtap/vendite/test-righe-canone-periodicita-obbligatoria-v1.sql` — l'ordine: il guard
  dell'obbligo viene dopo questo default.

---

### Note di migrazione

* 2026-10-29 — nasce: la periodicità è una condizione della riga e del listino.
* 2026-10-31 — la periodicità la dice `vendite.fn_listino_periodicita_articolo`, che conosce
  anche il kit.

---

{% include-markdown "signature-core.md" %}
