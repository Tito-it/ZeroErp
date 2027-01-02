## 📘 Documentazione Concettuale – Funzione `vendite.fn_list_ddt_da_pushare`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — le bolle
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — le righe da mandare
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — il legame con la riga d'ordine
>
> Approfondimento funzioni:
>
> * [vendite.fn_ddt_push_diagnosi](/dbzero/vendite/funzioni/fn_ddt_push_diagnosi) — la fonte unica: quali righe, e quanto
> * [vendite.fn_partite_merce](/dbzero/vendite/funzioni/fn_partite_merce) — la partita di merce, da cui la quantità
> * [vendite.fn_list_ordini_da_pushare](/dbzero/vendite/funzioni/fn_list_ordini_da_pushare) — gli ordini che si fatturano alla conferma
> * [vendite.fn_get_or_create_commessa](/dbzero/vendite/funzioni/fn_get_or_create_commessa) — la commessa del push
> * [vendite.fn_upsert_commessa_attivita](/dbzero/vendite/funzioni/fn_upsert_commessa_attivita) — la madre che scrive le righe
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — quando una bolla si fattura
> * [Gestione commesse](/guide/gestione-commesse) — il push dei documenti in commessa

---

### 🎯 Scopo Principale

Elenca le righe delle bolle di vendita pronte da mandare in commessa, con la quantità da fatturare e tutto ciò che serve a scrivere la
riga di commessa.

---

### ⭐ Chi è eleggibile non lo decide questa funzione

L'eleggibilità sta scritta in **un** posto, `vendite.fn_ddt_push_diagnosi`, che per ogni riga dice il motivo per cui non va, o nessun
motivo. Questo elenco prende le righe senza motivo, e aggiunge solo i filtri di chi chiama e le colonne per la commessa. I pulsanti
della bolla leggono la stessa diagnosi: ciò che si spiega e ciò che si manda non possono divergere.

Dalla diagnosi arrivano anche il billing account, la riga d'ordine e la **quantità da mandare**: qui non si ricalcolano.

⛔ Una condizione nuova si aggiunge alla diagnosi, non qui.

---

### Le regole, in breve

* La bolla non è annullata né resa, e la sua causale di trasporto è fatturabile.
* Ha un billing account, sulla **propria** testata: dall'ordine non si eredita.
* La riga non è già in commessa.
* **Se viene da un ordine**, la bolla è arrivata almeno allo stato che l'ordine chiede per fatturare (`SPEDITO` o `CONSEGNATO`). Se
  l'ordine si fattura alla conferma, in commessa ci va l'ordine e non la bolla.
* **Se è autonoma**, la bolla è spedita o consegnata.
* La merce ha qualcosa da fatturare: la quantità è la differenza della partita, mai più di quella della riga. Una riconsegna, una
  merce non fatturabile o non misurabile e una partita già saldata restano fuori.

La quantità operativa scala in proporzione a quella da fatturare.

---

### Prezzo, blocco e corsia

Il prezzo è quello della riga della bolla; se manca, quello della riga d'ordine. La valuta segue la stessa regola sulle testate. Se non
c'è in nessuno dei due, esce vuoto.

* `prezzo_bloccato` è vero quando un prezzo c'è. ⚠️ **Non** dipende dalla corsia: i due valori vanno insieme solo nell'elenco dei
  preventivi.
* `fatturazione_immediata` è quella della bolla. Fa parte della chiave della commessa, e separa ciò che si fattura subito dal resto.
  Dopo il push non si può più cambiare sul documento.
* Le dieci colonne della provenienza del prezzo (da `origine_prezzo` a `classe_utenza_id_snapshot`) vengono dalla riga che ha dato il
  prezzo: della bolla, o dell'ordine.

Le condizioni di pagamento sono vuote: la bolla non le porta.

---

### La riga-onere va in commessa come onere

Una riga che non è merce esce col tipo di movimento `ONERE` e con la causale del suo articolo. Le regole della partita non la
riguardano, e la quantità è quella della riga.

⚠️ La madre pretende la causale su ogni onere, e chi chiama gliela deve passare, altrimenti la riga si rifiuta.

---

### La provenienza è sempre la bolla

Anche quando la riga nasce da un ordine: l'ordine resta fra i dati tecnici. La chiave del documento esce in testo, ed è l'uid della
bolla; la madre la traduce nell'id. La riga della bolla diventa la riga della provenienza.

---

### ⛔ Si pianifica una volta sola

La funzione fissa il piano generico (`plan_cache_mode`): la diagnosi si incorpora in una query grande, e senza questa scelta PostgreSQL
la ripianificherebbe a ogni chiamata. ⚠️ È una proprietà che nel corpo non si vede: una riscrittura che la dimentica la perde, con gli
stessi risultati e senza errore.

Con una bolla sola si legge solo la sua partita, non quelle di tutte: la funzione gira a ogni apertura del documento.

---

### ⚠️ Che cosa oggi non copre

* **Il mese va passato come primo del mese.** La funzione lo confronta com'è: con un altro giorno l'elenco è vuoto, senza un errore
  (CO-9).

---

### Codici errore

* `E_PUSH_SORGENTE_ID_INVALIDO` — l'identificativo della bolla è zero o negativo.
* `E_CODICE` — il tipo `DDT_VENDITA` manca da `config.sorgenti`, o è spento.

---

### Test

* `db/pgtap/vendite/test-fn-list-ddt-da-pushare-v1.sql` e `-v2` — bolla da ordine e bolla autonoma, prezzo, bolla singola.
* `db/pgtap/vendite/test-fn-list-ddt-da-pushare-contatore-v1.sql` — la quantità dalla partita.
* `db/pgtap/vendite/test-fn-list-ddt-da-pushare-orfano-v1.sql` — la bolla andata oltre lo stato che l'ordine chiede.
* `db/pgtap/script/test-plan-cache-mode-piano-generico-v1.sql` — il piano generico.

---

### Note di migrazione

* 2026-07-27 — la corsia si legge dalla bolla: prima era sempre la differita
  (brief-db-emissione-fattura-per-documento-sorgente).
* 2026-09-21 — elenco e diagnosi erano due copie della stessa regola: ora l'elenco deriva dalla diagnosi, e la partita si legge per
  documento (brief-db-partita-merce-per-documento).
* 2026-10-20 — la chiave del push prende il codice del tipo, al posto del prefisso `DDT:`.
* 2026-11-03 — la riga-onere esce come onere con la sua causale (brief-db-addebito-trasporto-ordine).
* 2026-11-08 — l'uscita `sorgente_uid` diventa `sorgente_chiave`, in testo (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
