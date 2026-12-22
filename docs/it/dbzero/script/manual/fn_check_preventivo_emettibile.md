## 📘 Documentazione Concettuale – Funzione `script.fn_check_preventivo_emettibile`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — le righe su cui si cerca quella senza aliquota
> * [vendite.preventivi_riepiloghi_iva](/dbzero/vendite/tabelle/preventivi_riepiloghi_iva) — il riepilogo che la riga senza aliquota sporcherebbe
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_preventivi_guard_transizione](/dbzero/vendite/funzioni/trgfn_preventivi_guard_transizione) — il guard che, entrando nello stato di emissione, solleva il primo motivo
> * [script.fn_available_actions_preventivo](/dbzero/script/funzioni/fn_available_actions_preventivo) — la capability che spegne «Emetti» e mostra il motivo
> * [vendite.fn_ricalcola_riepilogo_iva_preventivo](/dbzero/vendite/funzioni/fn_ricalcola_riepilogo_iva_preventivo) — il consumatore da cui è preso il perimetro delle righe
> * [script.fn_check_prezzi_autorizzati](/dbzero/script/funzioni/fn_check_prezzi_autorizzati) — il building block dei prezzi non autorizzati
> * [script.fn_check_indirizzi_documento_cliente](/dbzero/script/funzioni/fn_check_indirizzi_documento_cliente) — gli indirizzi che non sono del cliente
> * [script.fn_check_preventivo_accettabile](/dbzero/script/funzioni/fn_check_preventivo_accettabile) — la gemella dell'accettazione
> * [script.fn_check_ordine_confermabile](/dbzero/script/funzioni/fn_check_ordine_confermabile) — lo stesso cancello dell'aliquota sull'ordine
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — stati, transizioni e prezzi del preventivo
> * [IVA, il risolutore di riga](/guide/iva-risolutore-di-riga) — da dove arriva l'aliquota della riga

---

### 🎯 Scopo Principale

Elenca i motivi che impediscono di emettere un preventivo; se si può emettere, risponde con un elenco vuoto.

La leggono il guard di transizione, che entrando nello stato di emissione solleva il primo motivo, e la capability del
preventivo, che spegne «Emetti» e mostra lo stesso motivo: senza la seconda l'operatore vedrebbe un pulsante acceso e
prenderebbe un errore al click.

---

### I motivi, in ordine

| Ordine | Motivo | Codice |
| --- | --- | --- |
| 1 | Una riga attiva, con quantità e prezzo, non porta l'aliquota | `E_PREV_RIGA_IVA_MANCANTE` |
| 2 | Un prezzo in attesa di approvazione o rifiutato, su righe o componenti attivi | i codici di `script.fn_check_prezzi_autorizzati` |
| 3 | Un indirizzo d'anagrafica che non è del cliente del preventivo | i codici di `script.fn_check_indirizzi_documento_cliente` |
| 4 | La validità è già finita | `E_PREV_EMISSIONE_VALIDITA_SCADUTA` |

I motivi dell'aliquota e della validità portano nei `valori` il numero del preventivo e, rispettivamente, la
descrizione della riga o la data: sono gli argomenti della frase del messaggio.

---

### ⭐ Il perimetro delle righe è quello del riepilogo IVA

Il ricalcolo del riepilogo IVA del preventivo somma le righe attive con quantità positiva, e a una riga senza aliquota
dà imposta zero: finirebbe nel riepilogo con l'imponibile pieno e nessuna imposta. Questa funzione cerca la riga senza
aliquota con lo **stesso** perimetro, né più largo, che bloccherebbe preventivi sani, né più stretto, che lascerebbe
passare il difetto.

Due differenze dalla gemella sull'ordine non vanno copiate a occhio:

* sul preventivo la quantità può mancare e non ha un vincolo di positività: il filtro sulla quantità positiva serve
  davvero, altrimenti una riga che nel riepilogo non entra mai bloccherebbe l'emissione;
* anche «attivo» può mancare: la riga conta solo se è attiva in modo esplicito, come per il riepilogo.

La riga nominata è la prima nell'ordine del documento, e la frase dice la sua descrizione, che l'operatore riconosce;
l'identificativo resta nel dettaglio, per chi diagnostica.

---

### La validità già finita

Un preventivo che arriva al cliente già scaduto non si potrebbe accettare, e il job delle scadenze lo chiuderebbe la
notte dopo. «Valido al» è l'ultimo giorno valido e senza data il preventivo non scade: lo stesso confronto
dell'accettazione e del job, da `script.fn_validita_finita`.

Il motivo porta il campo `validita_al`: in bozza la data si corregge sullo stesso documento, e il frontend accende quel
campo. La data si legge dalla tabella, come gli altri motivi della testata: il passaggio di stato scrive la sola colonna
dello stato, quindi la riga in tabella ha già la data che conta.

---

### ⚠️ Il perimetro è qualunque ingresso nell'emissione

Il guard la chiama quando la destinazione è lo stato che il vocabolario dichiara di emissione, non su una coppia di
stati cablata: una strada nuova verso l'emissione nasce già coperta.

Il preventivo senza righe attive non è un motivo di questa funzione: lo ferma lo stesso guard, prima di chiamarla, con
un codice suo.

---

### Elenca, non rifiuta

La funzione non scrive e non solleva errori di dominio: a rifiutare è il guard. Un preventivo che non esiste non ha
motivi, e decide il chiamante; un identificativo mancante o non positivo è un errore di programmazione e solleva.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — identificativo del preventivo nullo o non positivo (sollevato).
* `E_PREV_RIGA_IVA_MANCANTE`, `E_DOC_PREZZO_PENDENTE`, `E_DOC_PREZZO_RIFIUTATO`, `E_INDIRIZZO_DOC_NON_DEL_CLIENTE`,
  `E_PREV_EMISSIONE_VALIDITA_SCADUTA` — non li solleva: sono i codici che porta nei motivi.

---

### Test

* `db/pgtap/vendite/test-preventivi-guard-emissione-iva.sql` — la riga senza aliquota ferma l'emissione.
* `db/pgtap/vendite/test-indirizzi-documento-seguono-cliente-v1.sql` — l'indirizzo che non è del cliente.
* `db/pgtap/vendite/test-preventivo-scadenza-v1.sql` — la validità già finita, col campo da correggere.

---

### Note di migrazione

* 2026-08-29 — nasce col motivo dell'aliquota, terzo cancello «una riga valorizzata porta l'aliquota» dopo bolla e
  ordine. Fino ad allora una riga senza aliquota non si salvava nemmeno: il ricalcolo del riepilogo chiamava il
  risolutore dell'aliquota senza guardia, e quello sollevava un errore che nominava un parametro interno. Lo stesso
  giorno il ricalcolo riceve la guardia, e questa funzione diventa la rete.
* 2026-09-09 — i motivi portano i `valori` della frase: il codice e il messaggio escono dallo stesso posto.
* 2026-09-24 — i prezzi non autorizzati, dal building block comune ai documenti di vendita.
* 2026-10-11 — gli indirizzi che non sono del cliente.
* 2026-10-25 — la regola «almeno una riga attiva» passa dalla porta dei passaggi di stato al guard di transizione.
* 2026-10-31 — la validità già finita.
* 2026-12-08 — la riga senza aliquota nominata è la prima per numero di riga, ora che le righe del preventivo lo
  hanno.
* 2026-12-22 — il confronto della validità si legge da `script.fn_validita_finita`; nessuna decisione cambia.

---

{% include-markdown "signature-core.md" %}
