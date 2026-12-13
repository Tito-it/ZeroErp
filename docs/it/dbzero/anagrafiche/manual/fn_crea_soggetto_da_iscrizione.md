## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_crea_soggetto_da_iscrizione`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni) — la domanda da cui legge i dati
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il soggetto che nasce
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_soggetto_pf](/dbzero/anagrafiche/funzioni/fn_crea_soggetto_pf) · [anagrafiche.fn_crea_soggetto_pg](/dbzero/anagrafiche/funzioni/fn_crea_soggetto_pg) — le porte di creazione
> * [anagrafiche.fn_crea_indirizzi_soggetto](/dbzero/anagrafiche/funzioni/fn_crea_indirizzi_soggetto) — gli indirizzi della domanda
> * [anagrafiche.fn_registra_iscrizione](/dbzero/anagrafiche/funzioni/fn_registra_iscrizione) — la chiama nella prova della nascita
> * [anagrafiche.fn_applica_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_applica_conferma_iscrizione) — la chiama alla conferma
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — gli indirizzi di chi si iscrive da sé

---

### 🎯 Scopo Principale

`anagrafiche.fn_crea_soggetto_da_iscrizione` crea il soggetto dichiarato da una domanda d'iscrizione, passando dalle
porte di creazione dei soggetti, e poi i suoi indirizzi. Rende il soggetto.

---

### Le porte di creazione, non una strada sua

Una natura persona fisica (un privato, una ditta individuale) passa da `anagrafiche.fn_crea_soggetto_pf`, ogni altra
da `anagrafiche.fn_crea_soggetto_pg`. La domanda porta i dati coi nomi degli argomenti delle porte, e la funzione li
passa così come sono: lo stato per il suo codice ISO2, il referente come nominativo del contatto di una società. Il
contatto nasce con l'email della domanda. Poi gli indirizzi della domanda, coi tipi obbligatori della natura copiati
dal primo, come li scrive il backend.

Non ha controlli suoi: i controlli sono quelli delle porte, delle madri degli indirizzi e dei guard dei soggetti,
con i loro codici e il loro campo. Per questo la stessa funzione serve alla prova della nascita: un dato che la
creazione vera rifiuterebbe è rifiutato già quando la domanda arriva.

---

### Che cosa lascia a chi la chiama

Non segna il soggetto **da verificare**: lo fa la madre della conferma, che sa di averlo creato. Nella prova della
nascita il soggetto non resta comunque.

---

### Interna

L'applicazione non la esegue.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la domanda non c'è.
* I codici delle porte di creazione, delle madri degli indirizzi e dei guard dei soggetti.

---

### Test

* `db/pgtap/anagrafiche/test-iscrizione-v1.sql` (9, 15) — senza indirizzi la prova della nascita risponde col codice
  del guard degli indirizzi; il soggetto nasce con gli indirizzi della domanda.
* `db/pgtap/anagrafiche/test-iscrizione-percorsi-v1.sql` (1, 4, 11-13) — il codice fiscale incoerente col cognome;
  il privato estero; la società coi dati societari della domanda, il contatto con l'email confermata e il referente
  come nome.

---

### Note di migrazione

* 2026-12-07 — la provincia REA passa col nome nuovo dell'argomento.
* 2026-12-06 — nasce.

---

{% include-markdown "it/dbzero/anagrafiche/_iscrizione.md" %}

---

{% include-markdown "signature-core.md" %}
