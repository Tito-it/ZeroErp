## 📘 Documentazione Concettuale – Funzione `script.fn_get_uo_superiori_ids_for_user`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.unita_organizzative](/dbzero/config/tabelle/unita_organizzative) — l'albero dei reparti
>
> Approfondimento funzioni:
>
> * [script.fn_get_uo_id_for_user](/dbzero/script/funzioni/fn_get_uo_id_for_user) — il reparto di un operatore
> * [script.fn_scope_evento_agenda](/dbzero/script/funzioni/fn_scope_evento_agenda) — chi legge un evento
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — l'agenda dell'operatore

---

### 🎯 Scopo Principale

Il reparto di un operatore e tutti quelli sopra, fino alla radice. Serve a chiedere «questo reparto è il mio, o uno sopra il mio?»,
cioè se una cosa condivisa con un reparto arriva a chi guarda.

Chi non ha un reparto riceve un elenco vuoto, mai `NULL`. Un ciclo nell'albero non la blocca.

---

### Test

* `pratiche/test-eventi-agenda-v1`

---

### Note di migrazione

* 2026-12-28 — nasce con gli eventi dell'agenda (brief-db-agenda-operatore-e-avvisi).

---

{% include-markdown "signature-core.md" %}
