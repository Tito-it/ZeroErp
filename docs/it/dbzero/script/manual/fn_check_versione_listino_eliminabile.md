## 📘 Documentazione Concettuale – Funzione `script.fn_check_versione_listino_eliminabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione da eliminare
> * [config.stati_doc_listino_versioni](/dbzero/config/tabelle/stati_doc_listino_versioni) — il vocabolario che dice quale stato è la bozza
>
> Approfondimento viste:
>
> * [vendite.vw_listini_versioni_azioni](/dbzero/vendite/views/vw_listini_versioni_azioni) — la lista, che spegne «Elimina» col motivo
>
> Approfondimento funzioni:
>
> * [vendite.fn_elimina_versione_listino](/dbzero/vendite/funzioni/fn_elimina_versione_listino) — il verbo, che la chiama prima di cancellare
> * [vendite.trgfn_listini_versioni_guard_per_stato](/dbzero/vendite/funzioni/trgfn_listini_versioni_guard_per_stato) — il guard, che la chiama sulla cancellazione diretta
> * [script.fn_tabelle_che_trattengono](/dbzero/script/funzioni/fn_tabelle_che_trattengono) — dice quali tabelle tengono la versione o le sue righe
>
> Guide:
>
> * [Gestione dei listini](/guide/gestione-listini) — stati e ciclo di vita delle versioni
> * [Linee guida SQL](/linee-guida-sql) — §12.5, le azioni per riga: la madre chiama la check

---

### 🎯 Scopo Principale

Dice perché una versione di listino non si può eliminare; se si può, risponde con un elenco vuoto.

La stessa regola ha più lettori: la lista delle versioni, che spegne «Elimina» col motivo; il verbo dell'eliminazione,
prima di cancellare; il guard della tabella, sulla cancellazione diretta. Non solleva errori.

---

### I motivi, in ordine

| Ordine | Motivo | Quando | Codice |
| --- | --- | --- | --- |
| 1 | `VERSIONE_NON_IN_BOZZA` | la versione è uscita dalla bozza: attivata, anche se poi finita, è stata visibile ai prezzi | `E_LISTINO_VERSIONE_NON_ELIMINABILE` |
| 2 | `VERSIONE_CITATA` | la versione è in bozza, ma un documento tiene lei, una sua riga o un suo componente | `E_LISTINO_VERSIONE_CITATA` |

Col primo motivo la check si ferma: una versione uscita dalla bozza non si elimina comunque. La bozza si riconosce dallo
stato iniziale del vocabolario delle versioni.

---

### ⭐ Chi usa la versione non è scritto a mano

Le tabelle che trattengono le dicono i legami del database, attraverso `script.fn_tabelle_che_trattengono`, chiesta per
la versione, per le sue righe e per i componenti dei suoi kit. Un documento nuovo che fissa una versione entra nel
controllo da solo.

Le righe, i componenti e i kit della versione non contano: il verbo li cancella con lei. Il dettaglio del motivo elenca
le tabelle che trattengono, e la frase le nomina dopo il codice della versione.

Una versione inesistente, o fuori dal perimetro di chi chiama, non produce motivi.

---

### Codici errore

* `E_LISTINO_VERSIONE_NON_ELIMINABILE`, `E_LISTINO_VERSIONE_CITATA` — non li solleva: sono i codici che porta nei
  motivi.

---

### Test

* `test-fn-elimina-versione-listino-v1.sql` — «Elimina» acceso su una bozza e spento su una versione attiva; una bozza
  citata da un contratto non si elimina né dal verbo né con una cancellazione diretta, e il motivo nomina il contratto.
* `test-listino-stati-dal-vocabolario-v1.sql` — la bozza si legge dal vocabolario degli stati.

---

### Note di migrazione

* 2026-10-28 — nasce col modello del documento di vendita.
* 2026-10-31 — anche i kit della versione se ne vanno con lei e non la trattengono.

---

{% include-markdown "signature-core.md" %}
