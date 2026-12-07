## 📘 Documentazione Concettuale – Funzione `script.fn_doc_colonna_modificabile()`

> 👀 **Vedi anche**
>
> • [script.fn_doc_lock_montaggi](/dbzero/script/funzioni/fn_doc_lock_montaggi) — il lettore del montaggio, dove sta il quadro intero
> • [script.fn_check_ordine_data_consegna_confermata](/dbzero/script/funzioni/fn_check_ordine_data_consegna_confermata) — la prima check che la usa
> • [dbops.fn_lucchetto_colonne](/dbzero/dbops/funzioni/fn_lucchetto_colonne) — il lucchetto di colonna della riga, regole condizionali comprese

---

### 🎯 Scopo Principale

(nata il 2026-10-10, brief `brief-db-testata-dopo-emissione`, fase 1)

**La domanda di una capability**: con il documento in questo stato, una modifica che cambia
**solo** questa colonna passa i lock «si tocca solo in bozza» della tabella?

Legge il montaggio della tabella e decide con la stessa funzione del lock: non contiene
nessuna regola sua. Dal 2026-12-06 legge anche il lucchetto di colonna vivo della tabella
(`dbops.vw_non_editable_fields`): una colonna ferma in ogni stato, come il numero o la utility di un
contratto, risponde no anche in bozza (brief `brief-db-immutabilita-parla-per-prima` §10.3). Una tabella senza lock risponde sì, come farebbe il database.

Dal 2026-12-06 riceve anche la riga (`p_id`, in coda e obbligatorio) e legge il lucchetto da
`dbops.fn_lucchetto_colonne`: una regola condizionale che vale per la riga ferma la colonna. Chi chiede
dello stato senza una riga passa `NULL`, e una regola condizionale accesa sulla colonna conta come
bloccata (brief `brief-db-immutabilita-parla-per-prima` §10.12). La promessa di consegna dell'ordine
chiede così: la domanda è su tutte le righe.

Lo stato lo passa chi chiede, per `codice_interno`. Per una tabella *nipote* (componenti,
prelievi, rientri) è lo stato della testata del documento.

Oggi la usa la promessa di consegna delle righe d'ordine. È pensata anche per l'ubicazione
d'arrivo dei prelievi della bolla e per le colonne di testata della fase 2 del brief.
