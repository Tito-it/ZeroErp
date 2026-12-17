## 📘 Documentazione Concettuale – Funzione `vendite.trgfn_listini_versioni_guard_transizione_stato()`

> 👀 **Vedi anche**
>
> [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) ·
> [config.transizioni_stati_listino_versioni](/dbzero/config/tabelle/transizioni_stati_listino_versioni) ·
> [script.fn_check_versione_listino_attivabile](/dbzero/script/funzioni/fn_check_versione_listino_attivabile) ·
> [vendite.fn_attiva_versione_listino](/dbzero/vendite/funzioni/fn_attiva_versione_listino) ·
> [Il modello del documento di vendita](/guide/modello-documento-di-vendita)

### 🎯 Scopo
(ultima revisione 16-12-2026 — brief `brief-db-listino-versione-chiusa-dalle-date`)

Il guard dei **passaggi di stato** di una versione di listino. Montato da
`trg_listini_versioni_a10_guard_transizione_stato_upd` (`BEFORE UPDATE OF
stato_doc_listino_versione_id`, solo quando lo stato cambia).

### Regole

* Il passaggio dev'essere una riga attiva della matrice
  [config.transizioni_stati_listino_versioni](/dbzero/config/tabelle/transizioni_stati_listino_versioni):
  oggi la sola BOZZA → ATTIVA. Altrimenti `E_VERSIONE_STATO_TRANSIZIONE_INVALIDA`
  (versione, stato di partenza, stato d'arrivo, fine validità).
* **Fuori dalla bozza** (verso uno stato che il vocabolario non marca `iniziale`): solleva il primo motivo di
  [script.fn_check_versione_listino_attivabile](/dbzero/script/funzioni/fn_check_versione_listino_attivabile)
  (versione spenta, senza prezzi): la stessa regola che spegne «Attiva» nella lista.

Lo stato lo scrive solo il verbo dell'attivazione, dietro la porta
([vendite.fn_attiva_versione_listino](/dbzero/vendite/funzioni/fn_attiva_versione_listino)). Che una versione
attivata sia finita non passa da qui: lo dice la sua fine validità.

---

{% include-markdown "signature-core.md" %}
