## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_id_fiscale_bloccato`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — i due campi a cui la regola si applica
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_id_fiscale_immutabile) — il guard che rifiuta il cambio
> * [anagrafiche.fn_soggetto_id_fiscale_bloccato](/dbzero/anagrafiche/funzioni/fn_soggetto_id_fiscale_bloccato) — la stessa regola, letta sulla riga per il form
> * [anagrafiche.fn_ha_livello_correzione_id_fiscale](/dbzero/anagrafiche/funzioni/fn_ha_livello_correzione_id_fiscale) — chi ha il livello `TUTTO` sui soggetti
> * [anagrafiche.fn_check_correzione_id_fiscale](/dbzero/anagrafiche/funzioni/fn_check_correzione_id_fiscale) — la finestra di correzione, coi suoi motivi
> * [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) — chi è SUPER_ADMIN

---

### 🎯 Scopo Principale

`anagrafiche.fn_id_fiscale_bloccato` dice se un codice fiscale o una partita IVA di un soggetto, dato il loro
valore attuale, sono bloccati per chi agisce: è la regola «CF e P.IVA già scritti non si cambiano, salvo la
correzione», in un posto solo.

---

### Quando un valore è bloccato

Le domande si fanno in ordine, e la prima che decide risponde:

* **un valore NULL non è bloccato**: si riempie, da chiunque. L'identità del soggetto passa da incompleta a
  completa, non da un soggetto a un altro;
* **il SUPER_ADMIN corregge sempre**, dentro e fuori dalla finestra;
* **senza soggetto il valore è bloccato**: è la risposta di chi sta fuori dalla finestra, e il guard la chiede
  così per lo svuotamento di un valore scritto, che fa solo il SUPER_ADMIN;
* **senza il livello `TUTTO` sui soggetti il valore è bloccato** (`anagrafiche.fn_ha_livello_correzione_id_fiscale`);
* **con il livello, il valore è bloccato se la finestra di correzione è chiusa**: lo è quando
  `anagrafiche.fn_check_correzione_id_fiscale` dà almeno un motivo per quel soggetto.

Chi agisce è l'utente della richiesta, letto dal contesto della sessione; se è SUPER_ADMIN lo dice
`script.fn_is_super_admin`, la stessa regola del backend. Senza utente non è SUPER_ADMIN e non ha il livello:
un valore scritto resta bloccato.

La funzione riceve il soggetto e il valore: il guard le passa il valore che il campo aveva prima della
scrittura, il form la raggiunge attraverso `anagrafiche.fn_soggetto_id_fiscale_bloccato`, che legge il valore
dalla riga. Che cosa chiude la finestra, e come il guard sceglie il codice del rifiuto, lo racconta il blocco
sull'identificativo fiscale in fondo alla pagina.

---

### Codici errore

Nessuno: risponde vero o falso. Il rifiuto lo solleva il guard: `E_SOGGETTO_ID_FISCALE_IMMUTABILE`, oppure,
per chi ha il livello e trova la finestra chiusa, il primo motivo della finestra.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-id-fiscale-immutabile-v1.sql` — il guard rifiuta e il form spegne gli
  stessi campi: per l'operatore i campi scritti sono bloccati, per il SUPER_ADMIN no; un campo vuoto si riempie,
  poi è bloccato anche lui.
* `db/pgtap/anagrafiche/test-soggetti-finestra-id-fiscale-v1.sql` — la finestra di correzione: l'operatore senza
  il livello `TUTTO` è rifiutato, quello col livello corregge a finestra aperta e riceve il motivo a finestra
  chiusa; la firma col solo valore non c'è più.

---

### Note di migrazione

* 2026-11-09 — nasce, con la decisione di Tid: CF e P.IVA scritti non si cambiano, salvo il SUPER_ADMIN; un
  campo vuoto si riempie.
* 2026-12-05 — la firma passa da (valore) a (soggetto, valore): la regola applica il livello `TUTTO` e la
  finestra di correzione; la firma col solo valore è ritirata.

---

{% include-markdown "it/dbzero/anagrafiche/_identificativo-fiscale.md" %}

---

{% include-markdown "signature-core.md" %}
