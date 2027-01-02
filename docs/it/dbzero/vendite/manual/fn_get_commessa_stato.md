## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_commessa_stato`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la testata
> * [vendite.stati_commessa](/dbzero/vendite/tabelle/stati_commessa) — i significati dello stato
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe che si contano
>
> Approfondimento funzioni:
>
> * [vendite.fn_annulla_commessa_attivita](/dbzero/vendite/funzioni/fn_annulla_commessa_attivita) — da dove vengono le righe annullate
> * [script.fn_available_actions_commessa](/dbzero/script/funzioni/fn_available_actions_commessa) — che cosa si può fare sulla commessa

---

### 🎯 Scopo Principale

Dà in una lettura sola la testata di una commessa com'è adesso: chi è, in che stato è, che cosa quello stato permette, e quante righe ha
a ogni passo.

---

### Chi è, e in che stato

* Il **codice della commessa** e il **nome del cliente**. Il nome si compone come nel cruscotto della competenza, così la stessa
  commessa si chiama allo stesso modo ovunque. Se il cliente non si risolve resta vuoto, e la riga esce lo stesso.
* Lo **stato** e i suoi tre significati: se chiude la commessa, se la rende emittibile, se permette ancora di modificarne le righe.

⚠️ `stato_commessa` è il codice dello **stato**, `commessa_codice` quello della **commessa**.

---

### ⭐ I contatori del percorso non vedono le righe annullate, il totale sì

Approvate, non approvate e non emesse escludono le righe annullate, come fa ogni altra porta del dominio. Il filtro serve perché una
riga annullata conserva la sua approvazione: sono due assi distinti.

`total_attivita` conta invece tutte le righe che esistono. È l'unico numero da cui si vede che qualcosa è stato annullato: il totale è
più alto della somma di approvate e non approvate.

L'ultimo aggiornamento è il più recente fra quello della testata e quello delle righe.

---

### ⚠️ Che cosa oggi non copre

* **La commessa che non c'è, o che chi chiama non vede**, risponde `E_VALORE_MANCANTE`, «dato obbligatorio», e non che non è stata
  trovata (CO-6).
* **Le righe col prezzo da riallineare sono sempre zero.** Il contatore legge un segnale che oggi nessuno accende: zero non vuol dire
  che i prezzi sono allineati (CO-27).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — manca la commessa.
* `E_VALORE_MANCANTE` — la commessa non esiste o non si vede.

---

### Note di migrazione

* 2026-07-24 — arrivano il codice della commessa e il nome del cliente.
* 2026-07-28 — i contatori del percorso escludono le righe annullate (brief-annullamento-righe-manuali-commessa).

---

{% include-markdown "signature-core.md" %}
