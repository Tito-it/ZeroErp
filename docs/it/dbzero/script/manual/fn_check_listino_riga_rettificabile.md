## 📘 Documentazione Concettuale – Funzione `script.fn_check_listino_riga_rettificabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — la riga di cui si chiede se il prezzo si rettifica
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione, con stato e date
>
> Approfondimento viste:
>
> * [vendite.vw_listini_righe_azioni](/dbzero/vendite/views/vw_listini_righe_azioni) — il pulsante della rettifica, riga per riga
>
> Approfondimento funzioni:
>
> * [vendite.fn_rettifica_riga_listino](/dbzero/vendite/funzioni/fn_rettifica_riga_listino) — il verbo, che ne solleva il primo motivo
> * [vendite.trgfn_listini_righe_guard_stato](/dbzero/vendite/funzioni/trgfn_listini_righe_guard_stato) — il guard delle righe, dentro la porta del verbo
> * [vendite.fn_listino_versione_in_vigore](/dbzero/vendite/funzioni/fn_listino_versione_in_vigore) — la regola di «in vigore»
> * [script.fn_check_listino_riga_scrivibile](/dbzero/script/funzioni/fn_check_listino_riga_scrivibile) — le scritture ordinarie, solo in bozza
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — versioni, bozza, rettifica
> * [Linee guida SQL](/linee-guida-sql) — le azioni per riga (§12.5)

---

### 🎯 Scopo Principale

Dice perché il prezzo di una riga di listino non si rettifica: elenco vuoto se si rettifica,
altrimenti i motivi, e il primo è quello che si solleva. Non solleva da sé.

La rettifica corregge, col motivo, il prezzo di una riga del **listino in uso**: è l'unica
scrittura di una riga fuori dalla bozza. La chiamano il verbo della rettifica, il guard delle righe
dentro la porta del verbo e la superficie delle righe: una regola, più letture.

---

### I motivi, nell'ordine in cui li nomina

| `reason` | Codice | Quando |
| --- | --- | --- |
| `VERSIONE_IN_BOZZA` | `E_RIGA_LISTINO_RETTIFICA_IN_BOZZA` | la versione è in bozza: la riga si modifica, non si rettifica |
| `VERSIONE_CHIUSA` | `E_RIGA_LISTINO_VERSIONE_CHIUSA` | la versione è finita: la sua fine è passata |
| `NON_IN_VIGORE` | `E_RIGA_LISTINO_RETTIFICA_NON_IN_VIGORE` | la versione non è quella in vigore alla data operativa: non è ancora iniziata |
| `RIGA_PROPAGATA` | `E_RIGA_LISTINO_PROPAGATA` | il prezzo della riga è già stato usato da un documento |

Le `reason_key` sono `vendite.listini.azione_reason.<reason in minuscolo>`. La bozza è lo stato che
il vocabolario marca `iniziale`; che la versione sia finita lo dice la sua fine
([fn_validita_finita](/dbzero/script/funzioni/fn_validita_finita)), non lo stato.

---

### Si rettifica soltanto il listino in uso

**In vigore** vuol dire la versione che
[fn_listino_versione_in_vigore](/dbzero/vendite/funzioni/fn_listino_versione_in_vigore) restituisce
alla data operativa: la regola sta lì, e questa check la chiede. Una versione attivata con l'inizio
nel futuro non si rettifica e non si modifica: si clona.

---

### ⛔ Un prezzo già usato non si rettifica

La riga è **propagata** quando la cita (`listino_riga_id`) una riga di commessa, un'attività
fatturabile, oppure una riga o un componente di preventivo, ordine, contratto, DDT od eccezione
d'offerta, anche in bozza. Per cambiare il prezzo di una riga propagata si fa una versione nuova del
listino. Una tabella nuova che cita una riga di listino entra nell'elenco di questa check.

---

### ⚠️ Una riga che non si legge

Una riga inesistente o invisibile risponde elenco vuoto: il verbo la cerca nel perimetro e, se non la
trova, risponde lui.

---

### Test

* `db/pgtap/vendite/test-listino-rettifica-riga-v1.sql` — i quattro motivi, il verbo e la superficie
  che chiamano la check.
* `db/pgtap/vendite/test-listino-versione-finita-dalle-date-v1.sql` — la versione finita dalle date.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — chi solleva il primo motivo.

---

{% include-markdown "signature-core.md" %}
