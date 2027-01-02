## 📘 Documentazione Concettuale – Funzione `vendite.fn_applica_cancellazione_fondo_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — l'atto che si cancella
> * [vendite.fatture_fondi_fattura](/dbzero/vendite/tabelle/fatture_fondi_fattura) — il fondo applicato alla fattura figlia
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — le righe contabili nate dall'atto
>
> Approfondimento funzioni:
>
> * [vendite.fn_check_fondo_cancellabile](/dbzero/vendite/funzioni/fn_check_fondo_cancellabile) — il criterio, che sta altrove
> * [vendite.fn_cancella_fondo_fattura](/dbzero/vendite/funzioni/fn_cancella_fondo_fattura) — chiamante: il gesto «cancella il fondo», con `governa_fondo_fattura`
> * [pagamenti.fn_annulla_sistemazione](/dbzero/pagamenti/funzioni/fn_annulla_sistemazione) — chiamante: l'annullo del riporto, col livello sull'area `pagamenti`
> * [vendite.fn_reset_fondi_fattura](/dbzero/vendite/funzioni/fn_reset_fondi_fattura) — chiamante: il reset dei fondi, quando una fattura si svuota
> * [vendite.fn_riallinea_figlia_fondo](/dbzero/vendite/funzioni/fn_riallinea_figlia_fondo) — totali e rate della figlia, che rifà chi chiama
> * [pagamenti.trgfn_vendite_contabili_righe_guard_contenuto](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_contenuto) — il guard delle righe contabili, di cui apre la porta
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — chi decide su un fondo, e come
> * [Architettura permessi](/guide/architettura-permessi-e-autorizzazioni) — l'app esegue i verbi, non le primitive

---

### 🎯 Scopo Principale

La **primitiva** del gesto «cancella il fondo»: cancella un atto di fondo fattura **che non è
ancora diventato un fatto**, oppure **rifiuta, dicendo perché**. Non chiede permessi: lo fa chi
la chiama.

---

### Chi la chiama, e con quale permesso

È riservata al proprietario: l'applicazione non la può eseguire. Ci si arriva da tre strade, e
ognuna ha chiesto il suo permesso prima di chiamarla:

| Chi la chiama | Il permesso |
| --- | --- |
| [`vendite.fn_cancella_fondo_fattura`](/dbzero/vendite/funzioni/fn_cancella_fondo_fattura), il gesto dell'elenco «Fondi da decidere» | l'azione `governa_fondo_fattura` |
| [`pagamenti.fn_annulla_sistemazione`](/dbzero/pagamenti/funzioni/fn_annulla_sistemazione), sul riporto confermato | il livello `TUTTO` sull'area `pagamenti` |
| [`vendite.fn_reset_fondi_fattura`](/dbzero/vendite/funzioni/fn_reset_fondi_fattura), quando una fattura si svuota (pulizia, recupero del numero, correzione) | il permesso del verbo che svuota |

⭐ È il motivo per cui la primitiva esiste: se il permesso stesse qui, chi annulla una sistemazione
dovrebbe avere anche `governa_fondo_fattura`.

**Il perimetro.** Gira come proprietario, fuori dalla row security, quindi il perimetro lo rimette
lei, una volta, sull'atto: l'azienda dell'atto dev'essere fra quelle di chi agisce. Fuori dal
perimetro l'atto «non c'è» (`E_FONDO_NON_TROVATO`, la stessa risposta di un atto inesistente).
Tutto il resto discende dall'atto.

---

### ⭐ Si cancella, non si annulla

Un atto che non è mai diventato un fatto non lascia una riga di registro: lascia il posto vuoto che
aveva prima. `ANNULLATO` resta per l'atto che qualcosa ha tolto di mezzo e che deve dire il perché.

---

### Il criterio non è qui

Sta in [`vendite.fn_check_fondo_cancellabile`](/dbzero/vendite/funzioni/fn_check_fondo_cancellabile),
che la primitiva legge **una volta sola** e mappa su quattro codici:

| Motivo del criterio | Codice sollevato | Che cosa dice all'operatore |
| --- | --- | --- |
| `ATTO_NON_TROVATO` | `E_FONDO_NON_TROVATO` | non esiste, o non è tuo: indistinguibili di proposito |
| `ATTO_ESEGUITO` · `RIGA_REGISTRATA` · `CONTABILE_CHIUSA` | `E_FONDO_NON_CANCELLABILE` | il trasferimento è registrato, o la sua distinta è chiusa; il motivo preciso viaggia nel contesto |
| `FIGLIA_CONGELATA` | `E_FONDO_FIGLIA_CONGELATA` | la fattura che lo ha ricevuto non è più modificabile |
| `SISTEMAZIONE_ATTIVA` | `E_FONDO_TRATTENUTO_DA_SISTEMAZIONE` | **si disfa annullando la sistemazione**, non da qui |

⚠️ **Il criterio si legge una volta sola.** Leggerlo due volte sulla stessa riga vuol dire
accettare metà condizione e rifiutare l'altra.

⭐ **`E_FONDO_FIGLIA_CONGELATA` non riusa `E_FATTURA_SATELLITE_CONGELATO`.** È la stessa regola
sulla stessa soglia, ma il messaggio esistente riceve il nome della tabella, e lo metterebbe nella
frase che l'operatore legge.

---

### Le tre cancellazioni, nell'ordine che le chiavi esterne impongono

```text
1. pagamenti.vendite_contabili_righe     ← le righe contabili dell'atto
2. vendite.fatture_fondi_fattura         ← il fondo applicato alla figlia
3. vendite.fatture_fondi_fattura_source  ← l'atto
```

Tutte e due le righe si trovano dalla colonna `fondo_source_id`, che nomina l'atto. Fra gli stessi
due documenti possono esserci più atti, e quelli degli altri non si toccano.

Le chiavi esterne verso l'atto non cancellano in cascata, di proposito: cancellare un atto pretende di
aver prima cancellato le sue righe, e una chiave differita nasconderebbe l'ordine invece di dirlo.
⭐ Questa funzione è la **sede unica** dell'ordine per chi cancella un atto. Il sync dei fondi, quando
un fondo cade, toglie le stesse due righe ma tiene l'atto, `ANNULLATO`.

---

### La porta delle righe contabili, sulla riga

Le righe contabili dell'atto stanno sotto una distinta `GENERATA`. Lì il guard del contenuto
([`pagamenti.trgfn_vendite_contabili_righe_guard_contenuto`](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_contenuto))
rifiuta la cancellazione, perché quel controllo è il cestino dell'operatore, e qui non c'è un
operatore. C'è il giro che ha prodotto quelle righe, e che ha già letto il suo criterio.

Per questo la primitiva apre la porta del guard: accende `zeroerp.allow_contabile_riga_delete_override`
con **l'id dell'atto** che sta cancellando, cancella le sue righe, e la richiude subito dopo. Il
guard onora la porta solo sulla cancellazione, solo sulle righe di quell'atto, e solo se chi scrive è il
proprietario della tabella. L'applicazione che accende la GUC da sé non apre niente. In errore la
riporta indietro l'annullamento della transazione.

---

### ⚠️ Che cosa deve sapere chi la chiama

1. **Non ricalcola la fattura figlia.** Dopo la cancellazione totale a pagare e rate della figlia contano
   ancora il fondo. Il gesto e l'annullo del riporto chiamano subito dopo
   [`vendite.fn_riallinea_figlia_fondo`](/dbzero/vendite/funzioni/fn_riallinea_figlia_fondo); il reset no,
   perché la fattura si sta svuotando.
2. **La tabella non è storicizzata**: la cancellazione è definitiva. Per il riporto la traccia resta su
   `pagamenti.sistemazioni`, che diventa `ANNULLATA` **con il motivo**: è il registro a ricordare, non la
   conseguenza. ⛔ Per il fondo `AUTOMATICA` della lista «da decidere» non c'è registro, e non se ne
   inventa uno: quell'atto non ha mai mosso denaro.
3. **Cancellare riapre la rigenerazione automatica.** L'«atto unico» di
   [`vendite.fn_fondo_fattura_proponibile`](/dbzero/vendite/funzioni/fn_fondo_fattura_proponibile) guarda se
   un atto esiste in qualunque stato, quindi il giro successivo ne rifà uno leggendo il residuo di adesso.

---

### Due gesti insieme sullo stesso atto

L'atto si blocca in scrittura prima di leggere il criterio. Senza, due gesti in parallelo arriverebbero
entrambi alle cancellazioni, e il secondo ne farebbe zero dicendo di aver fatto qualcosa.

Il risultato dice quante righe contabili, quanti fondi applicati e quanti atti ha cancellato.

---

### Codici errore

* `E_FONDO_NON_TROVATO` — l'atto non esiste o è fuori dal perimetro di chi agisce.
* `E_FONDO_NON_CANCELLABILE` — atto eseguito, riga registrata o distinta chiusa. Porta alla fattura
  sorgente.
* `E_FONDO_FIGLIA_CONGELATA` — la fattura che ha ricevuto il fondo è oltre la soglia fiscale. Porta alla
  fattura figlia.
* `E_FONDO_TRATTENUTO_DA_SISTEMAZIONE` — una sistemazione trattiene l'atto. Non porta a nessun documento:
  il catalogo dei tipi di entità non ha un codice per le sistemazioni.
* `E_VENDITE_CHIAMATA_NON_VALIDA` — l'id dell'atto manca o non è positivo: è il chiamante a essere rotto.

---

### Test

* `db/pgtap/vendite/test-porta-reset-lotto-e-fondo-v1.sql` — gira come l'applicazione: l'app non
  esegue la primitiva; l'atto di fondo di un'altra azienda risponde `E_FONDO_NON_TROVATO` e resta
  com'era.
* `db/pgtap/vendite/test-fondo-fattura-cancellazione.sql` — il gesto, i rifiuti e le cancellazioni.
* `db/pgtap/pagamenti/test-sistemazioni-giro-4b-v1.sql` — annullare un riporto lascia in piedi il fondo
  di un altro fra gli stessi documenti.

---

### Note di migrazione

* 2026-11-25 — nasce dal corpo di `vendite.fn_cancella_fondo_fattura`, che diventa il verbo pubblico
  col suo permesso. Il perimetro, che prima dava la row security, lo rimette la primitiva sull'atto;
  la porta delle righe contabili passa da un interruttore (`on`) all'id dell'atto
  (brief-db-porte-aperte-dalla-sola-guc).

---

{% include-markdown "signature-core.md" %}
