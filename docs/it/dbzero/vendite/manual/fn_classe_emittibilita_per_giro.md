## 📘 Documentazione Concettuale – Funzione `vendite.fn_classe_emittibilita_per_giro`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [vendite.vw_commesse_attivita_emittibilita](/dbzero/vendite/views/vw_commesse_attivita_emittibilita) — la classe di ogni riga
> * [vendite.vw_documenti_trattenuti_da_lotto](/dbzero/vendite/views/vw_documenti_trattenuti_da_lotto) — quali lotti tengono un documento
>
> Approfondimento funzioni:
>
> * [vendite.fn_list_commesse_emittibili](/dbzero/vendite/funzioni/fn_list_commesse_emittibili) — quali commesse visitare
> * [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa) — quali righe emettere
> * [vendite.fn_lotto_da_emit_batch](/dbzero/vendite/funzioni/fn_lotto_da_emit_batch) — il lotto corrente, dal marchio del giro

---

### 🎯 Scopo Principale

Dice se una riga di commessa, per il giro che la sta chiedendo, si può prendere: restituisce la sua classe di
emittibilità vista da quel lotto.

La **classe** di una riga (`PRONTA`, `TRATTENUTA`, `NON_APPROVATA`…) è una proprietà della riga, e la vista che la calcola
giustamente non sa chi chiede. Ma **«trattenuta»** dipende da chi guarda: una riga tenuta da un **altro** lotto in gioco è
fuori; una riga tenuta **soltanto dal mio** è il mio documento di un tentativo precedente, e al rilancio va ripresa.

---

### ⭐ È la sede unica dell'auto-esclusione del proprio lotto

La leggono tutti e due i cancelli del pull: quali commesse visitare, e quali righe emettere. Se la regola stesse in uno
solo, al rilancio di un pull fallito la ricerca scarterebbe le proprie commesse, il pull ne visiterebbe zero e il lotto
uscirebbe completato senza aver emesso niente. Due copie di una regola si sfilano; una sede no.

---

### La regola

| Ingresso | Uscita | Perché |
| --- | --- | --- |
| `TRATTENUTA`, tenuta **solo** dal lotto corrente | `PRONTA` | è il mio documento, da riprendere |
| `TRATTENUTA`, tenuta dal mio lotto **e** da un altro in gioco | `TRATTENUTA` | si libera solo se **tutti** quelli che la tengono sono il mio |
| `TRATTENUTA`, senza lotto corrente | `TRATTENUTA` | chi chiama è fuori dalla pipeline: nessuna auto-esclusione, la risposta prudente |
| qualunque altra classe | **invariata** | non dipende da chi chiede |

⚠️ **«Per il mio giro è PRONTA» poggia sull'ordine della vista**: `RIFIUTATA` e `NON_APPROVATA` vengono **prima** di
`TRATTENUTA`, quindi una riga trattenuta è per costruzione approvata e non emessa. Se la vista cambiasse ordine, questa
funzione promuoverebbe a `PRONTA` una riga non approvata. Lo presidia un test.

---

### Ognuno tiene la propria selezione

I due cancelli partono dalla stessa classe e ci mettono sopra una selezione diversa. Non sono uguali, e non devono
diventarlo:

| Cancello | Classi che lascia passare |
| --- | --- |
| quali **commesse** visitare | `PRONTA`, `RIFIUTATA`, `NON_APPROVATA`, sempre |
| quali **righe** emettere | `PRONTA`; le altre due solo se il giro non chiede le sole approvate |

---

### Costa zero

È scritta in modo che il planner la espanda dentro la query: nessuna chiamata per riga. Una sede unica che costasse una
chiamata per riga sarebbe stata un argomento contro la sede unica. ⛔ Niente `STRICT`: impedirebbe l'espansione, e un vuoto
in ingresso ha già la sua risposta nella regola.

---

### ⚠️ Che cosa oggi non copre

* **Una riga trattenuta da nessuno diventa `PRONTA`.** Se l'elenco dei lotti che la tengono arriva vuoto (non assente:
  vuoto), la condizione «tutti quelli che la tengono sono il mio» è vera. Che la classe `TRATTENUTA` arrivi sempre con
  almeno un lotto è una proprietà della vista, e questa funzione non la controlla (LF-7).

---

### Test

* `db/pgtap/vendite/test-pull-non-prende-trattenuti-v1.sql` — il proprio lotto, il lotto altrui, e l'ordine delle classi
  nella vista.

---

### Note di migrazione

* 2026-09-12 — nasce: la regola stava solo nell'emissione e mancava nella ricerca delle commesse
  (brief-db-rilancio-step-non-rivede-le-proprie-commesse, D1).

---

{% include-markdown "signature-core.md" %}
