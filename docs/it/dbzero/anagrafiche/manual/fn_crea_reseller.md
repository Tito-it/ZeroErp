## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_crea_reseller`

> **Ultimo aggiornamento**: 18 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.resellers](/dbzero/anagrafiche/tabelle/resellers) — la riga che la funzione scrive
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il ruolo `RE`, creato se manca
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_specializzazione_ruolo](/dbzero/anagrafiche/funzioni/fn_crea_specializzazione_ruolo) — il building block che fa i passi
> * [anagrafiche.fn_crea_psp](/dbzero/anagrafiche/funzioni/fn_crea_psp) — la madre gemella del PSP
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — come nasce una specializzazione

---

### 🎯 Scopo Principale

Fa di un soggetto **esistente** un reseller, in un'operazione sola: il ruolo `RE` (creato se manca, riusato se c'è
già senza la sua riga), la riga di `anagrafiche.resellers`, accesa, il contatto e gli indirizzi del ruolo.
Restituisce la riga e il ruolo. Il soggetto nuovo nasce dalla sua schermata, prima.

---

### I campi

* **`descrizione`**: obbligatoria. Assente, la rifiuta la colonna (`NOT NULL`).
* **`codice`**: facoltativo. Assente o vuoto, lo genera il trigger della tabella (`RES-` e sette cifre); si salva
  in maiuscolo.
* **Un altro campo è rifiutato** col suo nome (`E_CAMPO_NON_AMMESSO`): anche `attivo` e `obsoleto_dal`, perché si
  nasce accesi e in uso, e si ritira dopo.

Il contatto è facoltativo. Gli indirizzi sono un elenco, anche vuoto: se il ruolo ha tipi obbligatori nel suo
catalogo, si copiano dal primo indirizzo, come per le altre specializzazioni.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — il soggetto non è passato, o i campi non sono un oggetto.
* `E_CAMPO_NON_AMMESSO` — un campo fuori elenco, col suo nome.
* `E_RUOLO_NATURA_NON_AMMESSA` — la natura del soggetto non è fra quelle che il ruolo ammette.

Il soggetto che ha già la riga (`uq_resellers_ruolo`) e il codice già usato (`uq_resellers_codice`) escono dai
vincoli, col loro nome. Contatto e indirizzi rifiutano coi codici delle loro funzioni. Il permesso non lo controlla:
gira coi permessi di chi la chiama.

---

### Test

* `db/pgtap/anagrafiche/test-reseller-billing-account-v1.sql` — la nascita, il codice generato, il ruolo `RE` del
  soggetto.

---

{% include-markdown "signature-core.md" %}
