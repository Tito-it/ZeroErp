## 📘 Documentazione Concettuale – Trigger function `script.trgfn_righe_guard_pending`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — righe del preventivo, su cui è montato
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — righe del contratto, su cui è montato
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — eccezioni dell'offerta, su cui è montato
>
> Approfondimento funzioni:
>
> * [script.fn_colonne_fuori_confronto](/dbzero/script/funzioni/fn_colonne_fuori_confronto) — le colonne tecniche e generate, fuori dal confronto
> * [script.trgfn_componenti_guard_pending](/dbzero/script/funzioni/trgfn_componenti_guard_pending) — la stessa regola sui componenti dei kit
> * [script.fn_check_prezzi_autorizzati](/dbzero/script/funzioni/fn_check_prezzi_autorizzati) — il prezzo non autorizzato a livello di documento
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — il prezzo fuori listino e la sua approvazione

---

### 🎯 Scopo Principale

Blocca la modifica di una riga di documento mentre il suo prezzo è in attesa di approvazione:
l'approvatore deve decidere sulla riga esatta che gli è stata proposta. È montato prima della
modifica sulle righe del preventivo, del contratto e sulle eccezioni dell'offerta.

Un cambio di prezzo, quantità o articolo fra la richiesta e l'esito romperebbe la catena della
decisione. Fuori dall'attesa la riga si modifica secondo le regole sue: il guard tace.

---

### ⭐ Si confronta tutto, tranne ciò che è ammesso

Il guard non elenca le colonne da proteggere: confronta la riga intera prima e dopo, tolte le
colonne ammesse durante l'attesa. Qualunque altra differenza è un rifiuto. Così una colonna nuova
delle tabelle è protetta senza toccare il guard, e lo stesso guard vale su tabelle di forma diversa.

Le colonne ammesse durante l'attesa sono:

* lo stato di approvazione e la pratica, cioè l'esito che arriva (approvato, rifiutato, o la
  richiesta azzerata) e l'aggancio della pratica;
* `meta`;
* `riga_nr`, la posizione della riga: la cambiano lo spostamento di un'altra riga e la
  rinumerazione dopo una cancellazione, e l'approvatore giudica il prezzo, non il punto in cui la
  riga sta. Sulle tabelle senza `riga_nr` la voce non toglie niente;
* le colonne tecniche (data e utente della modifica, transazione) e le colonne generate, che dà
  [fn_colonne_fuori_confronto](/dbzero/script/funzioni/fn_colonne_fuori_confronto).

---

### ⛔ L'esito non si mescola a una modifica

Una sola modifica che porta l'esito **e** cambia la riga («approva e riduci il prezzo») è
rifiutata: la decisione è atomica e conserva la riga proposta.

---

### Il padre arriva dal montaggio

Il montaggio passa il nome della colonna che lega la riga al suo documento (`preventivo_id`,
`contratto_id`, `offerta_id`). Serve solo al contesto dell'errore, non al confronto.

---

### Codici errore

* `E_RIGA_PREZZO_PENDENTE` — una modifica fuori dalle colonne ammesse su una riga il cui prezzo era
  in attesa. Il contesto porta la riga, il documento e l'elenco dei campi cambiati.

---

### Test

* `db/pgtap/vendite/test-contratti-righe-guard-pending-v1.sql` — il guard sulle righe del
  contratto.
* `db/pgtap/vendite/offerte_commerciali/test_offerte_eccezioni_guard_pending.sql` — il guard sulle
  eccezioni dell'offerta.
* `db/pgtap/vendite/test-righe-posizione-v1.sql` — lo spostamento di una riga in attesa passa.
* `db/pgtap/script/test-colonne-fuori-confronto-v1.sql` — le colonne fuori dal confronto.

---

### Note di migrazione

* 2026-06-01 — prende il posto dei guard dedicati delle righe del preventivo e del contratto, che
  confrontavano un elenco fisso di colonne, e si estende alle eccezioni dell'offerta.

---

{% include-markdown "signature-core.md" %}
