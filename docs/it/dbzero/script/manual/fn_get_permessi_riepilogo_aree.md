## 📘 Documentazione Concettuale – Funzione `script.fn_get_permessi_riepilogo_aree`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.aree_funzionali](/dbzero/config/tabelle/aree_funzionali) — le aree attive, nel loro ordine
>
> Approfondimento viste:
>
> * [script.vw_override_operatore_area](/dbzero/script/views/vw_override_operatore_area) — gli override scritti, già ricondotti alla loro area
>
> Approfondimento funzioni:
>
> * [script.fn_get_permessi_effettivi_aree](/dbzero/script/funzioni/fn_get_permessi_effettivi_aree) — il livello effettivo sull'area, dalla sede della catena
> * [script.fn_get_permessi_effettivi_azioni](/dbzero/script/funzioni/fn_get_permessi_effettivi_azioni) — le azioni fermate dal tetto d'area
> * [script.fn_get_permessi_effettivi_oggetti](/dbzero/script/funzioni/fn_get_permessi_effettivi_oggetti) — gli oggetti fermati dal tetto d'area
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — la catena e il tetto d'area

---

### 🎯 Scopo Principale

Il riepilogo dei permessi per area di un gruppo di operatori, di solito quelli di una pagina della lista operatori: per ciascuno e per ogni area attiva, il livello, quante eccezioni ha e quante voci l'area sta fermando.

È la riga di chip sotto ogni operatore nella lista (area, livello, e un segnale quando qualcosa è fermato).

---

### Che cosa dice, area per area

| Colonna | Che cosa dice |
| --- | --- |
| `livello` | il livello effettivo dell'operatore sull'area (Bloccato, Lettura, Tutto) |
| `override_count` | quante eccezioni sono scritte per l'operatore in quell'area, su area, azioni e oggetti |
| `voci_limitate` | quante sue azioni e quanti suoi oggetti l'area sta fermando: l'eccezione o il profilo dice sì, l'area dice no |

---

### ⭐ Non calcola niente da sé

Legge le stesse funzioni che decidono i permessi, e per questo dice sempre la stessa cosa del pannello. Non aggiunge rami:

* un **super admin** risulta Tutto ovunque e non ha mai voci fermate;
* un operatore con la **veste spenta**, o una sessione in un'altra veste, risulta Bloccato ovunque e senza voci fermate; le sue eccezioni scritte si contano lo stesso.

---

### Come risponde

Una riga per ogni operatore chiesto e ogni area attiva, anche senza eccezioni. Un id ripetuto vale una volta, un id nullo si ignora, un elenco vuoto non restituisce niente. L'ordine è per operatore, poi per l'ordine delle aree.

---

### Test

`db/pgtap/script/test-permessi-riepilogo-aree-v1.sql`: le colonne, il super admin, la veste spenta, gli id ripetuti e l'uguaglianza con le funzioni lette.

---

### Note di migrazione

* 2026-10-06 — nasce per la lista operatori, che prima non mostrava i permessi senza aprire il pannello del singolo operatore.
* 2026-12-23 — il livello d'area si legge dalla sede della catena, `fn_get_permessi_effettivi_aree`, una volta per operatore.

---

{% include-markdown "signature-core.md" %}
