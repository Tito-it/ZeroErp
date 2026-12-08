## 📘 Documentazione Concettuale – Trigger function `catalogo.trgfn_articoli_componenti_guard_legame_chiuso`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta su cui è montato
>
> Approfondimento funzioni:
>
> * [script.fn_storia_datata_chiusura](/dbzero/script/funzioni/fn_storia_datata_chiusura) — la regola che dice se una riga datata si chiude ancora
> * [catalogo.trgfn_articoli_componenti_guard_chiusura](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_guard_chiusura) — la fine nuova di un legame che si chiude ancora: parla dopo
> * [catalogo.trgfn_uom_guard_storia](/dbzero/catalogo/funzioni/trgfn_uom_guard_storia) — la stessa regola sulle conversioni delle unità
>
> Guide:
>
> * [La distinta dei kit](/guide/distinta-dei-kit#4-la-distinta-e-una-storia) — chiudi e nuova versione

---

### 🎯 Scopo Principale

Un legame di distinta la cui fine è **già passata** non cambia più fine: né spostata in avanti, né tolta, né
anticipata. La sua storia è chiusa, e i documenti di quei giorni la rileggono com'era. Rimettere il componente nella
distinta è un legame nuovo, che parte da oggi.

---

### Quando parla

* **Montaggio**: `trg_articoli_componenti_a03_guard_legame_chiuso_upd`, BEFORE UPDATE, solo quando `valido_al`
  cambia.
* **Fase `a03`**: il tempo non torna indietro, e nessuno stato riapre il legame. Parla prima della chiave inesistente
  (`a09`), della regola del periodo e dei guard di valore (`a10`): chi prova a riaprire un legame finito legge
  questa frase, e non un giudizio sulla data che ha scritto.
* **La regola** è `script.fn_storia_datata_chiusura`, chiamata sulle date **di prima** (`OLD.valido_dal`,
  `OLD.valido_al`) e sul giorno aziendale: un legame la cui fine è prima di oggi non è più chiudibile. Una fine che
  cade oggi, o nel futuro, si chiude ancora, e la giudica `catalogo.trgfn_articoli_componenti_guard_chiusura`.

---

### Codici errore

* `E_BOM_LEGAME_CHIUSO` — campo `valido_al`: il messaggio dice il giorno in cui il legame è finito.

---

### Test

* `db/pgtap/catalogo/test-distinta-storia-e-ritorni-v1.sql` — la fine di un legame finito non si sposta in avanti
  né si toglie.
* `db/pgtap/dbops/test-immutabilita-parla-per-prima-v1.sql` — il montaggio è in `a03`, col nome intero della
  tabella.
* `db/pgtap/script/test-fn-storia-datata-chiusura-v1.sql` — la regola condivisa, e il guard che la chiama.

---

### Note di migrazione

* 2026-12-08 — nasce dalla divisione per fase di `catalogo.trgfn_articoli_componenti_block_modifica_struttura`
  (brief-db-immutabilita-parla-per-prima, giro 4b): il ramo del legame già finito, che stava in `a10` insieme alla
  struttura e alla chiusura, passa in `a03` e legge la regola condivisa.

---

{% include-markdown "signature-core.md" %}
