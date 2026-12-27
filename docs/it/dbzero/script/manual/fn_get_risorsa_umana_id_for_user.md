## 📘 Documentazione Concettuale – Funzione `script.fn_get_risorsa_umana_id_for_user`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste OPERATORE della credenziale
> * [anagrafiche.risorse_umane](/dbzero/anagrafiche/tabelle/risorse_umane) — il rapporto di lavoro
>
> Approfondimento funzioni:
>
> * [script.fn_get_auth_user_id_for_risorsa_umana](/dbzero/script/funzioni/fn_get_auth_user_id_for_risorsa_umana) — il verso opposto
> * [script.fn_get_uo_id_for_user](/dbzero/script/funzioni/fn_get_uo_id_for_user) — il reparto della stessa persona
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — risorsa umana, veste e credenziale

---

### 🎯 Scopo Principale

Dice qual è la risorsa umana di una credenziale: quella della sua veste OPERATORE accesa, col rapporto di lavoro acceso. Serve
a chi deve sapere «che cosa è assegnato a chi sta lavorando».

Rende `NULL` se non ce n'è una, per esempio per un utente tecnico, e non solleva: decide chi legge.

⚠️ Non guarda le date della veste e del rapporto. Se la veste sia utilizzabile oggi lo dice `script.fn_veste_utilizzabile`.

---

### Chi la usa

* `pratiche.fn_agenda_contesto`, per il lavoro assegnato a chi guarda;
* `pratiche.fn_chiudi_richiesta_amministratore`, che assegna a chi risponde una richiesta di nessuno.

---

### Test

* `pratiche/test-agenda-operatore-v1`
* `pratiche/test-richiesta-amministratore-verbi-v1`

---

### Note di migrazione

* 2026-12-27 — nasce togliendo la ricerca dalla chiusura della richiesta all'amministratore (brief-db-agenda-operatore-e-avvisi).

---

{% include-markdown "signature-core.md" %}
