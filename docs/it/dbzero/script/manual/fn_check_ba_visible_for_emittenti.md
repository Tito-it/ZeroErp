## 📘 Documentazione Concettuale – Funzione `script.fn_check_ba_visible_for_emittenti`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — i conti di cui si chiede
>
> Approfondimento funzioni:
>
> * [script.fn_get_ba_emittente_sr_id](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id) — quale azienda fattura il conto: la regola sta lì
> * [script.fn_get_emittenti_scope_sr_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_sr_ids) — il perimetro in soggetto_ruolo, che il backend le passa
> * [script.fn_scope_ef_whitelist_via_efba](/dbzero/script/funzioni/fn_scope_ef_whitelist_via_efba) — la stessa domanda con la convenzione del perimetro
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto che usa la policy dei conti
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali) — quale azienda fattura un conto

---

### 🎯 Scopo Principale

Dice se un conto di fatturazione è visibile per un insieme di aziende autorizzate, espresse coi loro soggetto_ruolo. Restituisce sempre vero o falso, senza sollevare errori.

---

### La regola del conto non è scritta qui

Quale azienda fattura un conto lo decide `fn_get_ba_emittente_sr_id`: il legame specifico del conto; senza legame, in
una sessione, l'azienda dell'operatore che sta agendo; altrimenti l'azienda di default. Questa funzione chiede quella
risposta e guarda se sta fra le aziende autorizzate. Un conto mancante, o senza un'azienda risolta, non è visibile.

Così il filtro e l'etichetta dell'azienda mostrata accanto a un conto non possono dare due risposte diverse, e una
regola nuova del conto arriva qui senza modifiche.

---

### ⚠️ Qui `NULL` vuol dire «nessuno», non «tutti»

Nel resto del perimetro emittente un insieme `NULL` vuol dire «tutte le aziende». Qui no: un insieme `NULL` o vuoto dà
falso, e la risposta arriva prima di risolvere il conto. È chiuso in caso di errore, ma chi la chiama deve scrivere da
sé il ramo «tutte le aziende», prima di arrivare qui.

---

### Chi la usa

Nessun oggetto del database: la usano quattro repository del backend (conti di fatturazione, clienti, soggetti,
istanze delle utility), che scrivono ciascuno il ramo «perimetro `NULL` = tutti» e poi chiamano questa funzione col
perimetro di `fn_get_emittenti_scope_sr_ids`.

La policy dei conti non passa di qui: confronta lo stesso perimetro con l'azienda del conto usando
`fn_scope_ef_perimetro`. La ricerca universale non la chiama: il perimetro dei clienti lo applica la RLS della loro
tabella.

---

### ⚠️ Che cosa oggi non copre

* **È una seconda scrittura della regola della policy.** Il backend la applica sopra la RLS della stessa tabella, e
  con una convenzione del `NULL` opposta a quella del perimetro: il ramo «tutte le aziende» è ricostruito a mano in
  ogni repository. La stessa domanda, con la convenzione giusta, la fa la policy dei conti e l'adattatore
  `fn_scope_ef_whitelist_via_efba`.

---

### Test

* `db/pgtap/script/test-ba-emittente-risoluzione-v1.sql` — la risposta coincide con «l'azienda risolta del conto sta
  fra le autorizzate», in un senso e nell'altro.

---

### Note di migrazione

* 2026-08-18 — smette di scrivere da sé la regola del conto e la chiede a `fn_get_ba_emittente_sr_id`.
* 2026-09-13 — eredita il terzo livello della regola (l'azienda dell'operatore in sessione) e non è più dichiarata
  sicura per i piani paralleli, perché la regola delegata legge la sessione.
* 2026-10-08 — la ricerca universale smette di chiamarla e si affida alla RLS dei clienti.

---

{% include-markdown "signature-core.md" %}
