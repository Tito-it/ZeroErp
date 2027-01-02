## 📘 Documentazione Concettuale – Tabella `vendite.listini_righe_componenti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione di listino a cui il prezzo appartiene
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — il legame di distinta che il prezzo segue
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — il kit e il componente
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — i prezzi degli articoli semplici
> * [vendite.listini_kit](/dbzero/vendite/tabelle/listini_kit) — la periodicità del kit
>
> Approfondimento funzioni:
>
> * [script.trgfn_listini_righe_comp_guard_coerenza_bom](/dbzero/script/funzioni/trgfn_listini_righe_comp_guard_coerenza_bom) — la coerenza con la distinta
> * [vendite.trgfn_listini_righe_comp_guard_immutabilita_v5](/dbzero/vendite/funzioni/trgfn_listini_righe_comp_guard_immutabilita_v5) — si scrive solo in bozza
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2) — il risolutore che la legge
> * [vendite.fn_prezzi_legame_oltre_la_fine](/dbzero/vendite/funzioni/fn_prezzi_legame_oltre_la_fine) — i prezzi che la chiusura di un legame tocca
>
> Guide:
>
> * [La distinta dei kit](/guide/distinta-dei-kit) — un legame coi suoi prezzi
> * [Gestione listini](/guide/gestione-listini) — il kit sul listino

---

### 🎯 Scopo Principale

Una riga di `vendite.listini_righe_componenti` è il prezzo di un componente quando si vende dentro un certo kit, in una versione di
listino.

Permette di dare a un componente un prezzo diverso da quello che ha da solo, senza toccare quest'ultimo. Il prezzo del kit è sempre la
somma dei prezzi dei suoi componenti, ciascuno per il suo coefficiente: il kit non ha una riga in `vendite.listini_righe`.

---

### Il prezzo da solo e il prezzo nel kit

| | `vendite.listini_righe` | `vendite.listini_righe_componenti` |
| --- | --- | --- |
| Articolo | un articolo semplice | un componente, dentro un kit |
| Prezzo | quello dell'articolo venduto da solo | quello che ha in quel kit |
| Quando il risolutore la legge | sempre | solo quando chi chiede dice di quale kit l'articolo è componente |
| Origine del prezzo | quella dello stadio (`CONTRATTO_LISTINO`, `CATEGORIA`) | `LISTINO_BUNDLE` |

Il risolutore cerca prima il prezzo nel kit. Se non c'è, usa quello dell'articolo da solo, nella stessa versione.

---

### ⭐ Il periodo è quello del legame

Il periodo di una riga dice **quando il componente sta nel kit**, e nient'altro. Quando vale la versione lo dice la versione, in un posto
solo. Per questo una riga può cominciare prima della sua versione, o finire dopo: chi legge un prezzo passa sempre dalla versione, e fuori
dal suo periodo nessuno legge la riga.

* Il periodo sta dentro quello del legame: lo garantisce la chiave esterna temporale `fk_listrighe_comp_articoli_comp_temporal`.
* Spostare la fine della versione non chiede di toccare queste righe: il prezzo del kit la segue da sé.
* Un legame che si allunga porta con sé i suoi prezzi
  ([catalogo.trgfn_articoli_componenti_prolunga_prezzi](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_prolunga_prezzi)); uno che si
  chiude li chiude, con la conferma ([catalogo.fn_chiudi_legame_distinta](/dbzero/catalogo/funzioni/fn_chiudi_legame_distinta)).
* Per lo stesso legame, nella stessa versione, due prezzi accesi non si sovrappongono (`ex_listini_righe_comp_no_overlap`).

---

### Si scrive solo in bozza, e in bozza si cancella

In una versione in bozza i prezzi si aggiungono, si modificano e si cancellano. Fuori dalla bozza non cambia niente, per nessuna colonna,
`attivo` compreso: spegnere un prezzo cambierebbe il prezzo del kit nel listino in uso. La sola eccezione è la fine, che segue il legame
quando questo si chiude o si allunga.

---

### ⭐ Perché il kit e il componente sono ripetuti

Il legame di distinta dice già qual è il kit e qual è il componente. Sono scritti anche qui perché il risolutore cerca per versione, kit e
componente, e così non deve passare dalla distinta a ogni prezzo. La coerenza la tiene il guard
`script.trgfn_listini_righe_comp_guard_coerenza_bom`: il legame esiste ed è acceso, kit e componente sono i suoi, il padre è un composito.

---

### ⚠️ Che cosa oggi non copre

* **Un prezzo negativo.** Il prezzo è obbligatorio e finito, ma niente lo vuole da zero in su, come invece è per le righe di listino. Un
  componente con un prezzo negativo abbassa il prezzo del kit, e il risolutore lo rende come risolto (LI-3).

---

### Codici errore

* `E_LISTINO_COMPONENTE_COERENZA_BOM` — il legame non c'è o è spento, il kit o il componente non sono i suoi, il padre non è un composito.
* `E_RIGA_LISTINO_VERSIONE_NON_IN_BOZZA`, `E_RIGA_LISTINO_VERSIONE_CHIUSA` — una scrittura fuori dalla bozza.

---

### Test

* `db/pgtap/vendite/test-listino-prezzi-kit-periodo-del-legame-v1.sql` — il prezzo porta il periodo del legame e lo segue.
* `db/pgtap/vendite/test-listino-riga-scrivibile-v1.sql` — si scrive solo in bozza.
* `db/pgtap/vendite/test-fn-resolve-prezzo-listino-v2-bundle-prioritario-v1.sql` — il prezzo nel kit viene prima di quello da solo.

---

### Note di migrazione

* 2026-11-15 — fuori dalla bozza non si scrive più niente; prima le colonne diverse da prezzo, IVA e validità restavano libere.
* 2026-12-16 — il periodo diventa quello del legame; prima era legato alla versione.

---

{% include-markdown "signature-core.md" %}
