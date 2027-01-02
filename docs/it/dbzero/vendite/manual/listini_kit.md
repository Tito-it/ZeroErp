## 📘 Documentazione Concettuale – Tabella `vendite.listini_kit`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione di listino
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — i prezzi degli articoli semplici
> * [vendite.listini_righe_componenti](/dbzero/vendite/tabelle/listini_righe_componenti) — i prezzi dei componenti di un kit
>
> Approfondimento viste:
>
> * [vendite.vw_listini_versioni_azioni](/dbzero/vendite/views/vw_listini_versioni_azioni) — perché la periodicità di un kit non si cambia
>
> Approfondimento funzioni:
>
> * [vendite.fn_listino_periodicita_articolo](/dbzero/vendite/funzioni/fn_listino_periodicita_articolo) — la sede che la legge
> * [vendite.trgfn_listini_kit_guard](/dbzero/vendite/funzioni/trgfn_listini_kit_guard) — solo in bozza, solo per un composito
> * [dbops.trgfn_child_requires_non_obsolete_parent](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_parent) — niente kit su un articolo ritirato
> * [vendite.fn_clona_versione_listino](/dbzero/vendite/funzioni/fn_clona_versione_listino) — la copia
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini#21-listino) — il kit sul listino
> * [Mandare in pensione una voce di catalogo](/guide/uso-di-obsoleto) — l'articolo ritirato

---

### 🎯 Scopo Principale

`vendite.listini_kit` tiene, per ogni kit di una versione di listino, ciò che non è un prezzo: oggi la **periodicità** con cui il kit si addebita a
canone.

Su un kit di quota fissa è il ritmo con cui ogni contratto del listino lo paga; altrove è la periodicità proposta a chi lo prende con un'adesione.

---

### ⭐ Perché una tabella a parte

Il kit sul listino non ha una riga in `vendite.listini_righe`: il suo prezzo è la somma dei componenti, e lì non c'è. Senza questa tabella la
periodicità non avrebbe avuto un posto: la quota fissa di un kit non si sarebbe mai addebitata, e un kit aderito non l'avrebbe ereditata.

Due strade sono state scartate:

* una riga di listino senza prezzo per il kit: avrebbe tolto l'obbligo del prezzo a tutte le righe;
* la periodicità sull'articolo: è una condizione del listino, non del catalogo.

---

### Le regole

* Una riga per kit e versione. La periodicità è obbligatoria: toglierla a un kit vuol dire togliere la riga.
* Si scrive **solo in bozza** e **solo per un composito**: la periodicità di un articolo semplice sta sulla sua riga di listino.
* Kit e versione sono l'identità della riga: dopo l'inserimento non cambiano.
* **Il kit non nasce su un articolo ritirato**, senza eccezioni, perché una versione di listino è sempre una scelta nuova. Un kit il cui articolo è
  ritirato dopo si può ancora modificare.
* La copia della versione la porta con sé, tranne il kit di un articolo ritirato; l'eliminazione della versione la porta via.
* Il perimetro è quello del listino, come per righe e componenti.

---

### Chi la legge

Una sola sede, `vendite.fn_listino_periodicita_articolo`, che risponde per i kit e per gli articoli semplici. Da lei passano l'addebito dei contratti,
la proposta sulla riga a canone, l'anteprima delle righe e il controllo all'attivazione della versione.

---

### Codici errore

* `E_LISTINO_KIT_NON_COMPOSITO` — l'articolo non è un kit.
* `E_RIGA_LISTINO_VERSIONE_NON_IN_BOZZA`, `E_RIGA_LISTINO_VERSIONE_CHIUSA` — una scrittura fuori dalla bozza.
* `E_LISTINO_RIGA_IDENTITA_IMMUTABILE` — cambiano il kit o la versione di una riga che c'è.
* `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` — l'articolo è ritirato.

---

### Test

* `db/pgtap/vendite/test-listino-kit-e-periodicita-v1.sql` — la periodicità, l'attivazione, la copia, l'addebito.
* `db/pgtap/vendite/test-listino-riga-scrivibile-v1.sql` — si scrive solo in bozza.

---

### Note di migrazione

* 2026-10-31 — nasce per dare una periodicità ai kit, che dal modello unificato dei componenti non hanno una riga di listino.
* 2026-11-06 — il kit non nasce più su un articolo ritirato.

---

{% include-markdown "signature-core.md" %}
