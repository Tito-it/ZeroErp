## 📘 Documentazione Concettuale – Funzione `config.trgfn_parameter_overrides_guard_soglia()`

> **Ultimo aggiornamento**: 25 dicembre 2026

> 👀 **Vedi anche**
>
Approfondimento tabelle:
> [config.parameter_overrides](/dbzero/config/tabelle/parameter_overrides)
> [config.parameters](/dbzero/config/tabelle/parameters) — la colonna `soglia_autorizzazione`
>
Approfondimento funzioni:
> [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) — la regola «amministra», sede unica
> [script.fn_utente_di_sessione](/dbzero/script/funzioni/fn_utente_di_sessione) — chi agisce
> [script.fn_is_proprietario_tabella](/dbzero/script/funzioni/fn_is_proprietario_tabella) — la scrittura del migrate e della manutenzione
>
Guide:
> [Configurazione e gestione parametri](/guide/configurazione-e-gestione-parametri) — le soglie di autorizzazione
> [Architettura dei permessi](/guide/architettura-permessi-e-autorizzazioni) — §7.2

### 🎯 Scopo Principale

Un parametro può essere una preferenza (la lingua delle note) o un **permesso** (lo sconto massimo che
un operatore applica senza chiedere). Il secondo tipo porta `config.parameters.soglia_autorizzazione =
true`, e i suoi override li scrive solo un super admin. Gli altri ricevono `E_PERMESSO_NEGATO`.

La applica il trigger `trg_parameter_overrides_a10_guard_soglia_ins_upd_dlt`
(`BEFORE INSERT OR UPDATE OR DELETE`, per riga).

### Le scelte

* **Ogni ambito, non solo il personale.** Un override per gruppo, categoria cliente, emittente o
  funzione alza la stessa soglia.
* **Anche la cancellazione.** Togliere l'override restrittivo che l'amministratore ha messo a un
  operatore alza la soglia quanto scriverne uno più alto.
* **Il parametro di prima e quello di dopo.** In `UPDATE` si guardano tutti e due: un override non si
  sposta da un parametro libero a una soglia, né via da una soglia.
* **Ogni colonna.** Riaccendere una riga spenta, o cambiarne l'utente, conta quanto cambiarne il
  valore: il trigger non ha un elenco `OF`.
* **Dopo il perimetro, prima della forma del valore.** A chi non può scrivere non si dice di
  correggere il valore. L'ordine lo dà il nome del trigger.
* **Senza utente in sessione** passa solo il proprietario della tabella. L'applicazione che non
  dichiara chi agisce si ferma.

### Il limite

L'applicazione può scrivere `config.parameters`, quindi anche il flag: nessuna rotta lo fa. Il modello
protegge da un backend che sbaglia, non da uno manomesso.

### Test

* `db/pgtap/config/test-parameter-overrides-guard-soglia-v1.sql`

{% include-markdown "signature-core.md" %}
