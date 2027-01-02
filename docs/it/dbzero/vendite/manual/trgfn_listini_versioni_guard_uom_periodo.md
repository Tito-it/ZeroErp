## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_listini_versioni_guard_uom_periodo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — le versioni che guarda
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — la regola intera, coi suoi tre lati
>
> Approfondimento funzioni:
>
> * [vendite.fn_listino_versione_riga_uom_non_convertibile](/dbzero/vendite/funzioni/fn_listino_versione_riga_uom_non_convertibile) — la prima riga scoperta
> * [vendite.trgfn_listini_righe_guard_uom_periodo](/dbzero/vendite/funzioni/trgfn_listini_righe_guard_uom_periodo) — il primo lato, il prezzo
>
> Guide:
>
> * [Le unità di misura](/guide/unita-di-misura) — i listini e le unità

---

### 🎯 Scopo Principale

Impedisce al periodo di una versione di listino di arrivare a un giorno in cui l'unità di un suo prezzo non si converte per l'articolo.

---

### Quando scatta

Dopo la modifica dell'inizio o della fine, e solo se il periodo nuovo **non sta dentro** quello di prima. Accorciare non scopre niente.

In una versione attivata la fine la cambiano solo i verbi, e il giudizio vale anche per loro: una versione finita non si riapre oltre una conversione che
nel frattempo è stata chiusa.

---

### Codici errore

* `E_LISTINO_UOM_NON_CONVERTIBILE` — sul campo della data cambiata, con la versione, l'unità, l'articolo e il primo giorno scoperto.

---

### Test

* `db/pgtap/vendite/test-listino-uom-periodo-v1.sql` — la bozza allungata oltre la mappatura, dentro la mappatura, accorciata; la versione finita
  riaperta oltre la mappatura.

---

### Note di migrazione

* 2026-11-10 — nasce insieme agli altri due lati della regola.

---

{% include-markdown "signature-core.md" %}
