## 📘 Documentazione Concettuale – Funzione `script.fn_check_ordine_evadibile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati_doc_ordini](/dbzero/config/tabelle/stati_doc_ordini) — da dove legge lo stato di emissione
>
> Approfondimento funzioni:
>
> * [vendite.fn_genera_ddt_da_ordine](/dbzero/vendite/funzioni/fn_genera_ddt_da_ordine) — la bolla dall'ordine, che solleva il primo motivo
> * [script.fn_available_actions_ordine](/dbzero/script/funzioni/fn_available_actions_ordine) — la capability, che accende o spegne «Genera bolla»
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — come si solleva il primo motivo
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — stati ed evasione dell'ordine

---

### 🎯 Scopo Principale

Dice se da un ordine si può generare una bolla di evasione e, se no, perché; se si può, risponde con un elenco vuoto.

La regola sta solo qui. La leggono in due: la generazione della bolla dall'ordine, che rifiuta col primo motivo, e la
capability dell'ordine, che accende o spegne «Genera bolla» col motivo. Così il pulsante e il rifiuto non possono dire
cose diverse, e il frontend non deve tenere una sua lista di stati.

---

### Da quali stati si evade

* Lo **stato di emissione**, cioè quello che il vocabolario degli stati dell'ordine marca con la colonna `emissione`.
* **`PARZIALMENTE_EVASO`**, la destinazione del processo di evasione. Questo stato non ha una colonna nel vocabolario e
  si nomina col codice, come lo nomina la matrice delle transizioni.

Da ogni altro stato la bolla non si genera.

---

### Il motivo

| Campo | Valore |
| --- | --- |
| `codice` | `E_DDT_ORDINE_STATO_NON_EVADIBILE`, quello che la generazione della bolla solleva |
| `reason` | `ORDINE_NON_EVADIBILE` |
| `reason_key` | `vendite.ordini.genera_ddt_reason.stato_non_evadibile` |
| `dettaglio` | il codice dello stato, che l'helper mette nel contesto dell'errore |
| `valori` | il numero dell'ordine e il codice dello stato, gli argomenti della frase |

Un ordine che non esiste non ha motivi: decide il chiamante.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — identificativo dell'ordine nullo o non positivo (sollevato).
* `E_DDT_ORDINE_STATO_NON_EVADIBILE` — non lo solleva: è il codice che porta nel motivo.

---

### Test

* `db/pgtap/vendite/test-ordine-stati-dal-vocabolario-v1.sql` — la generazione della bolla e la capability rispondono
  uguale, e seguono la marca di emissione quando la si sposta su un altro stato.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — la generazione della bolla solleva il primo motivo con
  l'helper comune.

---

### Note di migrazione

* 2026-11-14 — nasce: lo stato da cui si evade si legge dal vocabolario, non da un elenco di codici scritto nel verbo e
  nella capability.

---

{% include-markdown "signature-core.md" %}
