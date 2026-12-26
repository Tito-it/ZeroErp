## 📘 Documentazione Concettuale – Tabella `config.email_template`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_account](/dbzero/config/tabelle/email_account) — l'account da cui la mail parte
> * [config.email_log](/dbzero/config/tabelle/email_log) — il registro delle mail, col testo come è partito
> * [config.unita_organizzative](/dbzero/config/tabelle/unita_organizzative) — il reparto, una dimensione della scelta
> * [pratiche.tipi_prestazione](/dbzero/pratiche/tabelle/tipi_prestazione) — il tipo di prestazione, un'altra
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il tipo di documento, un'altra ancora
> * [dbops.automazione_seed_primo_impianto](/dbzero/dbops/tabelle/automazione_seed_primo_impianto) — quali colonne restano dell'azienda
>
> Approfondimento funzioni:
>
> * [config.fn_resolve_email_template](/dbzero/config/funzioni/fn_resolve_email_template) — la scelta del testo
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — come si personalizzano i testi

---

### 🎯 Scopo Principale

La tabella `config.email_template` contiene i **template email parametrizzabili** con variabili `{{...}}`. Ogni template puo' essere specializzato per tipo di documento, reparto, tipo prestazione e lingua.

---

### Come si sceglie il testo

Un template ha quattro dimensioni: lingua, tipo di documento (`sorgente_tipo_id`), reparto, tipo di prestazione. Una
dimensione vuota vale per tutti. Un template vale per una richiesta quando ogni sua dimensione compilata coincide con
quella chiesta; fra quelli che valgono vince il più specifico, guardando nell'ordine la lingua, il tipo di documento,
il reparto, il tipo di prestazione. Il tipo di documento vince sul reparto: il testo parla del documento.

Se nella lingua chiesta non c'è niente, il ripiego è l'italiano, solo fra i template senza reparto e senza tipo di
prestazione. La regola sta in `config.fn_resolve_email_template`.

---

### Variabili

Il campo `variabili_disponibili` elenca i nomi dei segnaposto che il template accetta: per l'invito, per esempio,
nome, cognome, azienda, link e scadenza. Nel testo un segnaposto si scrive fra doppie graffe, e chi compone la mail lo
sostituisce col valore. L'elenco serve a chi modifica il testo dall'interfaccia: il database non lo confronta col
corpo del template.

---

### Vincoli e regole

* UNIQUE su `(codice, unita_organizzativa_id, tipo_prestazione_id, sorgente_tipo_id, lingua)` con `NULLS NOT DISTINCT` -- ogni combinazione e' univoca, anche con NULL.
* `codice` identifica il tipo di template (es. `INVITO_OPERATORE`, `RESET_PASSWORD`, `COMUNICAZIONE_PRATICA`).
* `unita_organizzativa_id = NULL` indica un template di sistema/default.
* `tipo_prestazione_id = NULL` indica un template generico (non legato a un tipo pratica).
* `sorgente_tipo_id = NULL` indica un template che non dipende dal documento spedito.
* Campi `corpo_html` (obbligatorio) e `corpo_testo` (opzionale, fallback plaintext).

---

### Template di sistema previsti (seed)

| codice                     | Fase | Variabili principali                                    |
| -------------------------- | ---- | ------------------------------------------------------- |
| `INVITO_OPERATORE`         | 3    | nome, cognome, azienda, link, scadenza_ore, invitato_da |
| `RESET_PASSWORD`           | 2    | nome, azienda, link, scadenza_ore                       |
| `CAMBIO_PASSWORD_CONFERMA` | 1    | nome, azienda, data_cambio                              |
| `NOTIFICA_GENERICA`        | 1    | oggetto_custom, corpo_custom                            |
| `INVIO_DOCUMENTO`          | —    | documento_tipo, documento_numero, documento_data, controparte, azienda, operatore |

---

### ⭐ I testi del seed restano dell'azienda

La tabella è di **primo impianto**, per colonna
([dbops.automazione_seed_primo_impianto](/dbzero/dbops/tabelle/automazione_seed_primo_impianto)).
Sulle righe del seed:

* `codice`, reparto, tipo di prestazione, tipo di documento, lingua e `variabili_disponibili` sono del software: li
  aggiorna il CSV, e l'azienda non li cambia (`E_SEED_COLONNA_DEL_SOFTWARE`, con la colonna in
  `campo`). Il codice li cerca per nome, e le variabili sono quelle che il codice sa riempire;
* oggetto, corpi e `attivo` sono dell'azienda. Finché non li tocca, un rilascio li migliora; dopo
  che li ha modificati, il CSV non li riscrive più;
* una riga del seed non si cancella: `E_SEED_RIGA_NON_CANCELLABILE`. Si spegne (`attivo = false`).

I template che l'azienda crea, per esempio per un reparto, sono suoi in tutte le colonne.

---

### Estensibilita'

* Nuovi template di sistema: inserire con `unita_organizzativa_id = NULL` e `tipo_prestazione_id = NULL`.
* Override per reparto: inserire con lo stesso `codice` ma `unita_organizzativa_id` valorizzato.
* Override per tipo pratica: inserire con `tipo_prestazione_id` valorizzato.
* Override per tipo di documento: inserire con `sorgente_tipo_id` valorizzato.

---

{% include-markdown "signature-core.md" %}
