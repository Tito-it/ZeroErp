## 📘 Documentazione Concettuale – Funzione `vendite.fn_list_lotto_segnalazioni`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_log](/dbzero/vendite/tabelle/fatture_log) — le segnalazioni delle fatture del lotto
> * [vendite.fatturazione_lotti_log](/dbzero/vendite/tabelle/fatturazione_lotti_log) — le segnalazioni del lotto
> * [vendite.event_log](/dbzero/vendite/tabelle/event_log) — l'inizio di ogni corsa
>
> Approfondimento viste:
>
> * [vendite.vw_lotti_segnalazioni_summary](/dbzero/vendite/views/vw_lotti_segnalazioni_summary) — i conteggi e il verdetto «fermo»
> * [vendite.vw_lotti_gruppi_azioni](/dbzero/vendite/views/vw_lotti_gruppi_azioni) — se il documento della riga si può togliere dal giro
>
> Approfondimento funzioni:
>
> * [vendite.fn_escludi_documento_da_giro](/dbzero/vendite/funzioni/fn_escludi_documento_da_giro) — l'azione che usa la chiave del documento
> * [vendite.fn_get_gruppo_fatturabile_riferimento](/dbzero/vendite/funzioni/fn_get_gruppo_fatturabile_riferimento) — dalla chiave al nome leggibile, e al suo ordine
>
> Guide:
>
> * [Messaggi di errore e generazione log](/guide/Messaggi-di-Errore-e-Generazione-Log) — i registri e chi li legge

---

### 🎯 Scopo Principale

Elenca le segnalazioni di un lotto in una lista sola, paginata e ordinabile, mettendo insieme quelle delle sue fatture e
quelle del lotto. È la scheda delle critiche.

---

### Due registri, una lista

| Origine | Da dove viene | Che cosa porta |
| --- | --- | --- |
| `FATTURA` | il registro delle fatture del lotto | il cliente, l'importo, il bersaglio su cui agire |
| `LOTTO` | il giornale del lotto | la fase, il documento e il suo riferimento |

Metà delle colonne è vuota su metà delle righe, per costruzione. Gli identificativi dei due registri possono coincidere:
la riga si riconosce dalla coppia origine e id, che è `riga_key`.

Il nome del cliente si legge dalla fotografia sulla fattura, non dall'anagrafica: l'anagrafica ha un perimetro suo, e il
nome sparirebbe per una ragione che con la segnalazione non c'entra. Se la fattura non ha ancora la fotografia del nome
si ripiega sul codice del conto.

---

### ⭐ La chiave per il pulsante, il riferimento per la persona

`gruppo_key` è la chiave del documento: serve a «togli dal giro». `riferimento` è la stessa cosa leggibile: il numero del
documento, o il codice della commessa per un documento che un numero non ce l'ha. La commessa è quella che la riga
dichiara; se non la dichiara, quella delle altre righe dello stesso documento nello stesso lotto, purché sia una sola.

Sono vuoti tutti e due, e non è un buco:

* sulle righe di **fattura**: una bozza può coprire più documenti, e sceglierne uno sarebbe una scommessa;
* sulle critiche **del giro** (un emittente non risolto, una configurazione mancante): un documento non ce l'hanno.

---

### Il bersaglio

Sulle righe di fattura `target` porta gli oggetti su cui agire, così come li ha scritti chi ha segnalato. ⛔ Non si
traducono: devono restare identici a quelli che arrivano con un errore, perché a video li risolve lo stesso meccanismo.
Dove non c'è bersaglio non c'è pulsante.

---

### L'ultima corsa

Ogni avvio della pipeline lascia un evento nel giornale degli eventi. `job_corrente` dice se la segnalazione è nata
dall'ultimo avvio in poi. Un lotto mai avviato non ha una corsa precedente da cui distinguersi, e tutto conta come
corrente.

Chi chiede solo l'ultima corsa riceve anche **quante righe restano fuori** dalla finestra: senza, una critica viva di una
corsa precedente sparirebbe senza che nessuno lo sappia.

---

### L'ordine

Le colonne ordinabili sono un elenco chiuso. Messaggio e segno di ritiro non ci sono, perché la lista a video non li offre.

* Senza indicazioni si ordina per **gravità**: critiche, avvisi, informazioni. Conta la gravità, non la lettera del
  livello.
* I vuoti stanno **in fondo nei due versi**: «per importo, dal più grande» non comincia dalle righe di lotto, che un
  importo non ce l'hanno.
* ⛔ Per **riferimento** è il contrario: le righe senza riferimento stanno **in testa nei due versi**. Fra loro ci sono
  le critiche del giro, quelle che bloccano e che non si possono togliere. In coda a una lista paginata l'operatore
  toglierebbe i documenti uno per uno e il lotto non ripartirebbe lo stesso, per una riga che non ha mai visto.
* Il riferimento si ordina per tipo di documento, poi per anno, serie e progressivo del registro, e solo alla fine per il
  testo: il testo da solo metterebbe 1000 prima di 999.
* A parità, la più recente prima.

---

### ⭐ Un valore sbagliato solleva, non filtra a vuoto

Un'origine, un livello o una colonna d'ordine fuori vocabolario si rifiutano. Una lista vuota si legge come «non c'è
niente», e il difetto si travestirebbe da dato. Per la stessa ragione un lotto che chi chiede non vede solleva, invece di
rispondere zero righe.

Le segnalazioni ritirate sono fuori dalla lista se non le si chiede. La pagina ha un massimo di 500 righe: un numero più
grande si riduce, senza errore. Un verso d'ordine che non è «crescente» vale decrescente.

---

### ⚠️ Che cosa oggi non copre

* **Il lotto che non si vede ha la frase sbagliata.** Un lotto inesistente o fuori dal perimetro risponde
  `E_VALORE_MANCANTE`, la cui frase invita a indicare un valore obbligatorio. Il fatto è un altro: il lotto non esiste, o
  non è di chi chiede. Le funzioni vicine usano `E_LOTTO_NON_TROVATO` (LF-4).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto non indicato o non positivo; origine, livello o colonna d'ordine fuori vocabolario.
* `E_VALORE_MANCANTE` — il lotto non esiste o chi chiede non lo vede (vedi sopra).

---

### Test

* `db/pgtap/vendite/test-fn-list-lotto-segnalazioni.sql` — l'unione, i filtri, l'ordine, il bersaglio, il lotto non
  visibile.
* `db/pgtap/vendite/test-fn-list-lotto-segnalazioni-job.sql` — l'ultima corsa e le righe che restano fuori.
* `db/pgtap/vendite/test-riferimento-gruppo-fatturabile-v1.sql` — il riferimento, e le critiche del giro in testa.
* `db/pgtap/vendite/test-progressivo-liste-miste-v1.sql` — l'ordine per progressivo.

---

{% include-markdown "signature-core.md" %}
