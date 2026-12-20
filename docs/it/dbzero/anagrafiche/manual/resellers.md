## 📘 Documentazione Concettuale – Tabella `anagrafiche.resellers`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il ruolo `RE` a cui la riga si aggancia
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'azienda del reseller
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il billing account che nomina il reseller
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura, che porta il reseller del suo billing account
> * [config.sistema_codici](/dbzero/config/tabelle/sistema_codici) — il generatore del codice
>
> Approfondimento viste:
>
> * [anagrafiche.vw_soggetti_ruoli_stato](/dbzero/anagrafiche/views/vw_soggetti_ruoli_stato) — acceso, ritirato, utilizzabile
> * [anagrafiche.vw_resellers_dettaglio](/dbzero/anagrafiche/views/vw_resellers_dettaglio) — la lista e il dettaglio dei reseller, col soggetto e l'azienda
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_reseller](/dbzero/anagrafiche/funzioni/fn_crea_reseller) — la madre che crea il reseller
> * [anagrafiche.trgfn_resellers_guard_ruolo_reseller](/dbzero/anagrafiche/funzioni/trgfn_resellers_guard_ruolo_reseller) — il ruolo dev'essere `RE`
> * [anagrafiche.fn_assegna_reseller_billing_account](/dbzero/anagrafiche/funzioni/fn_assegna_reseller_billing_account) — il reseller dato a una famiglia di billing account
> * [anagrafiche.fn_guard_ba_reseller_azienda](/dbzero/anagrafiche/funzioni/fn_guard_ba_reseller_azienda) — il billing account prende un reseller della sua azienda
> * [anagrafiche.fn_resellers_proponibili](/dbzero/anagrafiche/funzioni/fn_resellers_proponibili) — i reseller che un billing account può prendere
> * [vendite.fn_build_fattura_key](/dbzero/vendite/funzioni/fn_build_fattura_key) — chi legge il reseller per la fattura
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — il modello soggetto, ruolo, specializzazione
> * [Uso di obsoleto](/guide/uso-di-obsoleto) — il ritiro con una data

---

### 🎯 Scopo Principale

`anagrafiche.resellers` è la specializzazione del ruolo **reseller** (`RE`) per un'azienda: il rivenditore che ha
portato un cliente a quell'azienda. Il billing account nomina la riga con `reseller_id`, e la fattura lo eredita.

---

### Una riga per ruolo e azienda; soggetto, azienda e codice che non cambiano

La riga nomina con `soggetto_ruolo_id` il legame «questo soggetto è un reseller», e con
`emittente_soggetto_ruolo_id` l'azienda con cui lavora: una riga per ruolo e azienda
(`uq_resellers_ruolo_emittente`). Lo stesso rivenditore che lavora con due aziende ha un ruolo solo e due righe,
ciascuna col suo codice, la sua descrizione e il suo ritiro. Che il legame sia del ruolo `RE` lo controlla il guard
di ruolo. Il soggetto non cambia dopo la nascita (`E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE`), come per le altre
specializzazioni, e nemmeno l'azienda (`E_COLONNA_NON_MODIFICABILE`): il billing account e la fattura che lo
nominano parlano di quel soggetto presso quell'azienda.

L'azienda la dà la madre: è quella di lavoro di chi crea il reseller, e chi non ne ha una è rifiutato
(`E_EMITTENTE_NON_RISOLTO`). Un'azienda ritirata non prende un reseller nuovo, e una spenta nemmeno.

La riga la vede e la scrive solo l'operatore che ha la sua azienda nel perimetro (`rls_resellers_ef_whitelist`),
e un operatore che scrive per un'azienda non sua è respinto (`E_SCOPE_EMITTENTE`). Il billing account prende solo
un reseller della sua azienda (`E_BA_RESELLER_ALTRA_AZIENDA`, alla conferma).

Il **codice** è obbligatorio, unico e non vuoto. Quando manca lo genera il trigger (`RES-` e sette cifre, da
`config.sistema_codici`). Si salva in forma normalizzata (`script.trgfn_codice_maiuscolo`), così l'unicità non
distingue le maiuscole, e dopo la nascita non si modifica (`script.trgfn_lock_columns`).

Nasce dalla madre `anagrafiche.fn_crea_reseller`, che crea anche il ruolo, il contatto e gli indirizzi del
ruolo. `uid` è l'identificativo esterno, per le integrazioni; `meta` raccoglie dati liberi che il database non
legge.

---

### ⭐ Un reseller che ha avuto clienti si ritira, non si spegne

* **Ritirare** è dare una data a `obsoleto_dal`, presso la sua azienda: da quel giorno il reseller non entra in un billing account
  nuovo, né in un figlio nuovo sotto un padre che lo ha. I billing account che lo hanno già restano come sono, e
  si risalvano.
* **Spegnere** (`attivo` a falso) è rifiutato finché un billing account o una fattura lo nomina
  (`E_ATTIVO_BLOCK_SI_RITIRA`): il controllo lo monta l'automazione dello spegnimento, seguendo la chiave
  esterna del billing account e quella della fattura.
* **Cancellare** passa solo dalla porta di manutenzione del migratore (`script.trgfn_delete_block_by_guc`).

`anagrafiche.vw_soggetti_ruoli_stato` dice per il ruolo se è acceso, ritirato e utilizzabile: acceso se una sua
riga lo è, ritirato se lo sono tutte le righe accese. Lo storico è continuo: la tabella è nel registro
`config.storico_set_storicizza`, classe `C`, e la sua copia storica ha il perimetro dell'azienda della riga.

---

### Codici errore

* `E_SOGGETTI_RUOLI` — il ruolo non è `RE`.
* `E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE` — il soggetto cambiato dopo la nascita.
* `E_CODICE_NON_MODIFICABILE` — il codice cambiato dopo la nascita.
* `E_COLONNA_NON_MODIFICABILE` — l'azienda cambiata dopo la nascita.
* `E_EMITTENTE_NON_RISOLTO` — chi crea il reseller non ha un'azienda di lavoro.
* `E_SCOPE_EMITTENTE` — un reseller scritto per un'azienda fuori dal perimetro di chi scrive.
* `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` — un reseller nuovo per un'azienda ritirata.
* `uq_resellers_ruolo_emittente` — un secondo reseller dello stesso soggetto per la stessa azienda.
* `E_ATTIVO_BLOCK_SI_RITIRA` — lo spegnimento di un reseller nominato da un billing account.
* `E_DELETE_NOT_ALLOWED` — una cancellazione fuori dalla porta di manutenzione.

---

### Test

* `db/pgtap/anagrafiche/test-reseller-billing-account-v1.sql` — la madre e il codice generato, il soggetto che
  non cambia, il ritiro sul billing account nuovo e su quello che c'era, lo spegnimento rifiutato.
* `db/pgtap/anagrafiche/test-reseller-per-azienda-v1.sql` — due righe per lo stesso soggetto, una per azienda;
  l'azienda che non cambia; il billing account col reseller dell'altra azienda; il ritiro presso un'azienda sola;
  chi vede che cosa; il soggetto che non si spegne col reseller acceso dell'altra azienda.

---

### Note di migrazione

* 2026-12-18 — il reseller si lega al billing account con una colonna, e non più con un legame per periodo
  verso il ruolo; nascono `obsoleto_dal`, il codice generato e la madre. Lo spegnimento si giudica
  dall'automazione e non più da un guard scritto a mano, che contava anche i legami chiusi.
* 2026-12-19 — il reseller diventa una riga per azienda: nasce `emittente_soggetto_ruolo_id`, riportato
  dall'azienda dei billing account che nominavano il reseller (senza, dalla predefinita); l'unicità passa da
  ruolo a ruolo e azienda; la tabella entra in row level security. Billing account e fattura nominano la riga
  (`reseller_id`) invece del ruolo.

---

{% include-markdown "signature-core.md" %}
