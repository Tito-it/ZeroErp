## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_cambia_stato_distinta`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta di cui cambia lo stato
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — il catalogo da cui legge lo stato voluto
> * [pagamenti.transizioni_stati_contabile](/dbzero/pagamenti/tabelle/transizioni_stati_contabile) — la matrice dei passaggi
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_posta_contabile](/dbzero/pagamenti/funzioni/fn_posta_contabile) — la registrazione, l'unica strada verso `CHIUSA`
> * [pagamenti.trgfn_vendite_contabili_guard_transizione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_transizione) — i passaggi ammessi
> * [pagamenti.trgfn_vendite_contabili_guard_validazione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_validazione) — le condizioni della validazione, della riapertura e dell'annullo
> * [pagamenti.trgfn_vendite_contabili_guard_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_finale) — la distinta ferma in uno stato finale
> * [script.fn_guard_livello_area](/dbzero/script/funzioni/fn_guard_livello_area) — il permesso in prima riga
>
> Approfondimento guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il giro della distinta

---

### 🎯 Scopo Principale

Sono i gesti «valida», «riapri» e «annulla» della distinta contabile. Riceve l'id della
distinta e lo stato voluto per `codice_interno` (`VALIDATA`, `BOZZA`, `ANNULLATA`), e scrive
il passaggio. Non rende niente.

---

### ⛔ `CHIUSA` non si chiede

Una distinta si chiude registrandola, con
[fn_posta_contabile](/dbzero/pagamenti/funzioni/fn_posta_contabile). Chiedere `CHIUSA` a
questo verbo, o chiedere uno stato che il catalogo non ha attivo, lo fa solo un chiamante
rotto: `E_PAGAMENTI_CHIAMATA_NON_VALIDA`.

---

### Il passaggio lo giudica la tabella

Il verbo non ricopia le regole dei passaggi: scrive lo stato, e lo giudicano i trigger della
testata, coi loro codici.

* la **matrice** dice se il passaggio esiste (`E_CONTABILE_TRANSIZIONE_NON_AMMESSA`). Chiedere
  lo stato che la distinta ha già non è un passaggio: nessun guard lo giudica, e la riga resta
  com'è (si aggiornano solo le colonne d'audit);
* la **validazione** chiede righe lavorate e un totale che quadra;
* la **riapertura** e l'**annullo** sono riservati alla distinta manuale;
* una distinta in uno **stato finale** non cambia più
  ([trgfn_vendite_contabili_guard_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_finale)).

---

### 🔐 Chi la esegue

È un verbo: `SECURITY DEFINER` col `search_path` fissato, eseguibile dall'applicazione e non
da `PUBLIC`.

* **Il permesso** è la prima riga: il livello `TUTTO` sull'area `pagamenti`, lo stesso degli
  altri verbi della distinta. Sotto il livello, o senza utente in sessione, `E_PERMESSO_NEGATO`.
* **Il perimetro** lo rimette la funzione: prende la distinta bloccata e la giudica sul
  perimetro di chi agisce. Una distinta che non esiste e una fuori perimetro rispondono allo
  stesso modo, `E_CONTABILE_NON_TROVATA`.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha il livello `TUTTO` sull'area `pagamenti`.
* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` — si chiede `CHIUSA`, o uno stato che il catalogo non ha
  attivo (tecnico).
* `E_CONTABILE_NON_TROVATA` — la distinta non esiste o è fuori dal perimetro di chi agisce.
* `E_CONTABILE_TRANSIZIONE_NON_AMMESSA` — la matrice non ammette il passaggio.
* i codici della validazione, della riapertura e dell'annullo, e `E_CONTABILE_FINALE_IMMUTABILE`.

---

### Test

* `db/pgtap/pagamenti/test-distinta-giro-2a-v1.sql` — chiedere `CHIUSA` o uno stato che non
  c'è; la validazione; la riapertura e l'annullo; l'operatore di un'altra azienda che riceve
  `E_CONTABILE_NON_TROVATA`.

---

### Note di migrazione

* 2026-12-14 — nasce. Fino ad allora l'applicazione cambiava lo stato aggiornando
  direttamente la testata; lo stesso giorno perde la scrittura della testata.

---

{% include-markdown "signature-core.md" %}
