## 📘 Documentazione Concettuale – Tabella `config.stati_cliente`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — lo stato è del cliente
>
> Approfondimento funzioni e view:
>
> * [script.trgfn_lock_columns](/dbzero/script/funzioni/trgfn_lock_columns) — il lucchetto di `codice_interno`
> * [config.trgfn_stati_cliente_guard_fornitura_in_uso](/dbzero/config/funzioni/trgfn_stati_cliente_guard_fornitura_in_uso) — `fornitura` si cambia solo su uno stato senza clienti
> * [anagrafiche.fn_stati_cliente_fornitura](/dbzero/anagrafiche/funzioni/fn_stati_cliente_fornitura) — chi legge `fornitura`
> * [anagrafiche.fn_stati_cliente_chiusi](/dbzero/anagrafiche/funzioni/fn_stati_cliente_chiusi) — gli stati chiusi, per codice interno
>
> Guide:
>
> * [Generazione del cliente](/guide/generazione-cliente) — gli stati del cliente e la catena dei subentri

---
### 🎯 Scopo Principale
La tabella `config.stati_cliente` definisce i possibili **stati funzionali** di un cliente all’interno di Zero ERP, utilizzati sia per il controllo dei processi (letture, fatturazione) sia per la logica di avanzamento (precontrattuale, attivo, sospeso, chiuso, ecc.).

---

### Collegamenti con Altre Tabelle

| Campo                   | Riferimento                            | Azione                                        |
| ----------------------- | -------------------------------------- | --------------------------------------------- |
| `id`                    | PK                                     | Identificatore unico dello stato cliente      |
| `anagrafiche.clienti.stato_cliente_id` | FK | Lo stato e' del cliente, cioe' del suo billing account (la vista `view_clienti_istanza_states`, «stato per istanza», e' ritirata dal 2026-10-08: un'istanza ha tanti clienti quanti BA) |

---

### 🚩 Regole di Validazione Condizionale

* **Codice interno fermo**: `codice_interno` è unico (`uq_stati_cli_codice_interno`) e non cambia dopo la nascita
  (`E_CODICE_NON_MODIFICABILE`). Le regole del cliente riconoscono gli stati da lui, non dal gruppo `codice`, che
  il pannello di configurazione scrive.
* **È o è stato una fornitura**: `fornitura` dice se un cliente in questo stato è o è stato una fornitura
  (attivo, in richiesta di sospensione, sospeso, chiuso in ogni sua forma). La legge solo
  `anagrafiche.fn_stati_cliente_fornitura`, per la chiave del cliente manuale, la catena delle istanze e il guard
  degli stati del cliente. Si cambia finché nessun cliente è nello stato, poi non più
  (`E_STATO_CLIENTE_FORNITURA_IN_USO`): cambiarla rifarebbe quelle regole anche per i clienti già nello stato.
  Il valore di fabbrica sta nel CSV del catalogo; uno stato creato dal pannello senza dirla nasce non di fornitura.
* **Descrizione breve**: non vuota (`chk_stati_cliente_descrizione_breve_non_vuota`).
* `check_lettura`, `abilita_fattura`, `codice` e `stato_cliente_ia` non hanno un `CHECK`: i valori li dà il
  catalogo (`S`/`N` per i due segni).

---

### Indicizzazione

* **`ix_config_stati_cli_desc`**: supporta ricerche per descrizione estesa (`descrizione`).

---

### Vantaggi Operativi

* **Centralizzazione**: tutti i processi leggono gli stati da un unico catalogo configurabile.
* **Multifunzionalità**: gli stessi stati guidano logica di letture, abilitazione fatture, transizioni contrattuali.
* **Blocchi di coerenza**: codici fissi e check riducono errori di configurazione.

---

### Trigger e Automatismi

| Trigger | Evento | Funzione |
| --- | --- | --- |
| `trg_stati_cliente_a01_codice_maiuscolo_ins_upd`, `trg_stati_cliente_a15_codice_maiuscolo_ins_upd` | BEFORE INSERT, UPDATE | `script.trgfn_codice_maiuscolo`: la forma e il giudizio del codice |
| `trg_stati_cliente_a03_lock_columns_upd` | BEFORE UPDATE OF `codice_interno` | `script.trgfn_lock_columns`: `codice_interno` (`E_CODICE_NON_MODIFICABILE`); lo genera il registro `dbops.automation_lock_columns` |
| `trg_stati_cliente_a05_guard_fornitura_in_uso_upd` | BEFORE UPDATE OF `fornitura`, se cambia | `config.trgfn_stati_cliente_guard_fornitura_in_uso`: su uno stato con clienti, `E_STATO_CLIENTE_FORNITURA_IN_USO` |
| `trg_stati_cliente_audit_data_user_upd` | BEFORE INSERT, UPDATE | `script.trgfn_audit_data_user_generic()` |
| `trg_stati_cliente_z90_storico_upd_dlt` | AFTER UPDATE, DELETE | `script.trgfn_storico_generic`: lo storico in `storico.stati_cliente` |

---

### Controlli di Coerenza

* `codice_interno` è **unico** e non può essere modificato; `fornitura` non cambia su uno stato che ha clienti.
* Tutte le colonne di audit (`data_insert`, `user_insert`, `data_update`, `user_update`) vengono automaticamente popolate e aggiornate.

---

### 🧾 Note Finali

I codici interni `codice_interno` permettono l’internazionalizzazione e i test automatici, mentre i flag `check_lettura` e `abilita_fattura` abilitano o meno le funzionalità di lettura consumi e fatturazione per ciascuno stato. Questa tabella è fondamentale per governare l’intero workflow cliente.

---

### Test

* `db/pgtap/anagrafiche/test-stati-cliente-fornitura-dalla-colonna-v1.sql` — la colonna `fornitura`, il seed, il
  guard che la ferma su uno stato con clienti.
