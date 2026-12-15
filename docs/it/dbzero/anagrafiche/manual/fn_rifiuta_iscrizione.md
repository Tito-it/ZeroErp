## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_rifiuta_iscrizione`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni) — la domanda che chiude
>
> Approfondimento viste:
>
> * [anagrafiche.vw_iscrizioni_azioni](/dbzero/anagrafiche/views/vw_iscrizioni_azioni) — «Rifiuta» spento, e perché
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_check_decisione_iscrizione](/dbzero/anagrafiche/funzioni/fn_check_decisione_iscrizione) — chi può decidere la domanda
> * [anagrafiche.fn_approva_iscrizione](/dbzero/anagrafiche/funzioni/fn_approva_iscrizione) — l'altra decisione
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — l'operatore e le domande in richiesta

---

### 🎯 Scopo Principale

`anagrafiche.fn_rifiuta_iscrizione` è il verbo con cui l'operatore rifiuta una domanda d'iscrizione in richiesta,
col motivo che scrive: non nasce niente, e la domanda chiude `RIFIUTATA`, firmata da chi agisce.

---

### Il rifiuto non crea, e chiede meno

Rifiutare non fa nascere niente: basta il livello `TUTTO` sul cliente, e un operatore con l'indirizzo o il contatto
bloccati rifiuta lo stesso.

Il verbo blocca la riga della domanda e solo dopo chiede chi può decidere alla check della decisione, di cui solleva
il primo motivo: lo stato che legge è quello vero. Poi il motivo. Una domanda già chiusa e senza motivo risponde
quindi con lo stato, non col motivo mancante.

Il testo, ripulito dagli spazi ai bordi, va in `motivo_rifiuto`; in `motivo` resta il codice per cui la domanda era
arrivata all'operatore. La domanda riceve la scadenza della pulizia, contata dal rifiuto.

---

### Codici errore

* `E_PERMESSO_NEGATO` — manca il livello `TUTTO` sul cliente.
* `E_ISCRIZIONE_NON_TROVATA` — la domanda non c'è.
* `E_ISCRIZIONE_ALTRA_AZIENDA`, `E_ISCRIZIONE_NON_IN_RICHIESTA` — dalla check della decisione.
* `E_ISCRIZIONE_MOTIVO_OBBLIGATORIO` — il motivo è vuoto.

---

### Test

* `db/pgtap/anagrafiche/test-iscrizione-v1.sql` (1, 27-30, 47-49, 55) — verbo `SECURITY DEFINER` che l'app esegue;
  rifiutare senza motivo; il rifiuto col codice che resta e il testo in `motivo_rifiuto`, firmato e con la
  scadenza; rifiutare di nuovo; il verbo chiede alla check; il rifiuto da un'altra azienda; l'ordine fra lo stato e
  il motivo; con indirizzo e contatto bloccati il rifiuto passa.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — il verbo solleva il primo motivo della check col building
  block comune.

---

### Note di migrazione

* 2026-12-09 — chiede chi può decidere alla check della decisione.
* 2026-12-08 — il testo dell'operatore va in `motivo_rifiuto`, e il codice resta in `motivo`.
* 2026-12-06 — nasce.

---

{% include-markdown "it/dbzero/anagrafiche/_iscrizione.md" %}

---

{% include-markdown "signature-core.md" %}
