## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_listini_versioni_guard_transizione_stato`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la tabella su cui è montato
> * [config.transizioni_stati_listino_versioni](/dbzero/config/tabelle/transizioni_stati_listino_versioni) — la matrice dei passaggi
>
> Approfondimento funzioni:
>
> * [script.fn_check_versione_listino_attivabile](/dbzero/script/funzioni/fn_check_versione_listino_attivabile) — che cosa vieta l'attivazione
> * [vendite.fn_attiva_versione_listino](/dbzero/vendite/funzioni/fn_attiva_versione_listino) — il verbo che scrive lo stato
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — la matrice, il verbo, la porta
> * [Gestione listini](/guide/gestione-listini) — la vita di una versione

---

### 🎯 Scopo Principale

Giudica i passaggi di stato di una versione di listino: il passaggio deve esistere nella matrice, e la versione deve poter essere attivata.

Scatta prima della modifica, solo quando lo stato cambia davvero.

---

### Le due regole

1. **Il passaggio è una riga accesa della matrice.** Oggi ce n'è uno solo, da bozza ad attivata. Nessun grafo è scritto nella funzione.
2. **Uscendo dalla bozza** la versione deve passare il controllo dell'attivazione, `script.fn_check_versione_listino_attivabile`. I motivi sono quattro:
   la versione è spenta, non ha prezzi, una quota fissa a canone non ha la periodicità, un prezzo è in un'unità che non si converte per tutto il
   periodo. È la stessa regola che spegne «Attiva» nella lista.

---

### ⭐ Una rete, non la strada

Lo stato lo scrive solo il verbo dell'attivazione, che questi controlli li ha già fatti. Il guard li ripete per qualunque strada arrivi a cambiare lo
stato.

Che una versione sia finita non passa da qui: non è un passaggio di stato, lo dice la sua fine validità.

---

### ⚠️ Che cosa oggi non copre

* Il messaggio del passaggio non ammesso nomina la versione con il suo identificativo, non col codice, e scrive `NULL` quando la fine manca (LI-8).

---

### Codici errore

* `E_VERSIONE_STATO_TRANSIZIONE_INVALIDA` — il passaggio non è nella matrice.
* `E_LISTINO_VERSIONE_SPENTA`, `E_LISTINO_VERSIONE_SENZA_RIGHE`, `E_LISTINO_VERSIONE_QUOTA_FISSA_SENZA_PERIODICITA`,
  `E_LISTINO_UOM_NON_CONVERTIBILE` — i motivi dell'attivazione.

---

### Test

* `db/pgtap/vendite/test-listino-versione-al-modello-v1.sql` — la matrice, l'attivazione, la porta dello stato.
* `db/pgtap/vendite/test-listino-stati-dal-vocabolario-v1.sql` — la bozza è quella che dice il vocabolario.

---

### Note di migrazione

* 2026-10-28 — i passaggi si leggono dalla matrice; prima il grafo era scritto nella funzione.

---

{% include-markdown "signature-core.md" %}
