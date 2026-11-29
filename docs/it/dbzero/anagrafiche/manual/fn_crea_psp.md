## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_crea_psp`

> **Ultimo aggiornamento**: 29 novembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.psp](/dbzero/anagrafiche/tabelle/psp) — la riga che la funzione scrive
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il ruolo `PSP`, creato se manca
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_specializzazione_ruolo](/dbzero/anagrafiche/funzioni/fn_crea_specializzazione_ruolo) — il building block che fa i passi
> * [anagrafiche.fn_crea_fornitore](/dbzero/anagrafiche/funzioni/fn_crea_fornitore) — la madre gemella del fornitore
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — come nasce una specializzazione
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — dove il PSP si sceglie, sul canale d'incasso

---

### 🎯 Scopo Principale

Fa di un soggetto **esistente** un PSP, in un'operazione sola: il ruolo `PSP` (creato se manca, riusato se c'è già
senza la sua riga), la riga di `anagrafiche.psp`, accesa, il contatto e gli indirizzi del ruolo. Restituisce
la riga e il ruolo. Il soggetto nuovo nasce dalla sua schermata, prima. Un PSP è una società: su una persona fisica il ruolo non nasce (`E_RUOLO_NATURA_NON_AMMESSA`).

---

### I campi

* **`descrizione`**: obbligatoria. Assente, la rifiuta la colonna (`NOT NULL`).
* **`codice`**: facoltativo. Assente o vuoto, lo genera il trigger della tabella; si salva in maiuscolo.
* **Un altro campo è rifiutato** col suo nome (`E_CAMPO_NON_AMMESSO`): anche `attivo`, perché si nasce accesi e si
  spegne dopo.

Il contatto è facoltativo. Gli indirizzi sono un elenco, anche vuoto: se il ruolo ha tipi obbligatori nel suo
catalogo, si copiano dal primo indirizzo, come per il fornitore.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — il soggetto non è passato, o i campi non sono un oggetto.
* `E_CAMPO_NON_AMMESSO` — un campo fuori elenco, col suo nome.
* `E_RUOLO_NATURA_NON_AMMESSA` — il soggetto è una persona fisica.

Il soggetto che ha già la riga (`uq_psp_ruolo`) e il codice già usato (`uq_psp_codice`) escono dai vincoli, col loro nome.
Contatto e indirizzi rifiutano coi codici delle loro funzioni. Il permesso non lo controlla: gira coi permessi di chi
la chiama.

---

### Test

* `db/pgtap/anagrafiche/test-crea-vettore-psp-v1.sql` — la nascita, il codice generato e quello dato, il ruolo
  riusato, gli indirizzi col tipo obbligatorio copiato, i rifiuti.

---

{% include-markdown "signature-core.md" %}
