## 📘 Documentazione Concettuale – Tabella `config.listini_tipologie_utilities`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
Tabelle:
>
[config.listini_tipologie](/dbzero/config/manual/listini_tipologie)
> [config.utilities](/dbzero/config/tabelle/utilities)
> [vendite.listini](/dbzero/vendite/tabelle/listini)
>
Funzioni:
>
[trgfn_listini_guard_tipologia_utility](/dbzero/vendite/manual/trgfn_listini_guard_tipologia_utility)
> [config.fn_imposta_tipo_listino_utility](/dbzero/config/manual/fn_imposta_tipo_listino_utility) — il verbo che la scrive
> [config.fn_tipologia_listino_ammessa](/dbzero/config/funzioni/fn_tipologia_listino_ammessa) — la domanda «questa utility ammette questo tipo?»
>
Viste:
>
[config.vw_listini_tipologie_utilities_seed](/dbzero/config/manual/vw_listini_tipologie_utilities_seed) — quali righe ha proposto il programma

---
### 🎯 Scopo Principale

Matrice di ammissibilita` N:M tra utility e tipologie listino. Definisce quali combinazioni `(utility_id, tipologia_id)` sono valide per la creazione di listini. Impedisce combinazioni incoerenti (es. un listino Gas con tipologia PRODOTTI).

---

### Campi chiave (semantica)

| Colonna | Note |
| --- | --- |
| `utility_id` | FK a `config.utilities`. Su una riga che c'è non si cambia (`E_LISTINO_TIPOLOGIA_UTILITY_IMMUTABILE`) |
| `tipologia_id` | FK a `config.listini_tipologie`. Su una riga che c'è non si cambia, come l'utility |
| `attivo` | Se `false` la combinazione e` disabilitata senza cancellare la riga |

---

### Vincoli

* **`uq_listini_tipologie_utilities`**: UNIQUE su `(utility_id, tipologia_id)` — una sola riga per coppia.

---

### Pattern

Analogo a `config.utilities_tipi_ruolo` — matrice N:M con flag `attivo`. La domanda «la coppia è ammessa?» ha una sede sola, `config.fn_tipologia_listino_ammessa`. La chiamano il guard dei listini (`trgfn_listini_guard_tipologia_utility`), quando un listino nasce o cambia coppia, e il controllo delle righe di offerta e contratto (`script.fn_check_riga_erogazione`).

---

### Seed iniziale

| Utility | Tipologie ammesse |
| --- | --- |
| Energia elettrica | CONSUMO, QUOTA_FISSA, IMPOSTA, ONERE_SISTEMA |
| Gas naturale | CONSUMO, QUOTA_FISSA, IMPOSTA, ONERE_SISTEMA |
| Acqua potabile | CONSUMO, QUOTA_FISSA, IMPOSTA |
| Telefonia | CONSUMO, QUOTA_FISSA, IMPOSTA |
| Servizio Base | PRODOTTI, SERVIZI |

Un'utility senza righe qui non può avere listini (`E_LISTINO_TIPOLOGIA_UTILITY`).

---

### Chi la scrive

* **Il programma**, dal CSV `80_data/sql/config/listini_tipologie_utilities.csv`: le combinazioni proposte. Il CSV
  non porta l'`id`: una riga si riconosce dalla coppia `(utility_id, tipologia_id)`, così non si scontra con le
  righe create dall'installazione.
* **L'installazione**, dal verbo
  [config.fn_imposta_tipo_listino_utility](/dbzero/config/manual/fn_imposta_tipo_listino_utility), che chiede il
  SUPER_ADMIN: ammette una combinazione nuova, la spegne, la riaccende. È la strada con cui un'utility creata dal
  pannello riceve i suoi tipi di listino.
* ⛔ **L'applicazione legge soltanto**: `INSERT`, `UPDATE` e `DELETE` diretti sono revocati. Una riga non si
  cancella: si spegne.

La tabella è un **seed di primo impianto per riga**
([dbops.automazione_seed_primo_impianto](/dbzero/dbops/manual/automazione_seed_primo_impianto)): una combinazione
proposta dal programma e poi modificata dall'installazione (spenta, per esempio) non viene più riscritta dal CSV a un
aggiornamento.

⚠️ **Spegnere una combinazione in uso è ammesso.** I listini e le righe di contratto che ci sono restano; un listino
nuovo, o una riga nuova, su quella combinazione è rifiutato.

---

### Test

* `db/pgtap/config/test-tipi-listino-utility-v1.sql` — la sola lettura, il verbo, il lucchetto, il seed di primo
  impianto, lo spegnimento di una combinazione in uso.

---

### Note di migrazione

* 2026-12-29 — sola lettura per l'applicazione e verbo di scrittura, lucchetto sulla chiave, seed di primo impianto
  per riga, CSV senza `id` (`brief-db-be-fe-tipi-di-listino-per-utility`).

---

{% include-markdown "signature-core.md" %}
