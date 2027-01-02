## 📘 Documentazione Concettuale – Funzione `vendite.fn_ddt_merce_da_movimentare`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — le righe della bolla
> * [vendite.ddt_righe_componenti](/dbzero/vendite/tabelle/ddt_righe_componenti) — i componenti dei kit
> * [vendite.ddt_righe_prelievi](/dbzero/vendite/tabelle/ddt_righe_prelievi) — quanto è già stato indicato
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — se l'articolo è gestito a magazzino, a lotti, a matricola
>
> Approfondimento funzioni:
>
> * [vendite.fn_ddt_muove_merce](/dbzero/vendite/funzioni/fn_ddt_muove_merce) — se la bolla muove merce
> * [script.fn_check_ddt_merce](/dbzero/script/funzioni/fn_check_ddt_merce) — se la merce può uscire
> * [vendite.fn_cambia_stato_ddt](/dbzero/vendite/funzioni/fn_cambia_stato_ddt) — crea i prelievi automatici
> * [vendite.trgfn_ddt_righe_prelievi_guard](/dbzero/vendite/funzioni/trgfn_ddt_righe_prelievi_guard) — la stessa regola, su ogni prelievo scritto
> * [vendite.fn_reso_merce_da_rientrare](/dbzero/vendite/funzioni/fn_reso_merce_da_rientrare) — la gemella del reso
>
> Guide:
>
> * [Gestione magazzino](/guide/gestione-magazzino) — che cosa muove una bolla

---

### 🎯 Scopo Principale

Elenca la merce che una bolla muove davvero: quale articolo, quanto, quanto è già coperto dai prelievi, e se resta qualcosa da scegliere.

La leggono l'emissione e il pannello dei prelievi: l'operatore vede da riempire le stesse voci che il magazzino scaricherà.

---

### ⭐ La regola del kit: il livello più alto, mai entrambi

* Se l'articolo della riga è gestito a magazzino, si muove **lui**, anche quando è un kit: sta a scaffale già composto.
* Se non lo è, si muovono i suoi **componenti** accesi che lo sono.

Contare tutti e due scaricherebbe due volte la stessa merce. Un articolo non gestito, senza componenti gestiti, non dà nessuna voce: un servizio, un onere.

---

### Che cosa vuol dire «automatico»

Una voce è automatica quando non c'è niente da scegliere: l'articolo non è a lotti né a matricola, e nessuno dei magazzini della bolla (partenza, e arrivo per un trasferimento) usa le ubicazioni.
Per quella voce l'operatore non indica niente, e il prelievo lo crea l'emissione.

Per le altre i prelievi devono coprire tutta la quantità, altrimenti la bolla non si emette (`E_DDT_PRELIEVI_INCOMPLETI`).

---

### ⚠️ Riceve la bolla, non il suo id

Chi la chiama passa la riga della bolla così com'è in quel momento. Durante una modifica i valori nuovi non sono ancora scritti, e leggerli dalla tabella darebbe quelli di prima.

Non guarda la **causale**: che una bolla muova merce è una domanda a parte, che vuole anche quella. Le quantità sono in unità base, nell'ordine delle righe.

---

### ⚠️ Che cosa oggi non copre

* **Il kit di una bolla di riconsegna.** Nasce senza componenti: se il kit non è gestito, non c'è nessuna voce. La bolla esce senza scarico, e nessun controllo lo dice. (DD-1)

---

### Test

* `db/pgtap/magazzino/test-ddt-scarico-v1.sql` — la voce automatica, quella a lotti, l'articolo non gestito.
* `db/pgtap/magazzino/test-reso-carico-kit-seriali-v1.sql` — il kit che si muove per componenti, all'andata e al rientro.

---

### Note di migrazione

* 2026-09-28 — nasce con lo scarico dalla bolla (brief-db-magazzino-lotto-3-scarico-da-ddt).

---

{% include-markdown "signature-core.md" %}
