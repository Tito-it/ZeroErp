## 📘 Documentazione Concettuale – Funzione `script.fn_check_ordine_data_consegna_confermata()`

> **Ultimo aggiornamento**: 6 dicembre 2026

> 👀 **Vedi anche**
>
Approfondimento funzioni:
> • [dbops.fn_lucchetto_colonne](/dbzero/dbops/funzioni/fn_lucchetto_colonne) — il lucchetto di colonna, che parla per primo
> • [script.fn_doc_colonna_modificabile](/dbzero/script/funzioni/fn_doc_colonna_modificabile) — da dove legge la regola dello stato
> • [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — il lock che rifiuterebbe
> • [script.fn_check_ordine_riga_data_consegna_confermata](/dbzero/script/funzioni/fn_check_ordine_riga_data_consegna_confermata) — la stessa domanda su una riga, per il guard e per la vista
> • [script.fn_available_actions_ordine](/dbzero/script/funzioni/fn_available_actions_ordine) — chi accende e spegne il verbo

---

### 🎯 Scopo Principale

**La promessa di consegna si cambia ora, da sola?** Sulle righe di un ordine, oppure su una
sua riga.

Dopo la conferma il contenuto dell'ordine non si tocca più, con un'eccezione decisa da Tid:
la data di consegna confermata di una riga si può ancora spostare finché c'è merce da
evadere. L'eccezione è scritta negli argomenti del lock delle righe d'ordine (oggi
`CONFERMATO` e `PARZIALMENTE_EVASO`). Questa check la legge da lì, attraverso
`script.fn_doc_colonna_modificabile`, e non ne tiene una copia: se domani l'eccezione vale
in uno stato in più, check e lock cambiano insieme.

Prima dello stato parla il **lucchetto di colonna**: se la data è ferma sempre (un lock di
colonna vivo) o ferma per una regola condizionale di `dbops.lock_columns_conditional` che vale
per la riga, la risposta è quella, in ogni stato, bozza compresa.

---

### Con la riga e senza

| Chiamata | Chi la fa | Il lucchetto si giudica |
| --- | --- | --- |
| solo l'ordine | la capability dell'ordine, per il verbo che cambia la data su tutte le righe | senza riga: una regola condizionale accesa conta come ferma |
| l'ordine e una sua riga | la check per riga, quindi il guard sulla riga e la colonna `data_consegna_confermata_blocco` della vista delle righe | sulla riga: la regola ferma solo le righe per cui è vera |

La riga deve essere dell'ordine: lo garantisce chi chiama (la check per riga la legge dalla
riga stessa).

⭐ **Perché la riga conta.** Il guard sulle righe solleva il primo motivo della check per
riga, che prende da qui i motivi dello stato. Chiesta senza riga, una regola accesa per una
sola riga fermerebbe la data su tutte le righe di tutti gli ordini.

---

### Le risposte

| Risposta | Quando |
| --- | --- |
| nessuna (`NULL`) | l'ordine non c'è, o chi chiede non lo vede |
| `[]` | la data si cambia. Anche in bozza, dove si modifica la riga intera |
| `COLONNA_FERMA` | la data è nel lucchetto di colonna, in ogni stato |
| `STATO_NON_AMMETTE` | lo stato non la ammette più |

I motivi hanno la forma delle altre check:

| Campo | `COLONNA_FERMA` | `STATO_NON_AMMETTE` |
| --- | --- | --- |
| `codice` | `E_COLONNA_NON_MODIFICABILE`, il codice della colonna congelata | `E_RIGA_DOC_NON_BOZZA`, quello che il lock solleva |
| `reason_key` | `vendite.ordini.data_consegna_confermata_reason.colonna_ferma` | `vendite.ordini.data_consegna_confermata_reason.stato_non_ammette` |
| `dettaglio` | la colonna e la riga, se c'è | lo stato |
| `valori` | il nome della colonna | i valori della frase del lock: il documento, lo stato, il verbo |

⚠️ In bozza la check dice `[]` (se il lucchetto non ferma la data), ed è vero: in bozza il
lock lascia cambiare tutto. Che in bozza il gesto giusto sia modificare la riga, e non il
verbo dedicato, lo dice la capability dell'ordine, col motivo `ORDINE_IN_BOZZA`.

---

### Test

* `db/pgtap/script/test-doc-lock-montaggio-v1.sql` — gli stati letti dal montaggio, i bordi.
* `db/pgtap/vendite/test-data-consegna-confermata-riga-spedita-v1.sql` — la check per riga e
  il guard; sezione E: una regola condizionale costruita su una riga sola, vista dalla riga,
  dal guard, dall'ordine intero e dalla capability, anche in bozza.

---

### Note di migrazione

* 2026-10-10 — nasce (brief `brief-db-testata-dopo-emissione`, fase 1).
* 2026-12-06 — la domanda passa dal lucchetto di colonna, regole condizionali comprese
  (`20261206-52`, brief `brief-db-immutabilita-parla-per-prima` §10.12).
* 2026-12-06 — il lucchetto ha un motivo suo, `COLONNA_FERMA`, che parla prima dello stato; la
  riga entra in coda, e la check per riga la passa (`20261207-01`, `-02`, stesso brief, §10.15).
