## 📘 Documentazione Concettuale – Funzione `script.fn_area_di_oggetto`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.area_model_overrides](/dbzero/config/tabelle/area_model_overrides) — le eccezioni: oggetti che appartengono a un'area diversa dal loro schema
> * [config.aree_funzionali](/dbzero/config/tabelle/aree_funzionali) — il catalogo delle aree
>
> Approfondimento funzioni:
>
> * [script.fn_get_permessi_effettivi_oggetti](/dbzero/script/funzioni/fn_get_permessi_effettivi_oggetti) — la catena degli oggetti, che ne ricava l'area per il tetto
> * [script.fn_guard_livello](/dbzero/script/funzioni/fn_guard_livello) — il guard dei verbi, che ne ricava l'area dell'oggetto
>
> Guide:
>
> * [Architettura dei permessi — area funzionale = schema DB](/guide/architettura-permessi-e-autorizzazioni#21-area-funzionale-schema-db) — la regola «area = schema» e le sue eccezioni

---

### 🎯 Scopo Principale

Dice a quale area funzionale appartiene un oggetto, nominato con i due pezzi `app_label` e `model_name`.

---

### La regola

1. Se l'oggetto ha un'eccezione in `config.area_model_overrides`, l'area è quella.
2. Altrimenti l'area è il primo pezzo del nome: area = schema.

Restituisce la chiave dell'area. Non blocca niente: un'area che non esiste la restituisce com'è, e chi decide il livello non concede niente su un'area sconosciuta.

---

### ⭐ Una sede sola, anche per il backend

La leggono la catena dei permessi sugli oggetti, il guard dei verbi e il backend: il risolutore dei permessi del backend chiede l'area di un oggetto a questa funzione, invece di riscrivere la regola. Così il rifiuto del backend e quello del database cadono sulla stessa area.

---

### Test

`db/pgtap/script/test-fn-guard-livello-v1.sql` — l'oggetto senza eccezione, quello con l'eccezione, l'oggetto mancante, e il guard che chiede il livello sull'area dell'eccezione.

---

### Note di migrazione

* 2026-09-25 — nasce col guard del livello sull'oggetto; il backend, che aveva una copia della regola, passa poi a chiamare questa funzione.

---

{% include-markdown "signature-core.md" %}
