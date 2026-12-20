## 📘 Documentazione Concettuale – Funzione `script.fn_check_listino_riga_scrivibile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — le righe della versione
> * [vendite.listini_righe_componenti](/dbzero/vendite/tabelle/listini_righe_componenti) — i prezzi dei componenti dei kit
> * [vendite.listini_kit](/dbzero/vendite/tabelle/listini_kit) — la periodicità dei kit
> * [config.stati_doc_listino_versioni](/dbzero/config/tabelle/stati_doc_listino_versioni) — lo stato `iniziale`, la bozza
>
> Approfondimento viste:
>
> * [vendite.vw_listini_versioni_azioni](/dbzero/vendite/views/vw_listini_versioni_azioni) — i pulsanti della versione
> * [vendite.vw_listini_righe_azioni](/dbzero/vendite/views/vw_listini_righe_azioni) — i pulsanti delle righe
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_listini_righe_guard_stato](/dbzero/vendite/funzioni/trgfn_listini_righe_guard_stato) — il guard delle righe
> * [vendite.trgfn_listini_righe_comp_guard_immutabilita_v5](/dbzero/vendite/funzioni/trgfn_listini_righe_comp_guard_immutabilita_v5) — il guard dei componenti
> * [vendite.trgfn_listini_kit_guard](/dbzero/vendite/funzioni/trgfn_listini_kit_guard) — il guard dei kit
> * [vendite.fn_varia_prezzi_versione_listino](/dbzero/vendite/funzioni/fn_varia_prezzi_versione_listino) — la variazione percentuale, che la chiede per la versione
> * [script.fn_check_listino_riga_rettificabile](/dbzero/script/funzioni/fn_check_listino_riga_rettificabile) — l'altra porta, la rettifica
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — versioni, bozza, rettifica
> * [Linee guida SQL](/linee-guida-sql) — le azioni per riga (§12.5)

---

### 🎯 Scopo Principale

Dice perché non si scrive nelle righe di una versione di listino: elenco vuoto se si scrive,
altrimenti i motivi, e il primo è quello che si solleva. Non solleva da sé.

Le righe (`vendite.listini_righe`), i prezzi dei componenti dei kit
(`vendite.listini_righe_componenti`) e la periodicità dei kit (`vendite.listini_kit`) hanno una
regola sola: **si scrivono solo in bozza**. La chiamano i tre guard di quelle tabelle, che ne
sollevano il primo motivo, il verbo della variazione percentuale e le superfici della versione e
delle righe.

---

### I motivi, nell'ordine in cui li nomina

| `reason` | Codice | Quando |
| --- | --- | --- |
| `VERSIONE_CHIUSA` | `E_RIGA_LISTINO_VERSIONE_CHIUSA` | la versione è finita: è la storia dei prezzi |
| `VERSIONE_NON_IN_BOZZA` | `E_RIGA_LISTINO_VERSIONE_NON_IN_BOZZA` | la versione non è in bozza: è il listino in uso, o lo sarà |

Le `reason_key` sono `vendite.listini.azione_reason.versione_chiusa` e
`vendite.listini.azione_reason.righe_non_in_bozza`. La seconda è solo di questa check:
`versione_non_in_bozza` è dell'eliminazione della versione
([fn_check_versione_listino_eliminabile](/dbzero/script/funzioni/fn_check_versione_listino_eliminabile))
e dice un'altra cosa.

---

### In bozza si scrive tutto, fuori dalla bozza niente

Fuori dalla bozza non si aggiunge, non si modifica e non si elimina niente, per qualunque colonna.
La bozza è lo stato che il vocabolario marca `iniziale`, mai il codice `BOZZA`. Che la versione sia
finita lo dice la sua fine ([fn_validita_finita](/dbzero/script/funzioni/fn_validita_finita)),
non lo stato.

Il prezzo sbagliato di una riga in uso si corregge con la **rettifica**, una porta a parte, col
motivo: [fn_rettifica_riga_listino](/dbzero/vendite/funzioni/fn_rettifica_riga_listino), con la sua
regola in
[fn_check_listino_riga_rettificabile](/dbzero/script/funzioni/fn_check_listino_riga_rettificabile).
Per tutto il resto si clona la versione, si cambia la bozza e la si attiva.

---

### La riga e l'operazione non entrano nella regola

La riga passata è quella che c'è, della tabella del guard che chiama (nessuna = una riga nuova);
l'operazione, se non arriva, è un inserimento per una riga nuova e una modifica per una che c'è.
Entrano nel dettaglio e nei valori del messaggio, non nella regola. La variazione percentuale la
chiede per la sola versione, senza riga, perché il gesto vale anche quando non prende righe.

Una versione che non si legge risponde elenco vuoto: parlano la chiave esterna e la policy della
tabella che si scrive.

---

### Test

* `db/pgtap/vendite/test-listino-riga-scrivibile-v1.sql` — i motivi, i tre guard e le superfici
  che chiamano la check.
* `db/pgtap/vendite/test-listino-variazione-percentuale-v1.sql` — la variazione percentuale fuori
  dalla bozza.
* `db/pgtap/vendite/test-listino-versione-finita-dalle-date-v1.sql` — la versione finita dalle date.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — chi solleva il primo motivo.

---

### Note di migrazione

* 2026-04-12 — il modello dei listini stabilisce che su una versione attiva non si fa nessuna
  operazione sulle righe, e che la rettifica è un'operazione a parte.
* 2026-11-15 — la rettifica diventa un verbo con la sua check: il guard delle righe, che prima
  lasciava passare ogni scrittura di una riga non ancora usata, torna alla regola «solo in bozza».

---

{% include-markdown "signature-core.md" %}
