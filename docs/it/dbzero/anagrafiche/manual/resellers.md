## 📘 Documentazione Concettuale – Tabella `anagrafiche.resellers`

> **Ultimo aggiornamento**: 18 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il ruolo `RE` a cui la riga si aggancia
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il billing account che nomina il reseller
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura, che porta il reseller del suo billing account
> * [config.sistema_codici](/dbzero/config/tabelle/sistema_codici) — il generatore del codice
>
> Approfondimento viste:
>
> * [anagrafiche.vw_soggetti_ruoli_stato](/dbzero/anagrafiche/views/vw_soggetti_ruoli_stato) — acceso, ritirato, utilizzabile
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_reseller](/dbzero/anagrafiche/funzioni/fn_crea_reseller) — la madre che crea il reseller
> * [anagrafiche.trgfn_resellers_guard_ruolo_reseller](/dbzero/anagrafiche/funzioni/trgfn_resellers_guard_ruolo_reseller) — il ruolo dev'essere `RE`
> * [anagrafiche.fn_assegna_reseller_billing_account](/dbzero/anagrafiche/funzioni/fn_assegna_reseller_billing_account) — il reseller dato a una famiglia di billing account
> * [vendite.fn_build_fattura_key](/dbzero/vendite/funzioni/fn_build_fattura_key) — chi legge il reseller per la fattura
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — il modello soggetto, ruolo, specializzazione
> * [Uso di obsoleto](/guide/uso-di-obsoleto) — il ritiro con una data

---

### 🎯 Scopo Principale

`anagrafiche.resellers` è la specializzazione del ruolo **reseller** (`RE`): il rivenditore che ha portato un
cliente. Il billing account lo nomina con `reseller_soggetto_ruolo_id`, e la fattura lo eredita.

---

### Una riga per ruolo, un soggetto e un codice che non cambiano

La riga nomina con `soggetto_ruolo_id` il legame «questo soggetto è un reseller», uno per ruolo
(`uq_resellers_ruolo`); che il legame sia del ruolo `RE` lo controlla il guard di ruolo. Il soggetto non cambia
dopo la nascita (`E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE`), come per le altre specializzazioni: il billing
account e la fattura che lo nominano parlano di quel soggetto.

Il **codice** è obbligatorio, unico e non vuoto. Quando manca lo genera il trigger (`RES-` e sette cifre, da
`config.sistema_codici`). Si salva in forma normalizzata (`script.trgfn_codice_maiuscolo`), così l'unicità non
distingue le maiuscole, e dopo la nascita non si modifica (`script.trgfn_lock_columns`).

Nasce dalla madre `anagrafiche.fn_crea_reseller`, che crea anche il ruolo, il contatto e gli indirizzi del
ruolo. `uid` è l'identificativo esterno, per le integrazioni; `meta` raccoglie dati liberi che il database non
legge.

---

### ⭐ Un reseller che ha avuto clienti si ritira, non si spegne

* **Ritirare** è dare una data a `obsoleto_dal`: da quel giorno il reseller non entra in un billing account
  nuovo, né in un figlio nuovo sotto un padre che lo ha. I billing account che lo hanno già restano come sono, e
  si risalvano.
* **Spegnere** (`attivo` a falso) è rifiutato finché un billing account lo nomina
  (`E_ATTIVO_BLOCK_SI_RITIRA`): il controllo lo monta l'automazione dello spegnimento, seguendo la chiave
  esterna del billing account.
* **Cancellare** passa solo dalla porta di manutenzione del migratore (`script.trgfn_delete_block_by_guc`).

`anagrafiche.vw_soggetti_ruoli_stato` dice per il ruolo se è acceso, ritirato e utilizzabile. Lo storico è
continuo: la tabella è nel registro `config.storico_set_storicizza`, classe `C`.

---

### Codici errore

* `E_SOGGETTI_RUOLI` — il ruolo non è `RE`.
* `E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE` — il soggetto cambiato dopo la nascita.
* `E_CODICE_NON_MODIFICABILE` — il codice cambiato dopo la nascita.
* `E_ATTIVO_BLOCK_SI_RITIRA` — lo spegnimento di un reseller nominato da un billing account.
* `E_DELETE_NOT_ALLOWED` — una cancellazione fuori dalla porta di manutenzione.

---

### Test

* `db/pgtap/anagrafiche/test-reseller-billing-account-v1.sql` — la madre e il codice generato, il soggetto che
  non cambia, il ritiro sul billing account nuovo e su quello che c'era, lo spegnimento rifiutato.

---

### Note di migrazione

* 2026-12-18 — il reseller si lega al billing account con una colonna, e non più con un legame per periodo
  verso il ruolo; nascono `obsoleto_dal`, il codice generato e la madre. Lo spegnimento si giudica
  dall'automazione e non più da un guard scritto a mano, che contava anche i legami chiusi.

---

{% include-markdown "signature-core.md" %}
