## 📘 Documentazione Concettuale – Funzione `script.fn_livello_con_tetto_area`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_get_permessi_effettivi_oggetti](/dbzero/script/funzioni/fn_get_permessi_effettivi_oggetti) — la catena degli oggetti, che la usa; lì sta la tabella dei casi
> * [script.fn_resolve_livello_oggetto](/dbzero/script/funzioni/fn_resolve_livello_oggetto) — il livello di un oggetto, letto da quella catena
>
> Guide:
>
> * [Architettura dei permessi — la regola di risoluzione](/guide/architettura-permessi-e-autorizzazioni#3-regola-di-risoluzione-permessi) — il tetto d'area sugli oggetti

---

### 🎯 Scopo Principale

Dato il livello dell'eccezione su un oggetto e il livello della sua area, restituisce il più restrittivo dei due: l'eccezione sull'oggetto può togliere, non aggiungere.

---

### Le regole

* Senza eccezione sull'oggetto vale il livello dell'area.
* Un'area senza livello vale `BLOCCATO`: chi non ha l'area non ha l'oggetto.
* ⚠️ Nel database i livelli sono ordinati TUTTO < LETTURA < BLOCCATO: «il più restrittivo» è il **maggiore**. Il confronto è scritto solo qui.

La tabella dei casi è nella pagina di `script.fn_get_permessi_effettivi_oggetti`.

---

### Test

`db/pgtap/script/test-permessi-tetto-area-v1.sql` — il tetto sull'oggetto: l'eccezione che restringe, quella che non può allargare, l'area mancante.

---

### Note di migrazione

* 2026-10-04 — nasce col tetto d'area: prima l'eccezione sull'oggetto prevaleva sull'area anche allargandola.

---

{% include-markdown "signature-core.md" %}
