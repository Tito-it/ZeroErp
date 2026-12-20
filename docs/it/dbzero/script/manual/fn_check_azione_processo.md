## 📘 Documentazione Concettuale – Funzione `script.fn_check_azione_processo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_get_permessi_effettivi_azioni](/dbzero/script/funzioni/fn_get_permessi_effettivi_azioni) — la catena delle azioni, scritta una volta: da qui legge la risposta
> * [script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione) — il guard che applica questa risposta nella prima riga di un verbo
>
> Guide:
>
> * [Architettura dei permessi — la regola di risoluzione](/guide/architettura-permessi-e-autorizzazioni#3-regola-di-risoluzione-permessi) — la catena e il tetto d'area

---

### 🎯 Scopo Principale

Risponde sì o no alla domanda: questo utente può eseguire questa azione di processo? È la domanda che fanno il backend e i verbi di scrittura, attraverso `script.fn_guard_azione`.

---

### Non contiene la regola

Legge la riga dell'azione da `script.fn_get_permessi_effettivi_azioni`, la sede unica della catena: contesto della veste, identità OPERATORE attiva, super admin, eccezione del singolo utente, profili e **tetto d'area**. Un'azione concessa da un'eccezione o da un profilo resta negata se l'area dell'operatore non arriva al minimo che l'azione dichiara.

La leggono, oltre al guard, le funzioni che dicono al frontend quali azioni mostrare su un documento: le azioni disponibili del DDT e del reso, le azioni permesse di un documento.

Un codice d'azione mancante vale «no»: senza questa regola la sede comune lo leggerebbe come «tutto il catalogo».

---

### ⚠️ Che cosa oggi non copre

**Il super admin riceve «sì» anche per un'azione che il catalogo non ha.** Per ogni altro operatore un codice sbagliato vale «no»; per il super admin la catena concede tutto prima di guardare se l'azione esiste. Un chiamante che nomina un'azione sbagliata, quindi, si vede solo provando con un operatore normale. Il guard dei verbi non ne soffre, perché controlla l'esistenza dell'azione prima di chiedere qui; la soffre il controllo puntuale del backend.

---

### Test

* `db/pgtap/script/test-permessi-tetto-area-v1.sql` — il tetto d'area sull'azione e il super admin che lo precede.
* `db/pgtap/script/test-fn-guard-azione-v1.sql` — la risposta applicata dal guard.

---

### Note di migrazione

* 2026-10-04 — smette di scrivere la catena da sé e la legge dalla sede unica delle azioni, che riceve il tetto d'area.

---

{% include-markdown "signature-core.md" %}
