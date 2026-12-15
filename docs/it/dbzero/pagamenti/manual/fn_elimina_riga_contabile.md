## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_elimina_riga_contabile`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga che si spegne
>
> Approfondimento funzioni:
>
> * [script.fn_check_riga_contabile_eliminabile](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile) — se una riga si elimina, coi motivi
> * [pagamenti.trgfn_vendite_contabili_righe_guard_contenuto](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_contenuto) — il guard che li solleva
> * [pagamenti.fn_prendi_riga_contabile](/dbzero/pagamenti/funzioni/fn_prendi_riga_contabile) — la riga bloccata e nel perimetro
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il percorso della riga

---

### 🎯 Scopo Principale

È il gesto «togli la riga» da una distinta. La riga resta, spenta (`attivo = false`), e nessun
conto la legge più. Rende l'id.

---

### ⭐ Se si elimina non lo dice il verbo

Si toglie una riga solo da una distinta compilata a mano e in bozza. La regola sta in
[fn_check_riga_contabile_eliminabile](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile),
che il guard del contenuto chiama su ogni disattivazione e che le liste mostrano: il verbo non la
ripete.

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
* `E_RIGA_CONTABILE_NON_TROVATA` — la riga non esiste, è stata eliminata o è fuori dal perimetro.
* Dal guard del contenuto, il primo motivo della check: distinta annullata, registrata, non
  compilata a mano, validata.

---

### Test

* `db/pgtap/pagamenti/test-righe-contabili-verbi-v1.sql` — la riga spenta, e il
  rifiuto fuori dalla bozza.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — eseguibile dall'applicazione, non da
  `PUBLIC`.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, giro 3.

---

{% include-markdown "signature-core.md" %}
