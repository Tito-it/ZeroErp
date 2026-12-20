## 📘 Documentazione Concettuale – Funzione `script.fn_check_ordine_data_consegna_confermata`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.lock_columns_conditional](/dbzero/dbops/tabelle/lock_columns_conditional) — le regole condizionali che fermano la data su una riga sola
>
> Approfondimento viste:
>
> * [vendite.vw_ordini_righe_dettaglio](/dbzero/vendite/views/vw_ordini_righe_dettaglio) — la colonna che dice, riga per riga, perché la data è ferma
>
> Approfondimento funzioni:
>
> * [dbops.fn_lucchetto_colonne_origine](/dbzero/dbops/funzioni/fn_lucchetto_colonne_origine) — il lucchetto di colonna con l'origine, che parla per primo
> * [script.fn_doc_colonna_ferma_dal_montaggio](/dbzero/script/funzioni/fn_doc_colonna_ferma_dal_montaggio) — da dove legge la regola dello stato
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — il lock delle righe che rifiuterebbe
> * [script.fn_check_ordine_riga_data_consegna_confermata](/dbzero/script/funzioni/fn_check_ordine_riga_data_consegna_confermata) — la stessa domanda su una riga, per il guard e per la vista
> * [vendite.trgfn_ordini_righe_guard_data_consegna_spedita](/dbzero/vendite/funzioni/trgfn_ordini_righe_guard_data_consegna_spedita) — il guard sulla riga, che solleva il primo motivo della check per riga
> * [script.fn_available_actions_ordine](/dbzero/script/funzioni/fn_available_actions_ordine) — chi accende e spegne il verbo sull'ordine intero

---

### 🎯 Scopo Principale

Dice se la promessa di consegna si può cambiare ora, da sola, sulle righe di un ordine oppure su una sua riga.

Dopo la conferma il contenuto dell'ordine non si tocca più, con un'eccezione: la data di consegna confermata di una riga
si può ancora spostare finché c'è merce da evadere. L'eccezione è scritta negli argomenti del lock delle righe d'ordine,
cioè negli stati in cui la data resta libera. Questa check la legge da lì, attraverso
`script.fn_doc_colonna_ferma_dal_montaggio`, e non ne tiene una copia: se l'eccezione vale in uno stato in più, check e
lock cambiano insieme.

---

### ⭐ Prima dello stato parla il lucchetto di colonna

Il lucchetto vale in ogni stato, bozza compresa. La check lo chiede con l'**origine**
(`dbops.fn_lucchetto_colonne_origine`), perché le due origini fermano cose diverse:

* il **lock vivo**, un trigger di lock montato sulla data, la ferma su **tutte** le righe: ferma il gesto;
* una **regola condizionale** la ferma sulla **sola** riga per cui vale: ferma la riga.

---

### Con la riga e senza

| Chiamata | Chi la fa | Il lucchetto |
| --- | --- | --- |
| solo l'ordine | la capability dell'ordine, per il verbo che cambia la data su tutte le righe | solo il lock vivo: una regola di riga non spegne l'azione in blocco, che salta la riga e lo dice |
| l'ordine e una sua riga | la check per riga, quindi il guard sulla riga e la vista delle righe | il lock vivo e le regole che valgono per quella riga |

La funzione non verifica che la riga sia dell'ordine: lo garantisce chi chiama. L'unico chiamante che passa una riga è
la check per riga, che ricava l'ordine dalla riga stessa.

⭐ **Perché la riga conta.** Il guard sulle righe solleva il primo motivo della check per riga, che prende da qui i suoi
motivi. Chiesta senza riga, una regola accesa per una sola riga fermerebbe la data su tutte le righe di tutti gli
ordini.

---

### Le risposte

| Risposta | Quando |
| --- | --- |
| nessuna | l'ordine non c'è, o chi chiede non lo vede |
| elenco vuoto | la data si cambia; anche in bozza, dove si modifica la riga intera |
| `COLONNA_FERMA` | la data è nel lock vivo della tabella: ferma su ogni riga, in ogni stato |
| `RIGA_FERMA` | solo con la riga: una regola condizionale ferma la data su questa riga, in ogni stato |
| `STATO_NON_AMMETTE` | lo stato non la ammette più |

Il motivo è uno solo, nell'ordine della tabella, e ha la forma delle altre check:

| Campo | `COLONNA_FERMA` | `RIGA_FERMA` | `STATO_NON_AMMETTE` |
| --- | --- | --- | --- |
| `codice` | quello del trigger di lock che scatta per primo: il codice che il database solleva | `E_COLONNA_NON_MODIFICABILE`, quello che solleva il guard della riga | `E_RIGA_DOC_NON_BOZZA`, quello che il lock solleva |
| `reason_key` | `vendite.ordini.data_consegna_confermata_reason.colonna_ferma` | `vendite.ordini.data_consegna_confermata_reason.riga_ferma` | `vendite.ordini.data_consegna_confermata_reason.stato_non_ammette` |
| `dettaglio` | la colonna e la riga, se c'è | la colonna e la riga | lo stato |
| `valori` | il nome della colonna | il nome della colonna | i valori della frase del lock: il documento, lo stato, il verbo |

⭐ **Chi aggiorna le date in blocco** salta le righe coi motivi della riga (`RIGA_FERMA`, e quello della riga già
spedita della check per riga) e le conta; il lock vivo e lo stato non sono motivi della riga, e fermano il gesto intero.

⚠️ In bozza la check dice elenco vuoto, se il lucchetto non ferma la data, ed è vero: in bozza il lock lascia cambiare
tutto. Che in bozza il gesto giusto sia modificare la riga, e non il verbo dedicato, lo dice la capability dell'ordine,
col suo motivo.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — ordine assente o non positivo, oppure riga data ma non positiva (sollevato).
* `E_COLONNA_NON_MODIFICABILE`, `E_RIGA_DOC_NON_BOZZA` e il codice del trigger di lock — non li solleva: sono i codici
  che porta nei motivi.

---

### Test

* `db/pgtap/script/test-doc-lock-montaggio-v1.sql` — gli stati letti dal montaggio, i bordi.
* `db/pgtap/vendite/test-data-consegna-confermata-riga-spedita-v1.sql` — la check per riga e il guard; una regola
  condizionale costruita su una riga sola, vista dalla riga, dal guard, dall'ordine intero (che non la chiede) e dalla
  capability, anche in bozza, e l'utility in blocco che salta la riga.
* `db/pgtap/vendite/test-data-consegna-confermata-lock-vivo-v1.sql` — il lock vivo costruito sulla data:
  `COLONNA_FERMA` col codice del trigger su ogni riga e sull'ordine, il gesto in blocco rifiutato per intero, il lock
  vivo che parla prima della regola e dello stato.

---

### Note di migrazione

* 2026-10-10 — nasce, con la sola regola dello stato.
* 2026-12-06 — la domanda passa dal lucchetto di colonna, regole condizionali comprese; il lucchetto ha un motivo suo,
  `COLONNA_FERMA`, che parla prima dello stato, e la riga entra fra gli argomenti.
* 2026-12-07 — il lucchetto si chiede con l'origine: `COLONNA_FERMA` è il lock vivo, col codice del suo trigger;
  `RIGA_FERMA` è la regola di riga, che sull'ordine intero non si chiede; lo stato dal solo montaggio.

---

{% include-markdown "signature-core.md" %}
