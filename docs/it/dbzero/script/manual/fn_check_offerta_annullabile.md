## 📘 Documentazione Concettuale – Funzione `script.fn_check_offerta_annullabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — il documento di cui si chiede l'annullo
>
> Approfondimento funzioni:
>
> * [vendite.fn_offerta_documenti_vivi](/dbzero/vendite/funzioni/fn_offerta_documenti_vivi) — il predicato dei documenti vivi nati dall'offerta, che questa funzione legge
> * [vendite.trgfn_offerte_commerciali_guard_transizione](/dbzero/vendite/funzioni/trgfn_offerte_commerciali_guard_transizione) — il guard che, entrando in uno stato abortito, solleva il motivo
> * [vendite.fn_documento_ritira_legami](/dbzero/vendite/funzioni/fn_documento_ritira_legami) — nel verbo d'annullo solleva il motivo, prima della conferma dei legami
> * [vendite.fn_annulla_offerta](/dbzero/vendite/funzioni/fn_annulla_offerta) — il verbo d'annullo dell'offerta
> * [script.fn_available_actions_offerta](/dbzero/script/funzioni/fn_available_actions_offerta) — la capability che spegne «Annulla» e mostra il motivo
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — stati e passaggi dell'offerta
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — le regole comuni dell'annullo

---

### 🎯 Scopo Principale

Dice perché un'offerta commerciale non si può annullare: ha generato un contratto o un ordine ancora vivo. Se si può
annullare, risponde con un elenco vuoto.

La leggono tre consumatori: il guard di transizione, il passo che nel verbo d'annullo precede la conferma dei legami, e
la capability dell'offerta. Il pulsante spento e il rifiuto del database leggono lo stesso verdetto.

---

### Un'offerta che vive in un altro documento non si annulla

Da un'offerta accettata si esce anche annullando, non solo trasformandola in contratto o in ordine. Ma un'offerta che
vive in un contratto o in un ordine non si annulla sotto i piedi di quel documento: prima si annulla lui, che così smette
di consumare l'offerta, e poi l'offerta.

Un documento è nato dall'offerta quando la dichiara come provenienza, e conta finché non è in uno stato abortito. Il
predicato non sta qui: sta in `vendite.fn_offerta_documenti_vivi`, la stessa sede che leggono la trasformazione
dell'offerta e la capability.

---

### Il motivo

| Campo | Valore |
| --- | --- |
| `codice` | `E_OFFERTA_ANNULLO_CON_DOCUMENTI_VIVI` |
| `reason` | `DOCUMENTI_VIVI` |
| `reason_key` | `vendite.offerte.azione_reason.documenti_vivi` |
| `valori` | il codice dell'offerta, l'argomento della frase del messaggio |
| `dettaglio` | l'offerta e il **bersaglio**: l'elenco dei documenti vivi, ognuno col suo tipo e il suo identificativo |

Il bersaglio è dove l'operatore deve andare per sbloccare l'annullo, come nei guard d'idempotenza della trasformazione
dell'offerta. Il motivo è uno solo, anche quando i documenti vivi sono più d'uno: li elenca tutti il bersaglio.

---

### Elenca, non rifiuta

La funzione non scrive e non solleva: a rifiutare sono i consumatori, col motivo. Un'offerta che non esiste non ha
documenti nati da lei, quindi non ha motivi: decide il chiamante.

---

### ⚠️ Che cosa oggi non copre

La funzione non controlla il parametro: con un identificativo nullo o non positivo non trova documenti e risponde con
un elenco vuoto, cioè «annullabile», mentre le check sorelle degli altri documenti rifiutano la chiamata come errore di
programmazione. I consumatori di oggi le passano sempre un'offerta esistente o un identificativo già controllato, quindi
il caso non si presenta nel loro percorso; una chiamata nuova che passasse un identificativo mancante riceverebbe un via
libera invece di un errore.

---

### Codici errore

Non solleva. `E_OFFERTA_ANNULLO_CON_DOCUMENTI_VIVI` è il codice che porta nel motivo.

---

### Test

* `db/pgtap/vendite/offerte_commerciali/test-righe-ammesse-ai-passi-e-annullo-v1.sql` — l'annullo dell'offerta con un
  ordine vivo nato da lei, rifiutato dal verbo e spento nella capability; annullato l'ordine, l'offerta si annulla.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — i consumatori sollevano il motivo con l'helper comune.

---

### Note di migrazione

* 2026-10-21 — nasce, quando da un'offerta accettata si può uscire anche annullando.
* 2026-10-26 — il ritiro dei legami dell'offerta chiede prima questa check.

---

{% include-markdown "signature-core.md" %}
