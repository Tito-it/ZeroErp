## 📘 Documentazione Concettuale – Funzione `script.fn_check_preventivo_annullabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — il documento di cui si chiede l'annullo
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — gli ordini che dichiarano di nascere dal preventivo
> * [config.stati_doc_ordini](/dbzero/config/tabelle/stati_doc_ordini) — `is_abortito`, che dice quali ordini non contano più
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_preventivi_guard_annullamento](/dbzero/vendite/funzioni/trgfn_preventivi_guard_annullamento) — il guard che, entrando in uno stato abortito, solleva il primo motivo
> * [vendite.fn_documento_ritira_legami](/dbzero/vendite/funzioni/fn_documento_ritira_legami) — prima del ritiro dei legami solleva il primo motivo, nel percorso del verbo d'annullo
> * [script.fn_available_actions_preventivo](/dbzero/script/funzioni/fn_available_actions_preventivo) — la capability che spegne «Annulla» e mostra il motivo
> * [vendite.fn_annulla_preventivo](/dbzero/vendite/funzioni/fn_annulla_preventivo) — il verbo d'annullo, che ritira le righe di commessa non emesse
> * [script.fn_check_sorgente_chiudibile](/dbzero/script/funzioni/fn_check_sorgente_chiudibile) — chi conta le righe già emesse in commessa
> * [script.fn_check_ordine_annullabile](/dbzero/script/funzioni/fn_check_ordine_annullabile) — la regola gemella dell'ordine
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — annullare un preventivo che ha generato altro
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — come un ordine dichiara di nascere da un preventivo

---

### 🎯 Scopo Principale

Elenca i motivi che impediscono di annullare un preventivo: un ordine vivo già nato da esso, oppure righe già emesse in
commessa. Se l'annullo è permesso, risponde con un elenco vuoto.

La leggono tre consumatori: il guard dell'annullamento, il passo che nel verbo d'annullo precede il ritiro dei legami, e
la capability del preventivo. Il pulsante spento e il rifiuto del database leggono lo stesso verdetto.

---

### I due motivi, in ordine di gravità

1. **Un ordine è già nato dal preventivo** (`E_PREV_ORDINE_GIA_GENERATO`). L'ordine nato dal preventivo è quello che
   lo dichiara come provenienza, col tipo di sorgente del preventivo e la sua chiave, secondo il modello della sorgente
   polimorfa. Il dettaglio porta quanti sono.
2. **Righe già emesse in commessa** (`E_PREV_ANNULLA_COMMESSA_EMESSA`): a valle c'è già un documento fiscale. Il
   conteggio non si fa qui: lo fa `script.fn_check_sorgente_chiudibile`, la stessa condizione degli altri documenti, e
   qui il motivo si rietichetta col codice proprio del preventivo. Una implementazione, due superfici.

⚠️ È anche il motivo per cui sui preventivi **non** si monta il guard generico delle righe emesse: lo stesso rifiuto
uscirebbe con due codici diversi, a seconda di quale trigger parla per primo.

Le righe di commessa **non** ancora emesse non bloccano: sono legami, e all'annullo il verbo li ritira dopo aver chiesto
conferma.

---

### ⚠️ Gli ordini annullati non bloccano

Il conteggio esclude gli ordini il cui stato è `is_abortito`: altrimenti un documento morto bloccherebbe il padre per
sempre. **Qualunque altro stato blocca, bozza compresa**: la via d'uscita per un ordine in bozza è abbandonarlo prima.

Il predicato usa `is_abortito` e non il codice dello stato: è l'asse uniforme fra i cataloghi, e non si rompe se un
dominio chiama diversamente il proprio stato terminale.

---

### Elenca, non rifiuta

La funzione non scrive e non solleva errori di dominio: a rifiutare sono i consumatori, col primo motivo. Un
identificativo nullo o non positivo è un errore di programmazione e solleva.

⚠️ **Un preventivo inesistente non ha motivi.** La funzione non distingue «annullabile» da «non esiste»: decide il
chiamante.

---

### ⚠️ Che cosa oggi non copre

I due motivi non portano i `valori`, gli argomenti della frase del messaggio: il dettaglio è solo un conteggio. Le frasi
a catalogo dei due codici si aprono col numero del preventivo, e chi le compone deve fornirlo.

* Il **guard dell'annullamento** compone lui la frase, col numero del preventivo e il dettaglio del primo motivo: il
  messaggio esce completo.
* Il **verbo d'annullo** passa prima dal ritiro dei legami, che solleva il primo motivo con l'helper comune: l'helper
  prende gli argomenti della frase dai `valori` del motivo, che qui mancano. Il codice d'errore è giusto, ma il
  messaggio all'operatore esce col segnaposto non riempito al posto del numero del preventivo. Nel percorso del verbo
  questo passo parla prima del guard, quindi è il messaggio che l'operatore vede.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — identificativo del preventivo nullo o non positivo (sollevato).
* `E_PREV_ORDINE_GIA_GENERATO` — esiste un ordine vivo nato dal preventivo (motivo, non sollevato qui).
* `E_PREV_ANNULLA_COMMESSA_EMESSA` — righe già emesse in commessa (motivo, non sollevato qui).

---

### Test

* `db/pgtap/vendite/test-sorgente-testate-ordini-contratti-v1.sql` — il preventivo con un ordine vivo nato da lui,
  riconosciuto dalla provenienza, non si annulla.
* `db/pgtap/vendite/test-preventivo-stati-dal-vocabolario-v1.sql` — il guard dell'annullamento scatta sullo stato che
  il vocabolario marca abortito, e solleva il motivo dell'ordine già generato.
* `db/pgtap/script/test-capability-motivi-e-nessuna-azione-v1.sql` — l'azione della capability è accesa esattamente
  quando la funzione non ha motivi.

---

### Note di migrazione

* 2026-08-04 — assorbe il controllo delle righe emesse in commessa, che prima viveva dentro la porta dei passaggi di
  stato `vendite.fn_cambia_stato_preventivo`.
* 2026-08-10 — gli ordini annullati smettono di contare.
* 2026-08-21 — il primo motivo non era mai scattato: cercava l'ordine su una colonna che allora nessuno scriveva, mentre
  il legame vero stava nella coppia `documento_origine_tipo` / `documento_origine_id`. Passa a quella coppia.
* 2026-08-26 — si ritira il motivo `E_PREV_GIA_IN_COMMESSA` («il preventivo è entrato in commessa, anche se nulla è
  ancora uscito»): esisteva perché il push non si poteva disfare, e ora le righe non emesse si ritirano all'annullo. Il
  codice resta a catalogo con `obsoleto_dal`. Lo stesso giorno il conteggio delle righe emesse passa a
  `script.fn_check_sorgente_chiudibile`, sulla provenienza dichiarata invece che su un prefisso del `segment_key`.
* 2026-10-12 — il ritiro dei legami chiede prima questa check, così chi annulla non conferma un ritiro che il cambio di
  stato rifiuterebbe comunque.
* 2026-11-06 — l'ordine nato dal preventivo si cerca dalla sua provenienza del modello: le colonne `sorgente_*`
  dell'ordine diventano la sua provenienza, e la coppia parallela `documento_origine_*` si ritira.

---

{% include-markdown "signature-core.md" %}
