## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_check_decisione_iscrizione`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni) — la domanda, la sua azienda e il suo stato
>
> Approfondimento viste:
>
> * [anagrafiche.vw_iscrizioni_azioni](/dbzero/anagrafiche/views/vw_iscrizioni_azioni) — la lista che la legge, riga per riga
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_approva_iscrizione](/dbzero/anagrafiche/funzioni/fn_approva_iscrizione) · [anagrafiche.fn_rifiuta_iscrizione](/dbzero/anagrafiche/funzioni/fn_rifiuta_iscrizione) — i verbi che ne sollevano il primo motivo
> * [script.fn_get_ba_nuovo_emittente_sr_id](/dbzero/script/funzioni/fn_get_ba_nuovo_emittente_sr_id) — l'azienda di chi agisce
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — l'operatore e le domande in richiesta

---

### 🎯 Scopo Principale

`anagrafiche.fn_check_decisione_iscrizione` dice i motivi per cui l'utente di sessione non può approvare né
rifiutare una domanda d'iscrizione; un elenco vuoto vuol dire che può.

---

### Due motivi, in quest'ordine

1. `ALTRA_AZIENDA` (`E_ISCRIZIONE_ALTRA_AZIENDA`): la domanda è di un'azienda diversa da quella su cui lavora chi
   agisce, cioè l'azienda che riceverebbe il conto del cliente nuovo.
2. `NON_IN_RICHIESTA` (`E_ISCRIZIONE_NON_IN_RICHIESTA`): la domanda non aspetta un operatore.

Ogni motivo porta la sua chiave di traduzione e nessun valore da comporre nella frase.

---

### Che cosa non giudica

* **Il permesso.** Il livello `TUTTO` sul cliente, e per l'approvazione sull'indirizzo e sul contatto, lo
  giudicano i verbi: è un permesso, non una regola della domanda.
* **La domanda che non c'è.** Risponde un elenco vuoto, e decide chi chiama: i verbi rispondono
  `E_ISCRIZIONE_NON_TROVATA`, la lista non ha la riga.
* **Lo stato sotto lucchetto.** La check legge e basta. Il rifiuto la chiama dopo aver bloccato la riga;
  per l'approvazione lo stato letto qui è un anticipo, e lo giudica di nuovo la madre della conferma.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la domanda non è indicata.
* `E_ISCRIZIONE_ALTRA_AZIENDA`, `E_ISCRIZIONE_NON_IN_RICHIESTA` — restituiti come motivi, non sollevati.

---

### Test

* `db/pgtap/anagrafiche/test-iscrizione-v1.sql` (45-49) — vuota per la propria azienda in richiesta;
  `ALTRA_AZIENDA` per un'altra azienda, `NON_IN_RICHIESTA` per una domanda chiusa, vuota per una che non c'è, la
  domanda mancante rifiutata; la vista delle azioni; i due verbi che la chiamano invece di riscriverne il confronto;
  l'ordine del rifiuto.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — i due verbi ne sollevano il primo motivo col building
  block comune.

---

### Note di migrazione

* 2026-12-09 — nasce; i due verbi lasciano il loro confronto e la chiamano.

---

{% include-markdown "it/dbzero/anagrafiche/_iscrizione.md" %}

---

{% include-markdown "signature-core.md" %}
