## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_esito_conferma_iscrizione`

> **Ultimo aggiornamento**: 17 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni) — la domanda di cui decide
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il soggetto che cerca
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste revocata che guarda
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_credenziale_di_altra_persona](/dbzero/anagrafiche/funzioni/fn_credenziale_di_altra_persona) — se la credenziale è di un'altra persona
> * [anagrafiche.fn_natura_e_privato](/dbzero/anagrafiche/funzioni/fn_natura_e_privato) — chi è un privato
> * [script.fn_id_fiscale_univoco_cf_piva](/dbzero/script/funzioni/fn_id_fiscale_univoco_cf_piva) — la chiave del soggetto
> * [anagrafiche.fn_applica_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_applica_conferma_iscrizione) · [anagrafiche.fn_iscrizione_del_token](/dbzero/anagrafiche/funzioni/fn_iscrizione_del_token) — chi la legge
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — la conferma e i suoi esiti

---

### 🎯 Scopo Principale

`anagrafiche.fn_esito_conferma_iscrizione` dice che cosa produrrà la conferma di una domanda d'iscrizione, senza
scrivere niente: `NUOVO`, `AGGANCIA`, `RICHIESTA` o `RIFIUTATA`, col motivo, il soggetto trovato e la credenziale
dell'email.

---

### Una decisione, due lettori

La leggono la madre della conferma, sotto il suo lucchetto, per agire, e la lettura del token, per dire alla pagina
se chiedere la password. Tutti e due ricevono la stessa decisione perché la regola sta qui sola; quella della
pagina è un anticipo, quella della madre vale.

---

### La persona della domanda, quando il soggetto non c'è

Senza soggetto, la persona della domanda è il suo codice fiscale, e si confronta con le vesti della credenziale
solo se la domanda è di una persona fisica: un'altra natura non si confronta, come fa `anagrafiche.fn_credenziale_di_altra_persona`
sul soggetto che c'è. Una credenziale che ha già una veste su un'altra persona fisica porta la domanda all'operatore anche quando il
soggetto nascerebbe nuovo.

---

### Chi si aggancia da solo

Solo un privato. Chi lo è lo dice `anagrafiche.fn_natura_e_privato`, dalla natura: una ditta individuale va
all'operatore anche se la sua partita IVA non è ancora scritta. La partita IVA scritta è un controllo in più, di questa
funzione: un soggetto di natura privato che ne porta una va all'operatore lo stesso.

---

### Interna

L'applicazione non la esegue.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la domanda non c'è.

---

### Test

* `db/pgtap/anagrafiche/test-iscrizione-v1.sql` (12, 20, 21, 27, 31-34, 56) — i casi della tabella: il soggetto nuovo,
  l'aggancio, `DA_VERIFICARE`, `EMAIL_NON_TRA_I_CONTATTI`, `PARTITA_IVA` del privato con la partita IVA,
  `ALTRA_PERSONA` col soggetto e senza, la società senza soggetto con la stessa credenziale (`NUOVO`),
  `VESTE_REVOCATA`; la ditta individuale senza partita IVA scritta (`PARTITA_IVA`).
* `db/pgtap/anagrafiche/test-iscrizione-percorsi-v1.sql` (9) — la società che c'è, verificata e con l'email fra i
  contatti: `PARTITA_IVA` per la natura.
* `db/pgtap/anagrafiche/test-iscrizione-conferme-insieme-v1.sql` (3) — presa sotto il lucchetto, la decisione vede
  il soggetto nato dalla conferma di prima.

---

### Note di migrazione

* 2026-12-06 — nasce.
* 2026-12-17 — chi è un privato lo dice `anagrafiche.fn_natura_e_privato`; la ditta individuale senza partita IVA
  scritta passa all'operatore (`20261217-28`).

---

{% include-markdown "it/dbzero/anagrafiche/_iscrizione.md" %}

---

{% include-markdown "signature-core.md" %}
