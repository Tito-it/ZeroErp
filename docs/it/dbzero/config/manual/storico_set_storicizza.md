## 📘 Documentazione Concettuale – Tabella `config.storico_set_storicizza`

> **Ultimo aggiornamento**: 30 novembre 2026
>
> 👀 **Vedi anche**
>
Guide:
> • [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle) — §«Il registro: quali tabelle si storicizzano»
> • [Automazione DB](/guide/automazione-db) — §3.3 e §3.4, le regole STORICO e STORICO_PROVISION
>
Approfondimento tabelle:
> • [dbops.storico_scope_policy](/dbzero/dbops/tabelle/storico_scope_policy) — da dove si prende l'emittente di una versione
>
Approfondimento funzioni:
> • [script.trgfn_storico_generic](/dbzero/script/funzioni/trgfn_storico_generic) — il trigger, che fuori registro non scrive
> • [dbops.fn_run_automations_storico_provision](/dbzero/dbops/funzioni/fn_run_automations_storico_provision) — la tabella di storico alle madri registrate
> • [dbops.fn_run_automations_storico](/dbzero/dbops/funzioni/fn_run_automations_storico) — il trigger montato sulle registrate, smontato dalle altre

---

### 🎯 Scopo Principale

**Il registro delle tabelle storicizzate.** Una tabella ha lo storico **se e solo se**
ha una riga qui, e la riga dice come:

| `classe` | Significato |
| --- | --- |
| `C` | **continuo**: una versione a ogni modifica e cancellazione. Un dato deciso da qualcuno |
| `E` | **dall'emissione**: un documento; la bozza è lavoro, lo storico conta dal documento emesso |

Una tabella senza storico (un dato calcolato o di lavoro, un registro già
append-only, un catalogo che cambia solo con una migrazione) **non ha la riga**.

⚠️ Finché il trigger non legge la classe, le tabelle `E` si storicizzano come le
`C`, bozza compresa.

---

### ⭐ L'unico segno della classe

Il registro lo leggono tutti e tre i pezzi dello storico, e nessun altro segno conta:

* il **provisioning** crea la tabella `storico.<tabella>` alle sole madri registrate;
* il **montaggio** mette il trigger sulle registrate e lo **toglie** da quelle fuori
  registro (riconoscendolo dalla funzione, qualunque nome abbia);
* il **trigger** stesso, fuori registro, esce senza scrivere: tace anche nel tempo
  fra l'uscita di una tabella dal registro e il giro che le smonta il trigger.

Le madri portano ancora una colonna `storicizza`: non decide niente, e il trigger
non la legge.

---

### Chi la scrive

* È un **seed dichiarato**: il CSV `80_data/sql/config/storico_set_storicizza.csv`,
  caricato dal mirror `loadUpdateData`. Una tabella è storicizzata perché qualcuno
  l'ha scritto lì, con la sua classe.
* Una riga si toglie dal CSV **e** con un `DELETE` in avanti (il mirror non
  cancella). La tabella di storico resta, con le versioni già scritte.
* L'**applicazione la legge soltanto**: togliendo una riga spegnerebbe lo storico
  di una tabella, ed è proprio ciò che non deve poter fare. La regola sta nelle tre
  sedi della postura dell'app (loop dei grant, provisioning, forward), linee-guida-sql §11.8.

---

### Struttura

| Colonna | Tipo | Nullable | Default | Significato |
| --- | --- | :---: | --- | --- |
| `table_name` | text, PK | no | — | La tabella storicizzata, qualificata con lo schema: `acquisti.ddt` e `vendite.ddt` sono due righe |
| `classe` | text | no | — | `C` o `E` (`chk_storico_set_storicizza_classe`) |
| `data_insert` | timestamptz | no | `now()` | Quando la riga è nata |
| `user_insert` | text | no | `CURRENT_USER` | Chi l'ha scritta: di norma il migratore |

---

### Presidi

* `db/pgtap/storico/test-storico-dal-registro-v1.sql` — la classe obbligatoria, la
  postura dell'app, ogni registrata con tabella di storico e trigger, nessun trigger
  fuori registro, la convergenza nei due sensi, il trigger che tace fuori registro.

---

{% include-markdown "signature-core.md" %}
