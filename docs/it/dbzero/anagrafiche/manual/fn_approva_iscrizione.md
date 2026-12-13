## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_approva_iscrizione`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni) — la domanda che approva
>
> Approfondimento viste:
>
> * [anagrafiche.vw_iscrizioni_azioni](/dbzero/anagrafiche/views/vw_iscrizioni_azioni) — «Approva» spento, e perché
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_check_decisione_iscrizione](/dbzero/anagrafiche/funzioni/fn_check_decisione_iscrizione) — chi può decidere la domanda
> * [anagrafiche.fn_applica_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_applica_conferma_iscrizione) — la madre che crea
> * [anagrafiche.fn_rifiuta_iscrizione](/dbzero/anagrafiche/funzioni/fn_rifiuta_iscrizione) — l'altra decisione
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — l'operatore e le domande in richiesta
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — il livello dei sotto-oggetti
> * [Gestione dei contatti](/guide/gestione-dei-contatti) — il livello sul contatto
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — il livello sull'indirizzo

---

### 🎯 Scopo Principale

`anagrafiche.fn_approva_iscrizione` è il verbo con cui l'operatore approva una domanda d'iscrizione in richiesta:
crea o aggancia come la conferma, e rende lo stato della domanda, la credenziale, la veste e se il backend deve
mandare l'invito.

---

### ⭐ Il livello dei figli, nel database

Approvare fa nascere un cliente, e con lui un indirizzo e un contatto. Il verbo chiede il livello `TUTTO` sul
cliente, sull'indirizzo e sul contatto, sempre, anche quando il soggetto c'è già e nessuno dei due nascerà: chi
approva deve poter fare tutto ciò che l'approvazione può creare. È il solo verbo del database che chiede da sé il
livello dei sotto-oggetti; per gli altri lo applicano le rotte e i pulsanti.

---

### Prima la regola, poi la madre

Il verbo controlla il permesso, che la domanda esista, e chiede chi può decidere alla check della decisione, di cui
solleva il primo motivo. Lo stato che la check legge qui è un anticipo: lo giudica di nuovo la madre, sotto il
lucchetto della riga. L'approvazione non verifica il soggetto; e una veste revocata tiene anche contro l'operatore:
la domanda chiude `RIFIUTATA`.

---

### Codici errore

* `E_PERMESSO_NEGATO` — manca il livello `TUTTO` sul cliente, sull'indirizzo o sul contatto.
* `E_ISCRIZIONE_NON_TROVATA` — la domanda non c'è.
* `E_ISCRIZIONE_ALTRA_AZIENDA`, `E_ISCRIZIONE_NON_IN_RICHIESTA` — dalla check della decisione, o lo stato dalla madre.
* I codici della madre e della creazione.

---

### Test

* `db/pgtap/anagrafiche/test-iscrizione-v1.sql` (1, 22-26, 45-47, 53-54) — verbo `SECURITY DEFINER` che l'app
  esegue; senza livello, da un'altra azienda, su una domanda che non c'è; l'approvazione con credenziale nuova,
  veste spenta e invito, il motivo che resta; approvare di nuovo; il verbo chiede alla check invece di riscriverla;
  l'indirizzo o il contatto in `LETTURA` fermano l'approvazione.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — il verbo solleva il primo motivo della check col building
  block comune.

---

### Note di migrazione

* 2026-12-11 — chiede anche il livello sull'indirizzo e sul contatto.
* 2026-12-08 — chiede chi può decidere alla check della decisione.
* 2026-12-06 — nasce.

---

{% include-markdown "it/dbzero/anagrafiche/_iscrizione.md" %}

---

{% include-markdown "signature-core.md" %}
