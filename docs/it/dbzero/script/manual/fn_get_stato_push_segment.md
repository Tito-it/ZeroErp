## 📘 Documentazione Concettuale – Funzione `script.fn_get_stato_push_segment`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le attività di commessa, che dicono se un segmento è già stato inviato
>
> Approfondimento funzioni:
>
> * [vendite.fn_list_ordini_da_pushare](/dbzero/vendite/funzioni/fn_list_ordini_da_pushare) — una lista del push: elegge solo i segmenti liberi
> * [vendite.fn_ddt_push_diagnosi](/dbzero/vendite/funzioni/fn_ddt_push_diagnosi) — la diagnosi della bolla, da cui la sua lista del push deriva
> * [script.fn_available_actions_ordine](/dbzero/script/funzioni/fn_available_actions_ordine) — una capability che spegne «Invia a commessa» con questo verdetto

---

### 🎯 Scopo Principale

Classifica una riga di documento rispetto alle attività di commessa: libera (nessuna attività viva), allocata (attività vive, non tutte fatturate) o emessa (attività vive tutte fatturate).

È la sede unica del predicato «già inviato»: liste del push, diagnosi della bolla, capability e viste dello smistamento leggono lo stesso verdetto.

---

### Che cosa vuol dire ogni valore

* **Libera**: nessuna attività viva. La riga non è mai stata instradata in commessa, oppure lo è stata e l'attività è stata ritirata. Solo una riga libera è eleggibile per il push.
* **Allocata**: ci sono attività vive, non tutte fatturate: la riga è stata inviata ed è in attesa della fatturazione.
* **Emessa**: ci sono attività vive, e sono tutte fatturate.

---

### ⭐ Un'attività annullata non occupa il segmento

Un'attività annullata nasce dal ritiro all'annullo del documento a monte (che è morto, e le liste lo escludono per stato) o della commessa (e allora il documento a monte deve tornare spingibile); l'annullo è irreversibile. Per questo la funzione esclude le attività annullate, e non elenca gli stati vivi: uno stato nuovo occupa, solo il ritiro libera.

---

### Quale chiave si confronta

Il parametro è la chiave completa del segmento, quella che emette la lista. Per un contratto è la chiave del pezzo di canone, che porta il giorno d'inizio: ogni pezzo ha la sua chiave.

Il confronto prende la chiave esatta e quelle con un suffisso di componente (le attività dei componenti di un kit) o di rettifica (le note di credito). Il suffisso di rettifica non è cosmesi: su una partita fatturata dalla corsia dell'ordine il segmento della bolla non ha un'attività normale, e senza il suffisso resterebbe libero anche a nota di credito emessa; a impedire una seconda spinta resterebbe solo il controllo sullo stato dell'ordine.

---

### ⚠️ Perché è scritta così: l'indice sotto la policy

Le attività di commessa sono sotto RLS, e la diagnosi della bolla chiama la funzione per ogni riga. Sotto una policy il database usa un indice solo con clausole che non possono far trapelare righe invisibili, e un confronto con jolly non lo è. Per questo:

* si entra dall'uguaglianza sulla base del segmento (una colonna generata e indicizzata della tabella), calcolata sul parametro: la stima viene dalle statistiche anche quando la chiave arriva come parametro;
* il confronto dei suffissi è scritto come intervallo sui byte, con operatori che reggono sotto la policy, e non con un confronto a jolly. Un test controlla che il corpo non ne contenga.

È pura: nessuna scrittura, nessun errore. Il corpo è compilato, quindi le sue dipendenze sono registrate e una rinomina della tabella viene rifiutata.

---

### Test

* `db/pgtap/script/test-fn-get-stato-push-segment-v1.sql` — i tre valori con e senza suffissi, il vicino numerico che non si confonde, il suffisso ignoto, e la forma del corpo senza confronti a jolly.
* `db/pgtap/vendite/test-annullo-commessa-v1.sql` — l'attività annullata che libera il segmento.
* `db/pgtap/vendite/test-push-list-gia-inviato-v1.sql` — le liste del push che non rielencano un segmento già inviato.

---

### Note di migrazione

* 2026-07-19 — nasce per unire due forme divergenti del predicato «già inviato», che rielencavano righe già spinte e riproponevano «Invia a commessa».
* 2026-08-18 — riconosce il suffisso delle rettifiche.
* 2026-09-21 — il confronto dei suffissi diventa un intervallo sui byte, per usare l'indice sotto la policy.
* 2026-10-10 — si entra dalla base del segmento.
* 2026-10-12 — un'attività annullata non occupa più il segmento; le viste dello smistamento e la lista dei consumi passano a questa funzione.
* 2026-12-19 — la chiave del pezzo di contratto porta il giorno d'inizio invece del mese.

---

{% include-markdown "signature-core.md" %}
