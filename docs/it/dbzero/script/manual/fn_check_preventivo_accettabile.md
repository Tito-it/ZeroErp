## 📘 Documentazione Concettuale – Funzione `script.fn_check_preventivo_accettabile`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — il documento di cui si chiede l'accettazione, e il suo «Valido al»
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_preventivi_guard_transizione](/dbzero/vendite/funzioni/trgfn_preventivi_guard_transizione) — il guard che, entrando nello stato di accettazione, solleva il primo motivo
> * [script.fn_available_actions_preventivo](/dbzero/script/funzioni/fn_available_actions_preventivo) — la capability che spegne «Accetta» e mostra il motivo
> * [script.fn_check_prezzi_autorizzati](/dbzero/script/funzioni/fn_check_prezzi_autorizzati) — il building block dei prezzi non autorizzati
> * [script.fn_check_preventivo_emettibile](/dbzero/script/funzioni/fn_check_preventivo_emettibile) — la gemella dell'emissione
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — il giorno con cui si confronta la validità
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — stati, transizioni e scadenza del preventivo

---

### 🎯 Scopo Principale

Elenca i motivi che impediscono di accettare un preventivo; se si può accettare, risponde con un elenco vuoto.

La leggono in due: il guard di transizione, che entrando nello stato di accettazione solleva il primo motivo, e la
capability del preventivo, che spegne «Accetta» e mostra lo stesso motivo. Il pulsante e il rifiuto del database non
possono dire due cose diverse.

---

### I motivi, in ordine

| Ordine | Motivo | Codice | Quando |
| --- | --- | --- | --- |
| 1 | La validità è finita | `E_PREV_VALIDITA_SCADUTA` | «Valido al» è prima della data operativa |
| 2 | Un prezzo non autorizzato | i codici di `script.fn_check_prezzi_autorizzati` | un prezzo in attesa di approvazione o rifiutato, su righe o componenti attivi |

La validità viene prima: un prezzo si può ancora aspettare, una validità finita non torna. Il motivo della validità
porta nei `valori` il numero del preventivo e la data, che riempiono la frase del messaggio.

---

### «Valido al» è l'ultimo giorno valido

Il giorno stesso il preventivo si accetta, dal giorno dopo no; senza «Valido al» il preventivo non scade. È lo stesso
confronto del job notturno delle scadenze: tutti e due chiamano `script.fn_validita_finita`.

La regola non aspetta il job: fra la fine della validità e la sua corsa il preventivo è ancora emesso, e non si accetta
lo stesso. La strada per riproporlo al cliente è la revisione: il motivo non porta un campo da correggere, perché fuori
dalla bozza «Valido al» non si cambia.

---

### ⭐ La data entra come parametro

Il guard è un trigger `BEFORE ROW` sulla testata che sta cambiando: rileggere «Valido al» dalla tabella darebbe la
riga di prima. Per questo la data è un argomento obbligatorio: il guard passa quella della riga nuova, la capability
quella della testata.

---

### Elenca, non rifiuta

La funzione non scrive e non solleva errori di dominio: a rifiutare è il guard. Un preventivo che non esiste non ha
motivi, e decide il chiamante; un identificativo mancante o non positivo è un errore di programmazione e solleva.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — identificativo del preventivo nullo o non positivo (sollevato).
* `E_PREV_VALIDITA_SCADUTA`, `E_DOC_PREZZO_PENDENTE`, `E_DOC_PREZZO_RIFIUTATO` — non li solleva: sono i codici che
  porta nei motivi.

---

### Test

* `db/pgtap/vendite/test-preventivo-scadenza-v1.sql` — la validità finita ferma l'accettazione, nel guard e nella
  capability; il preventivo che scade oggi si accetta ancora.

---

### Note di migrazione

* 2026-09-24 — i prezzi non autorizzati fermano l'accettazione; allora li chiedevano guard e capability ciascuno per
  sé.
* 2026-10-31 — nasce, con la validità finita come primo motivo e i prezzi non autorizzati come secondo: guard e
  capability leggono da qui.
* 2026-12-22 — il confronto della validità si legge da `script.fn_validita_finita`; nessuna decisione cambia.

---

{% include-markdown "signature-core.md" %}
