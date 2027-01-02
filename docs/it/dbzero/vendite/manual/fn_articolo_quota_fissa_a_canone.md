## 📘 Documentazione Concettuale – Funzione `vendite.fn_articolo_quota_fissa_a_canone`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.listini_tipologie](/dbzero/config/tabelle/listini_tipologie) — quali tipologie sono quote fisse
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — la periodicità sul listino
>
> Approfondimento funzioni:
>
> * [vendite.fn_articolo_erogazioni](/dbzero/vendite/funzioni/fn_articolo_erogazioni) — come si eroga un articolo
> * [script.fn_check_versione_listino_attivabile](/dbzero/script/funzioni/fn_check_versione_listino_attivabile) — la versione non si attiva senza la periodicità
> * [vendite.trgfn_listini_righe_guard_stato](/dbzero/vendite/funzioni/trgfn_listini_righe_guard_stato) — dopo la bozza la riga di listino non si tocca
> * [vendite.fn_contratti_addebiti_maturati_con_provenienza](/dbzero/vendite/funzioni/fn_contratti_addebiti_maturati_con_provenienza) — chi addebita le quote

---

### 🎯 Scopo Principale

Dice se un articolo è una quota fissa a canone: la sua tipologia di listino è una quota fissa, e di norma si eroga a canone.

---

### ⭐ Perché conta

Una quota così si addebita **da sola**, a ogni periodo, a ogni contratto del listino che non la ritocca. Nessuno la sceglie riga per riga. Per questo sul listino deve dire ogni quanto si paga: senza periodicità il
canone non avrebbe un periodo.

La condizione sta qui una volta sola. La legge il controllo che ferma l'attivazione di una versione di listino con una quota senza periodicità.

---

### ⚠️ La risposta può cambiare dopo

La dice il **catalogo** di oggi, non il listino. Dopo l'attivazione la periodicità non si può togliere, perché fuori bozza la riga di listino è ferma; ma la tipologia o l'erogazione dell'articolo sì. In quel caso se ne
accorge il giro degli addebiti dei contratti, che ferma la quota e lo segnala (`SENZA_PERIODICITA`, `QUOTA_FISSA_SENZA_CANONE`).

---

### Test

Nessun test la chiama per nome. La regola è provata attraverso l'attivazione della versione e gli addebiti, in `db/pgtap/vendite/test-listino-kit-e-periodicita-v1.sql`.

---

### Note di migrazione

* 2026-10-31 — nasce coi canoni a periodi dei contratti (brief-db-contratto-righe-periodiche-in-commessa).

---

{% include-markdown "signature-core.md" %}
