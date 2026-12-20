## 📘 Documentazione Concettuale – Funzione `script.fn_resolve_livello_oggetto`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_get_permessi_effettivi_oggetti](/dbzero/script/funzioni/fn_get_permessi_effettivi_oggetti) — la catena degli oggetti, scritta una volta
> * [script.fn_area_di_oggetto](/dbzero/script/funzioni/fn_area_di_oggetto) — l'area dell'oggetto, che fa da tetto
> * [script.fn_guard_livello](/dbzero/script/funzioni/fn_guard_livello) — il guard dei verbi di scrittura, che la legge
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — la catena degli oggetti e il tetto d'area

---

### 🎯 Scopo Principale

Dice il livello d'accesso di un operatore su un oggetto (una tabella, un modello): tutto, lettura o bloccato. La leggono il guard dei verbi di scrittura (`fn_guard_livello`) e il controllo dei permessi del backend.

---

### ⭐ Non contiene la regola

Legge la riga dell'oggetto da `fn_get_permessi_effettivi_oggetti`, dove sta la catena col tetto d'area: l'override sull'oggetto può solo restringere il livello della sua area, mai allargarlo. Se non le si dice nessun oggetto, risponde BLOCCATO.

---

### L'area la ricava dall'oggetto

L'area che fa da tetto è quella a cui appartiene l'oggetto, ricavata da `fn_area_di_oggetto`. L'area che il chiamante passa come quarto parametro non si legge più: un'area sbagliata sarebbe un tetto sbagliato. Il parametro resta nella firma perché i chiamanti passano gli argomenti per posizione, e il suo ritiro non è ancora deciso.

---

### Test

`db/pgtap/script/test-permessi-tetto-area-v1.sql`: il controllo puntuale uguale alla sede della catena, e l'area ricavata dall'oggetto anche quando il chiamante ne passa un'altra.

---

### Note di migrazione

* 2026-10-04 — smette di avere una catena sua e legge la sede unica, che porta il tetto d'area; il quarto parametro smette di essere letto.

---

{% include-markdown "signature-core.md" %}
