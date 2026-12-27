## 📘 Documentazione Concettuale – Funzione `pratiche.fn_check_profilo_richiesto`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.template_flussi](/dbzero/pratiche/tabelle/template_flussi) — dove lo step dichiara il profilo
>
> Approfondimento funzioni:
>
> * [pratiche.trgfn_flussi_guard_profilo_richiesto](/dbzero/pratiche/funzioni/trgfn_flussi_guard_profilo_richiesto) — il guard che rifiuta l'assegnazione
> * [pratiche.fn_coda_lavoro_operatore](/dbzero/pratiche/funzioni/fn_coda_lavoro_operatore) — la coda che non propone lo step
> * [script.fn_is_super_admin_account](/dbzero/script/funzioni/fn_is_super_admin_account) — chi è `SUPER_ADMIN`
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — lo step riservato a un profilo

---

### 🎯 Scopo Principale

Risponde a una domanda: questa risorsa umana ha il profilo che lo step chiede? Uno step che non chiede un profilo va bene per
tutti. L'unico profilo che uno step può chiedere è `SUPER_ADMIN`.

⭐ **Una regola sola per chi rifiuta e per chi propone.** La leggono il guard sull'assegnatario e la coda di lavoro: la coda non
può proporre ciò che il guard poi rifiuta.

Guarda la credenziale della risorsa umana, non l'utente che sta agendo. Risponde sì o no, mai `NULL`, e non solleva errori.

---

### Test

* `pratiche/test-coda-profilo-richiesto-v1`
* `pratiche/test-richiesta-amministratore-verbi-v1`

---

### Note di migrazione

* 2026-12-27 — nasce con lo step riservato a un profilo (brief-db-richiesta-all-amministratore).

---

{% include-markdown "signature-core.md" %}
