## 📘 Documentazione Concettuale – Funzione `script.fn_get_user_actions_map`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_get_permessi_effettivi_azioni](/dbzero/script/funzioni/fn_get_permessi_effettivi_azioni) — la catena delle azioni, scritta una volta
> * [script.fn_check_azione_processo](/dbzero/script/funzioni/fn_check_azione_processo) — il controllo puntuale, che legge la stessa sede
> * [script.fn_get_user_profile](/dbzero/script/funzioni/fn_get_user_profile) — il profilo di `/me/`, che porta questa mappa
> * [ui.fn_resolve_dashboard_config](/dbzero/ui/funzioni/fn_resolve_dashboard_config) — la dashboard, che filtra i suoi elementi con questa mappa
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — la catena delle azioni e il tetto d'area

---

### 🎯 Scopo Principale

Restituisce in una sola chiamata tutte le azioni di processo attive di un operatore, ciascuna con la risposta sì o no. Alimenta le azioni abilitate di `/me/` e la dashboard.

---

### ⭐ Non contiene la regola

Aggrega le risposte di `fn_get_permessi_effettivi_azioni`, la stessa sede che legge il controllo puntuale: la mappa e il controllo non possono dissentire, e il frontend legge la risposta senza ricalcolarla. Le azioni spente del catalogo non compaiono.

---

### Codici errore

`E_ADMIN_VALIDAZIONE` — l'utente manca o non è un id valido.

---

### Note di migrazione

* 2026-10-04 — smette di avere una catena sua e legge la sede unica, che porta il tetto d'area.

---

{% include-markdown "signature-core.md" %}
