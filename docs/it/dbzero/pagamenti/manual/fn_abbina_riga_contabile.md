## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_abbina_riga_contabile`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga, con fattura, cliente, rata e forzatura
> * [pagamenti.transizioni_stati_contabile_riga](/dbzero/pagamenti/tabelle/transizioni_stati_contabile_riga) — da quali stati si arriva ad `ABBINATA`
> * [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze) — la rata, facoltativa
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_cambia_stato_riga_contabile](/dbzero/pagamenti/funzioni/fn_cambia_stato_riga_contabile) — le decisioni che non sono l'abbinamento
> * [pagamenti.fn_get_cliente_fattura_da_abbinare](/dbzero/pagamenti/funzioni/fn_get_cliente_fattura_da_abbinare) — il cliente della fattura, nel perimetro
> * [pagamenti.fn_prendi_riga_contabile](/dbzero/pagamenti/funzioni/fn_prendi_riga_contabile) — la riga bloccata e nel perimetro
> * [script.fn_check_riga_contabile_lavorabile](/dbzero/script/funzioni/fn_check_riga_contabile_lavorabile) — se la riga si lavora
> * [pagamenti.trgfn_vendite_contabili_righe_guard_rata](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_rata) — coerenza della rata e capienza
> * [pagamenti.trgfn_vendite_contabili_righe_guard_cliente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_cliente) — il cliente è quello della fattura
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il percorso della riga

---

### 🎯 Scopo Principale

È il gesto «questa riga è di questa fattura», e se serve di una sua rata. Scrive insieme la
destinazione e lo stato `ABBINATA`, perché sono lo stesso gesto; rende l'id della riga.

È anche la strada quando il cliente non si è riconosciuto da solo: vale per le righe di una
distinta compilata a mano e per quelle arrivate da un file.

---

### ⭐ Il cliente non si riceve

È quello della fattura, riletto a ogni abbinamento. Se la fattura, ancora in bozza, ha cambiato
cliente, abbinare di nuovo la riga la rimette a posto.

---

### La forzatura è quella di questa chiamata

Se l'importo non ci sta (sulla rata, o sul documento quando la rata non è indicata) il verbo si
ferma con `E_RIGA_CONTABILE_CAPIENZA_SUPERATA`. Il secondo tentativo con `p_forzata` passa e resta
scritto, col motivo se c'è. Riabbinare senza ridichiarare la forzatura la toglie: la conferma data
per una fattura non copre un'altra.

---

### Che cosa non si abbina a mano

Le righe prodotte dal sistema (fondo fattura, rimborso, compensazione) dicono ciò che dice il loro
atto: si registrano come sono e, se serve, si ripensano dopo. Lo dice
[fn_check_riga_contabile_lavorabile](/dbzero/script/funzioni/fn_check_riga_contabile_lavorabile).

Sotto una distinta **validata** si abbina ancora: è una decisione, non un cambio del contenuto.

---

### 🔐 Chi la esegue

È un verbo: `SECURITY DEFINER` col `search_path` fissato, eseguibile dall'applicazione e non da
`PUBLIC`.

* **Il permesso** è la prima riga: il livello `TUTTO` sull'area `pagamenti`. Sotto il livello, o
  senza utente in sessione, `E_PERMESSO_NEGATO`.
* **Le porte «GUC + proprietario»** (`zeroerp.allow_contabile_riga_delete_override`,
  `zeroerp.maintenance_reset_lotto_draft`) si spengono in entrata.
* **Il perimetro** lo rimette la funzione, perché il proprietario non è filtrato dalla row
  security: la riga si prende con
  [fn_prendi_riga_contabile](/dbzero/pagamenti/funzioni/fn_prendi_riga_contabile),
  che la blocca con la sua distinta e la giudica sul perimetro di chi agisce. Una riga che non
  esiste, una eliminata e una fuori perimetro rispondono allo stesso modo.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha il livello `TUTTO` sull'area `pagamenti`.
* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` — manca la fattura, o c'è un motivo senza la forzatura
  (tecnico).
* `E_RIGA_CONTABILE_NON_TROVATA` — la riga non esiste, è stata eliminata o è fuori dal perimetro.
* Il primo motivo di [fn_check_riga_contabile_lavorabile](/dbzero/script/funzioni/fn_check_riga_contabile_lavorabile):
  `E_RIGA_CONTABILE_DISTINTA_REGISTRATA`, `E_RIGA_CONTABILE_DISTINTA_ANNULLATA`,
  `E_RIGA_CONTABILE_DISTINTA_GENERATA`.
* `E_FATTURA_NON_TROVATA` — la fattura non esiste o è fuori dal perimetro.
* `E_CONTABILE_STATO_NON_CONFIGURATO` — il catalogo non ha lo stato `ABBINATA` (tecnico).
* Dai trigger: `E_RIGA_CONTABILE_TRANSIZIONE_NON_AMMESSA`, `E_RIGA_CONTABILE_RATA_INCOERENTE`,
  `E_RIGA_CONTABILE_CAPIENZA_SUPERATA`.

---

### Test

* `db/pgtap/pagamenti/test-righe-contabili-verbi-v1.sql` — abbinamento e cliente
  ricavato, capienza sulla rata e sul documento, forzatura che cade riabbinando, distinta generata.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — eseguibile dall'applicazione, non da
  `PUBLIC`.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, giro 3.

---

{% include-markdown "signature-core.md" %}
