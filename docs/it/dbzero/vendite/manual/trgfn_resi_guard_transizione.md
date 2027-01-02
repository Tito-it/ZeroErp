## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_resi_guard_transizione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi](/dbzero/vendite/tabelle/resi) — il reso
> * [config.transizioni_stati_reso](/dbzero/config/tabelle/transizioni_stati_reso) — la matrice dei passaggi
>
> Approfondimento funzioni:
>
> * [script.trgfn_doc_stato_solo_dal_verbo](/dbzero/script/funzioni/trgfn_doc_stato_solo_dal_verbo) — chi può cambiare lo stato
> * [script.fn_available_actions_reso](/dbzero/script/funzioni/fn_available_actions_reso) — le azioni che l'interfaccia mostra, dalla stessa matrice
> * [vendite.trgfn_ddt_guard_transizione](/dbzero/vendite/funzioni/trgfn_ddt_guard_transizione) — la gemella della bolla
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — stati, verbi e permessi

---

### 🎯 Scopo Principale

Ammette un cambio di stato del reso solo se la matrice dei passaggi lo prevede.

Il passaggio dev'esserci ed essere **attivo** in `config.transizioni_stati_reso`. Nessun grafo è scritto nel codice: per cambiare i passaggi si cambia la matrice. Se lo stato non cambia, la funzione tace.

---

### ⛔ Chi può cambiarlo lo dice un altro controllo

Questa funzione dice **quali** passaggi esistono. Che lo stato si cambi solo dalle operazioni del reso, e mai con una modifica diretta, lo fa valere la porta comune a tutti i documenti, `script.trgfn_doc_stato_solo_dal_verbo` (`E_DOC_STATO_SOLO_DAL_VERBO`).

---

### Codici errore

* `E_STATO_RESO_TRANSIZIONE_NON_VALIDA` — il passaggio non è nella matrice, o è spento.

---

### Note di migrazione

* 2026-07-13 — nasce col reso di vendita (brief-db-resi-vendita).
* 2026-10-25 — la porta che teneva per i resi con merce passa a quella comune; il codice `E_RESO_STATO_SOLO_DA_VERBO` è ritirato (brief-modello-documento-vendita).

---

{% include-markdown "signature-core.md" %}
