## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_modifica_riga_contabile`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga che si corregge
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_abbina_riga_contabile](/dbzero/pagamenti/funzioni/fn_abbina_riga_contabile) — la destinazione, che qui non si corregge
> * [pagamenti.fn_cambia_stato_riga_contabile](/dbzero/pagamenti/funzioni/fn_cambia_stato_riga_contabile) — le altre decisioni
> * [pagamenti.fn_prendi_riga_contabile](/dbzero/pagamenti/funzioni/fn_prendi_riga_contabile) — la riga bloccata e nel perimetro
> * [script.fn_check_riga_contabile_modificabile](/dbzero/script/funzioni/fn_check_riga_contabile_modificabile) — se i fatti si correggono
> * [pagamenti.trgfn_vendite_contabili_righe_guard_rata](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_rata) — la capienza, che si chiede di nuovo
> * [pagamenti.trgfn_vendite_contabili_righe_guard_contenuto](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_contenuto) — i fatti fermi sotto una validata
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il percorso della riga

---

### 🎯 Scopo Principale

È il gesto «correggi la riga». Riceve la riga e, in `p_dati`, il delta sui **fatti**: `importo`,
`riferimento_ente`, `data_pagamento`, `data_valuta`, `data_operazione`, `motivo_sospeso`. Le
colonne assenti restano come sono; rende l'id.

La destinazione non si corregge qui: dire di quale fattura è il denaro è una decisione, e ha il
suo verbo, [fn_abbina_riga_contabile](/dbzero/pagamenti/funzioni/fn_abbina_riga_contabile).

---

### ⭐ La forzatura vale per la scrittura che la dichiara

`forzata` e `motivo_forzatura` si possono mandare insieme all'importo. Chi ha confermato un
importo fuori capienza ha confermato **quell'importo**: se cambia e la forzatura non si
ridichiara, quella di prima cade e la capienza si chiede di nuovo. Una correzione che non tocca
l'importo, come il riferimento, lascia la forzatura dov'è.

Si forza solo una riga abbinata, e un motivo vuole la forzatura: altrimenti è una chiamata non
valida. Un motivo vuoto o di soli spazi vale come non mandato.

---

### ⭐ Solo su una distinta compilata a mano, e in bozza

Lo dice [fn_check_riga_contabile_modificabile](/dbzero/script/funzioni/fn_check_riga_contabile_modificabile),
la stessa check che spegne «Correggi» a video:

* sotto una **validata** i fatti sono fermi (`E_RIGA_CONTABILE_DISTINTA_VALIDATA`): si riporta la
  distinta in bozza, si corregge e si valida di nuovo;
* una riga **arrivata da un file** resta quella del file (`E_RIGA_CONTABILE_DISTINTA_NON_MANUALE`): la
  si abbina, si sospende o si scarta;
* una riga **prodotta dal sistema** dice ciò che dice il suo atto
  (`E_RIGA_CONTABILE_DISTINTA_GENERATA`).

Dove i fatti sono fermi, il motivo di una sospensione si cambia ancora con
[fn_cambia_stato_riga_contabile](/dbzero/pagamenti/funzioni/fn_cambia_stato_riga_contabile), chiedendo
lo stato che la riga ha già.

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
* `E_CAMPO_NON_AMMESSO` — `p_dati` nomina un campo che qui non si corregge.
* `E_RIGA_CONTABILE_NON_TROVATA` — la riga non esiste, è stata eliminata o è fuori dal perimetro.
* Il primo motivo di [fn_check_riga_contabile_modificabile](/dbzero/script/funzioni/fn_check_riga_contabile_modificabile):
  `E_RIGA_CONTABILE_DISTINTA_REGISTRATA`, `E_RIGA_CONTABILE_DISTINTA_ANNULLATA`,
  `E_RIGA_CONTABILE_DISTINTA_GENERATA`, `E_RIGA_CONTABILE_DISTINTA_NON_MANUALE`,
  `E_RIGA_CONTABILE_DISTINTA_VALIDATA`.
* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` — la forzatura su una riga non abbinata, o un motivo senza la
  forzatura (tecnico).
* Dai trigger: `E_RIGA_CONTABILE_CAPIENZA_SUPERATA`.

---

### Test

* `db/pgtap/pagamenti/test-righe-contabili-verbi-v1.sql` — la correzione dei fatti, la
  forzatura che cade quando cambia l'importo, i rifiuti.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — eseguibile dall'applicazione, non da
  `PUBLIC`.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, giro 3.

---

{% include-markdown "signature-core.md" %}
