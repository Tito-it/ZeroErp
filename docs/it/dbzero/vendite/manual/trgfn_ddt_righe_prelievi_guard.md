## 📘 Documentazione Concettuale – Funzione `vendite.trgfn_ddt_righe_prelievi_guard`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe_prelievi](/dbzero/vendite/tabelle/ddt_righe_prelievi) — i prelievi che giudica
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — la riga, e se il suo articolo è gestito a magazzino
> * [vendite.ddt_righe_componenti](/dbzero/vendite/tabelle/ddt_righe_componenti) — il componente del kit nominato dal prelievo
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — la bolla in bozza: parla prima, in `a05`
> * [script.trgfn_lock_columns](/dbzero/script/funzioni/trgfn_lock_columns) — riga e componente del prelievo non cambiano: parla prima, in `a03`
> * [script.fn_check_ddt_merce](/dbzero/script/funzioni/fn_check_ddt_merce) — lotto, seriale e ubicazione, all'emissione

---

### 🎯 Scopo Principale

Un prelievo di bolla rispetta la **regola del kit**: si muove ciò che il magazzino gestisce, al livello più alto,
mai entrambi.

* **Senza componente**: l'articolo della riga è gestito a magazzino. Se non lo è, la riga non muove merce e non si
  preleva.
* **Con componente**: il componente appartiene a quella riga, è gestito a magazzino, e l'articolo della riga non lo
  è. Se il kit stesso è gestito, si preleva la riga e non i suoi componenti.

---

### Quando parla

* **Montaggio**: `trg_ddt_righe_prelievi_a10_guard_kit_ins_upd`, BEFORE INSERT OR UPDATE. Sul DELETE non ha niente
  da dire.
* **Fase `a10`**: giudica il valore scritto, dopo la chiave inesistente (`a09`). Prima di lei parlano il lucchetto
  delle colonne (`a03`: il prelievo non cambia riga né componente, `E_DDT_PRELIEVO_RIGA_IMMUTABILE`) e la bozza
  (`a05`, `vendite.trgfn_doc_righe_lock_fuori_bozza`, `E_RIGA_DOC_NON_BOZZA`).
* **La riga si legge sotto RLS.** Se chi scrive non la vede (la cascata dalla riga o dalla testata, o una riga fuori
  perimetro, che il `WITH CHECK` della policy rifiuta comunque) la funzione non giudica.
* Lotto, seriale e ubicazione rispetto all'articolo e al magazzino non sono qui: li giudica all'emissione
  `script.fn_check_ddt_merce`.

---

### Codici errore

* `E_DDT_PRELIEVO_INCOERENTE` — il messaggio porta il numero di riga e la regola violata, in parole; il contesto
  porta la bolla, la riga e il componente.

---

### Test

* `db/pgtap/vendite/test-ddt-magazzino-testata-v1.sql` — un prelievo su una riga non gestita (6); il prelievo che
  cambia riga lo ferma il lucchetto, prima di questa funzione (10).
* `db/pgtap/vendite/test-righe-e-componenti-debiti-residui-v1.sql` — la bozza la dice il building block, non il guard, e parla prima (20).

⚠️ Dei quattro rami della regola un test ne costruisce uno solo, la riga non gestita. Gli altri tre (il componente
di un'altra riga, il componente di un kit gestito, il componente non gestito) non hanno un caso.

---

### Note di migrazione

* 2026-09-28 — nasce col lotto 3 del magazzino (brief-db-magazzino-lotto-3-scarico-da-ddt, D-L3-b, D-L3-f), in
  `a05`, con tre regole: solo in bozza, la regola del kit, il prelievo che non cambia riga.
* 2026-10-08 — la regola della bozza passa al building block `vendite.trgfn_doc_righe_lock_fuori_bozza`
  (`20261008-92`).
* 2026-12-08 — riga e componente passano al lucchetto delle colonne (`E_DDT_PRELIEVO_RIGA_IMMUTABILE`); resta la
  regola del kit, in `a10`, col montaggio `trg_ddt_righe_prelievi_a10_guard_kit_ins_upd` (`20261207-43`,
  brief-db-immutabilita-parla-per-prima, giro 4b).

---

{% include-markdown "signature-core.md" %}
