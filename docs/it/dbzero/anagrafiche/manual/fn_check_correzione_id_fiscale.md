## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_check_correzione_id_fiscale`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — codice fiscale, partita IVA e stato
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — i conti del soggetto e il legame padre e figlio
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_id_fiscale_bloccato](/dbzero/anagrafiche/funzioni/fn_id_fiscale_bloccato) — la regola che la legge
> * [anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_id_fiscale_immutabile) — il guard che ne solleva il primo motivo
> * [anagrafiche.fn_soggetto_ha_documento_fiscale](/dbzero/anagrafiche/funzioni/fn_soggetto_ha_documento_fiscale) — il primo motivo
> * [anagrafiche.fn_aziende_dei_conti_del_soggetto](/dbzero/anagrafiche/funzioni/fn_aziende_dei_conti_del_soggetto) — le aziende dei conti, per il secondo
> * [script.fn_scope_ef_whitelist_via_sr](/dbzero/script/funzioni/fn_scope_ef_whitelist_via_sr) — l'azienda è nel perimetro di chi agisce?
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «L'identificativo fiscale, una volta scritto, non si cambia»
> * [Emittenti fiscali](/guide/emittenti-fiscali) — la partita IVA dell'azienda e la sua finestra

---

### 🎯 Scopo Principale

`anagrafiche.fn_check_correzione_id_fiscale` dice perché, per l'utente di sessione, la finestra di correzione
dell'identificativo fiscale di un soggetto è chiusa: un elenco vuoto vuol dire che è aperta.

---

### Tutti i motivi, nell'ordine

La check non si ferma al primo: raccoglie ogni motivo che vale, nell'ordine documento fiscale, altra azienda,
gerarchia di conti. Chi solleva prende il primo, e il form può spiegare tutti. Ogni motivo porta il nome del
soggetto nei valori e un `reason_key` per la frase dell'interfaccia; nessuna frase dice quale altra azienda.

Due dettagli del secondo e del terzo motivo, che il blocco qui sotto riassume:

* **Altra azienda.** Conta ogni billing account del soggetto, e anche il soggetto stesso quando è un'azienda: un
  billing account senza azienda vale come fuori dal perimetro. Così l'identificativo che usano più aziende lo
  corregge solo chi le ha tutte.
* **Gerarchia di conti.** Il soggetto di un billing account si legge dalla sua istanza, come nel guard dei conti
  che giudica il legame: il motivo c'è quando il soggetto è da un lato di un legame padre e figlio e l'altro lato
  è di un soggetto diverso.

---

### Che cosa non giudica

* Il **livello** `TUTTO` sui soggetti: lo giudica `anagrafiche.fn_id_fiscale_bloccato`, con
  `anagrafiche.fn_ha_livello_correzione_id_fiscale`.
* Il **SUPER_ADMIN**: per lui la finestra non c'è, e l'elenco è vuoto anche col documento e la gerarchia.
* Il **valore nuovo**: la check guarda il soggetto com'è, non l'identificativo che la correzione scriverebbe.

---

### Perché `SECURITY DEFINER`

Billing account, fatture e aziende sono sotto row level security: letti coi diritti di chi corregge, il conto di
un'altra azienda sparirebbe, e la finestra risulterebbe aperta proprio quando non deve. La funzione li vede tutti
e risponde solo i motivi.

---

### Codici errore

* Come motivi: `E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE`, `E_SOGGETTO_ID_FISCALE_ALTRA_AZIENDA`,
  `E_SOGGETTO_ID_FISCALE_GERARCHIA_CONTI`.
* Sollevato: `E_SCRIPT_CHIAMATA_NON_VALIDA`, quando il soggetto non è passato. Un soggetto che non esiste dà un
  elenco vuoto: decide il chiamante.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-finestra-id-fiscale-v1.sql` — la finestra aperta per l'operatore
  dell'azienda col livello (5, 6); l'altra azienda (8-10); la gerarchia dai due lati (11-13); la bozza che prende
  l'istantanea chiude la finestra, e il suo motivo parla per primo (14-16); il SUPER_ADMIN (17); soggetto `NULL` e
  inesistente (18, 19).

---

### Note di migrazione

* 2026-12-05 — nasce con la finestra di correzione: prima un identificativo scritto lo correggeva solo il
  SUPER_ADMIN.

---

{% include-markdown "it/dbzero/anagrafiche/_identificativo-fiscale.md" %}

---

{% include-markdown "signature-core.md" %}
