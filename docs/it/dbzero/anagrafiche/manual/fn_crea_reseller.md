## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_crea_reseller`

> **Ultimo aggiornamento**: 27 dicembre 2026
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
> * [script.fn_guard_azienda_di_lavoro](/dbzero/script/funzioni/fn_guard_azienda_di_lavoro) — l'azienda di chi crea, o il rifiuto
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — come nasce una specializzazione

---

### 🎯 Scopo Principale

Fa di un soggetto **esistente** un reseller dell'azienda di chi lo crea, in un'operazione sola: il ruolo `RE`
(creato se manca, riusato se c'è già, anche con la riga di un'altra azienda), la riga di `anagrafiche.resellers` per
quell'azienda, accesa, il contatto e gli indirizzi del ruolo. Restituisce la riga e il ruolo. Il soggetto nuovo
nasce dalla sua schermata, prima.

L'azienda è quella su cui lavora chi agisce, e il chiamante non la sceglie. Chi non ne ha una (nessuna sessione, il
super admin che non ha scelto l'azienda) è rifiutato: l'azienda predefinita dell'installazione non è l'azienda di
nessuno.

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
* `E_EMITTENTE_NON_RISOLTO` — chi crea il reseller non ha un'azienda di lavoro.

Il soggetto che ha già il reseller per quell'azienda (`uq_resellers_ruolo_emittente`) e il codice già usato (`uq_resellers_codice`) escono dai
vincoli, col loro nome. Contatto e indirizzi rifiutano coi codici delle loro funzioni. Il permesso non lo controlla:
gira coi permessi di chi la chiama.

---

### Test

* `db/pgtap/anagrafiche/test-reseller-billing-account-v1.sql` — la nascita, il codice generato, il ruolo `RE` del
  soggetto.
* `db/pgtap/anagrafiche/test-reseller-per-azienda-v1.sql` — lo stesso soggetto creato reseller da due aziende, il
  secondo per la stessa azienda rifiutato.

---

{% include-markdown "signature-core.md" %}
