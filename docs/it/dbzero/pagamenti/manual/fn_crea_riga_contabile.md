## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_crea_riga_contabile`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga che nasce
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta che la riceve
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — `nascita_ammessa`, in quali stati si nasce
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_abbina_riga_contabile](/dbzero/pagamenti/funzioni/fn_abbina_riga_contabile) — dà una fattura a una riga che è nata senza
> * [pagamenti.fn_modifica_riga_contabile](/dbzero/pagamenti/funzioni/fn_modifica_riga_contabile) — corregge i fatti
> * [pagamenti.fn_elimina_riga_contabile](/dbzero/pagamenti/funzioni/fn_elimina_riga_contabile) — la toglie
> * [pagamenti.fn_get_cliente_fattura_da_abbinare](/dbzero/pagamenti/funzioni/fn_get_cliente_fattura_da_abbinare) — il cliente della fattura, nel perimetro
> * [pagamenti.trgfn_vendite_contabili_righe_guard_rata](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_rata) — rata e capienza
> * [pagamenti.trgfn_vendite_contabili_righe_guard_contenuto](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_contenuto) — si aggiunge solo a una bozza
> * [script.fn_scrivi_riga_da_jsonb](/dbzero/script/funzioni/fn_scrivi_riga_da_jsonb) — la scrittura
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il percorso della riga

---

### 🎯 Scopo Principale

È il gesto «aggiungi una riga» a una distinta compilata a mano. Riceve la distinta e, in
`p_dati`, i campi della riga; rende l'id della riga.

---

### I campi che si ricevono

| Campo | Che cos'è |
| --- | --- |
| `importo` | obbligatorio, col segno, al massimo due decimali |
| `riferimento_ente` | il riferimento esterno |
| `data_pagamento`, `data_valuta`, `data_operazione` | le tre date |
| `motivo_sospeso` | l'annotazione sulla riga |
| `fattura_id`, `scadenza_id` | la destinazione, se già si conosce |
| `forzata`, `motivo_forzatura` | la conferma che l'importo non ci sta, e perché |

Un campo diverso è `E_CAMPO_NON_AMMESSO`. Un campo nullo vale come un campo non mandato, e
così un `motivo_forzatura` vuoto o di soli spazi.

---

### ⭐ Lo stato e il cliente li decide il verbo

* **Lo stato** dipende dalla destinazione: con la fattura la riga nasce `ABBINATA`, senza nasce
  `DA_ABBINARE`.
* **Il cliente** è quello della fattura.

Nessuno dei due si riceve. La rata e la forzatura parlano della fattura, quindi senza fattura sono
una chiamata non valida; così un motivo di forzatura senza la forzatura.

---

### Solo su una distinta compilata a mano

Le righe di una distinta arrivata da un file o prodotta dal sistema le scrive chi la produce:
`E_RIGA_CONTABILE_DISTINTA_NON_MANUALE`. Che la manuale sia ancora in bozza lo dicono i guard
della tabella, coi loro codici; lo stesso per rata e capienza.

---

### 🔐 Chi la esegue

È un verbo: `SECURITY DEFINER` col `search_path` fissato, eseguibile dall'applicazione e non da
`PUBLIC`.

* **Il permesso** è la prima riga: il livello `TUTTO` sull'area `pagamenti`. Sotto il livello, o
  senza utente in sessione, `E_PERMESSO_NEGATO`.
* **Le porte «GUC + proprietario»** (`zeroerp.allow_contabile_riga_delete_override`,
  `zeroerp.maintenance_reset_lotto_draft`) si spengono in entrata.
* **Il perimetro** lo rimette la funzione, perché il proprietario non è filtrato dalla row
  security: la distinta si prende bloccata e si giudica sul perimetro di chi agisce. Una
  distinta che non esiste e una fuori perimetro rispondono allo stesso modo.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha il livello `TUTTO` sull'area `pagamenti`.
* `E_CAMPO_NON_AMMESSO` — `p_dati` nomina un campo che l'operatore non compila.
* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` — manca l'importo, o rata e forzatura senza fattura, o il
  motivo senza la forzatura (tecnico).
* `E_CONTABILE_NON_TROVATA` — la distinta non esiste o è fuori dal perimetro.
* `E_RIGA_CONTABILE_DISTINTA_NON_MANUALE` — la distinta non è compilata a mano.
* `E_FATTURA_NON_TROVATA` — la fattura non esiste o è fuori dal perimetro.
* `E_CONTABILE_STATO_NON_CONFIGURATO` — il catalogo non ha lo stato di nascita (tecnico).
* Dai trigger: `E_RIGA_CONTABILE_DISTINTA_VALIDATA`, `E_RIGA_CONTABILE_RATA_INCOERENTE`,
  `E_RIGA_CONTABILE_CAPIENZA_SUPERATA`.

---

### Test

* `db/pgtap/pagamenti/test-righe-contabili-verbi-v1.sql` — la nascita con e senza
  fattura, il cliente ricavato, i rifiuti.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — eseguibile dall'applicazione, non da
  `PUBLIC`.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, giro 3. Fino ad allora la riga la
  inseriva l'applicazione, che ne sceglieva stato e cliente.

---

{% include-markdown "signature-core.md" %}
