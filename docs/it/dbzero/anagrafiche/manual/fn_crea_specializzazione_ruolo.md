## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_crea_specializzazione_ruolo`

> **Ultimo aggiornamento**: 29 novembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il ruolo, creato se manca
> * [anagrafiche.fornitori](/dbzero/anagrafiche/tabelle/fornitori), [anagrafiche.vettori](/dbzero/anagrafiche/tabelle/vettori), [anagrafiche.psp](/dbzero/anagrafiche/tabelle/psp) — le specializzazioni che oggi nascono da qui
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_fornitore](/dbzero/anagrafiche/funzioni/fn_crea_fornitore), [anagrafiche.fn_crea_vettore](/dbzero/anagrafiche/funzioni/fn_crea_vettore), [anagrafiche.fn_crea_psp](/dbzero/anagrafiche/funzioni/fn_crea_psp) — le madri che la usano
> * [script.fn_guard_campi_ammessi](/dbzero/script/funzioni/fn_guard_campi_ammessi) — il rifiuto della chiave fuori elenco
> * [script.fn_get_or_create_soggetto_ruolo](/dbzero/script/funzioni/fn_get_or_create_soggetto_ruolo) — il ruolo del soggetto, nuovo o esistente
> * [script.fn_scrivi_riga_da_jsonb](/dbzero/script/funzioni/fn_scrivi_riga_da_jsonb) — la riga, con le sole colonne passate
> * [anagrafiche.fn_crea_contatto](/dbzero/anagrafiche/funzioni/fn_crea_contatto) — il contatto del ruolo
> * [anagrafiche.fn_crea_indirizzi_ruolo](/dbzero/anagrafiche/funzioni/fn_crea_indirizzi_ruolo) — gli indirizzi del ruolo, coi tipi obbligatori copiati
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — come nasce una specializzazione

---

### 🎯 Scopo Principale

Fa nascere una **specializzazione di ruolo** su un soggetto esistente, in un'operazione sola: il ruolo (creato se
manca), la riga della specializzazione, il contatto e gli indirizzi del ruolo. Restituisce l'id della riga e il ruolo.

Non la chiama l'applicazione: la chiamano le madri di ciascuna specializzazione, che dicono quale ruolo, quale tabella,
quali campi sono ammessi e quali colonne decidono loro.

---

### Che cosa decide la madre, che cosa fa qui

| Decide la madre | Fa il building block |
| --- | --- |
| il tipo di ruolo e la tabella | il ruolo, nuovo o riusato |
| l'elenco delle chiavi ammesse | il rifiuto di una chiave fuori elenco |
| le colonne fisse (lo stato iniziale del fornitore), che vincono sui campi | la riga: i campi assenti o a null prendono il default della colonna |
| il proprio nome, per i messaggi | il contatto, se c'è, e gli indirizzi |

Gli errori della chiamata e delle chiavi **nominano la madre**, non questa funzione: chi chiama
`anagrafiche.fn_crea_fornitore` legge gli stessi messaggi di prima.

---

### Che cosa non controlla

* **Il requisito degli indirizzi**: lo legge `anagrafiche.fn_crea_indirizzi_ruolo` dal catalogo del ruolo, sulla
  natura del soggetto. La completezza la pretende il guard differito, alla conferma.
* **La natura**, **il ruolo della tabella**, **i doppioni** e **i riferimenti**: escono dai trigger e dai vincoli che
  ci sono già (una natura che il ruolo non ammette, una seconda riga sullo stesso ruolo, un codice già usato).
* **Il permesso**: gira coi permessi di chi la chiama.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — il soggetto non è passato o i campi non sono un oggetto (a nome della madre);
  oppure la madre non ha passato ruolo, tabella, chiavi ammesse o il suo nome.
* `E_CAMPO_NON_AMMESSO` — un campo fuori elenco, col suo nome (a nome della madre).

---

### Test

* `db/pgtap/anagrafiche/test-crea-vettore-psp-v1.sql` — le tre madri passano da qui; il building block senza tabella.
* `db/pgtap/anagrafiche/test-fn-crea-fornitore-v1.sql` — il fornitore, che deve comportarsi come prima.

---

{% include-markdown "signature-core.md" %}
