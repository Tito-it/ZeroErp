## 📘 Documentazione Concettuale – Funzione `script.fn_scope_evento_agenda`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.eventi_agenda](/dbzero/pratiche/tabelle/eventi_agenda) — gli eventi
>
> Approfondimento funzioni:
>
> * [script.fn_get_uo_superiori_ids_for_user](/dbzero/script/funzioni/fn_get_uo_superiori_ids_for_user) — il reparto di chi guarda e quelli sopra
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto con le aziende di chi guarda
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — l'agenda dell'operatore

---

### 🎯 Scopo Principale

La regola di chi legge un evento dell'agenda. La usa la policy di `pratiche.eventi_agenda`, che le passa chi guarda già calcolato una
volta per istruzione.

* **Chi l'ha creato** lo legge sempre, qualunque azienda abbia scelto.
* **Un altro** lo legge se l'evento è `REPARTO`, il reparto dell'evento è il suo o uno sopra il suo, e l'azienda è nel suo perimetro.
* ⛔ Il `SUPER_ADMIN` non ha un ramo suo: un evento `PERSONALE` di un altro non lo legge.

⚠️ È il verso opposto della vista del reparto dell'agenda. Lì chi sta sopra vede il lavoro di chi sta sotto; qui chi condivide si rivolge al
suo reparto e a quelli sotto.

---

### Test

* `pratiche/test-eventi-agenda-v1`

---

### Note di migrazione

* 2026-12-28 — nasce con gli eventi dell'agenda (brief-db-agenda-operatore-e-avvisi).

---

{% include-markdown "signature-core.md" %}
