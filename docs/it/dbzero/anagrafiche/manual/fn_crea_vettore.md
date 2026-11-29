## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_crea_vettore`

> **Ultimo aggiornamento**: 29 novembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.vettori](/dbzero/anagrafiche/tabelle/vettori) — la riga che la funzione scrive
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il ruolo `VT`, creato se manca
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_specializzazione_ruolo](/dbzero/anagrafiche/funzioni/fn_crea_specializzazione_ruolo) — il building block che fa i passi
> * [anagrafiche.fn_crea_fornitore](/dbzero/anagrafiche/funzioni/fn_crea_fornitore) — la madre gemella del fornitore
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — come nasce una specializzazione
> * [Gestione DDT](/guide/gestione-ddt) — dove il vettore si sceglie

---

### 🎯 Scopo Principale

Fa di un soggetto **esistente** un vettore, in un'operazione sola: il ruolo `VT` (creato se manca, riusato se c'è già
senza la sua riga), la riga di `anagrafiche.vettori`, accesa, il contatto e gli indirizzi del ruolo. Restituisce
la riga e il ruolo. Il soggetto nuovo nasce dalla sua schermata, prima. Persone fisiche e società possono essere vettori.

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

Il soggetto che ha già la riga (`uq_vettori_ruolo`) e il codice già usato (`uq_vettori_codice`) escono dai vincoli, col loro nome.
Contatto e indirizzi rifiutano coi codici delle loro funzioni. Il permesso non lo controlla: gira coi permessi di chi
la chiama.

---

### Test

* `db/pgtap/anagrafiche/test-crea-vettore-psp-v1.sql` — la nascita, il codice generato e quello dato, il ruolo
  riusato, gli indirizzi col tipo obbligatorio copiato, i rifiuti.

---

{% include-markdown "signature-core.md" %}
