## 📘 Documentazione Concettuale – Funzione `script.fn_get_user_permissions_map`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.aree_funzionali](/dbzero/config/tabelle/aree_funzionali) — le aree attive, una chiave ciascuna
> * [config.user_override_aree](/dbzero/config/tabelle/user_override_aree) — l'override individuale su un'area
>
> Approfondimento funzioni:
>
> * [script.fn_get_permessi_effettivi_aree](/dbzero/script/funzioni/fn_get_permessi_effettivi_aree) — la sede della catena d'area, da cui legge
> * [script.fn_resolve_livello_area](/dbzero/script/funzioni/fn_resolve_livello_area) — il livello su un'area sola, dalla stessa sede
> * [script.fn_get_permessi_ereditati_aree](/dbzero/script/funzioni/fn_get_permessi_ereditati_aree) — ciò che l'operatore avrebbe dal solo profilo
> * [script.fn_get_user_profile](/dbzero/script/funzioni/fn_get_user_profile) — il profilo di `/me/`, che porta questa mappa
> * [ui.fn_resolve_dashboard_config](/dbzero/ui/funzioni/fn_resolve_dashboard_config) — la dashboard, che filtra i suoi elementi con questa mappa
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — la catena d'area

---

### 🎯 Scopo Principale

Restituisce in una sola chiamata il livello d'accesso di un operatore su ogni area funzionale attiva. Alimenta i permessi d'area di `/me/` e la dashboard.

---

### La catena è quella d'area

La mappa non calcola niente da sé: legge la sede della catena d'area, `fn_get_permessi_effettivi_aree`, e ne rende il livello per ogni area accesa. Per questo dice sempre la stessa cosa di `fn_resolve_livello_area`, che legge dalla stessa sede.

Le aree spente non compaiono. La chiave di ogni area è il suo schema.

---

### ⚠️ Che cosa oggi non copre

* **Una veste di contesto con un valore che non è un ruolo applicativo** non dà tutto BLOCCATO come le altre vesti non OPERATORE: la lettura del contesto si interrompe con un errore grezzo di conversione.

---

### Codici errore

`E_ADMIN_VALIDAZIONE` — l'utente manca o non è un id valido.

---

### Test

* `db/pgtap/script/test-permessi-effettivi-aree-v1.sql`: la mappa è fatta delle righe accese della sede, e l'area spenta non c'è.
* `db/pgtap/script/test-fn-get-permessi-ereditati-v1.sql`: su tutte le aree attive la mappa coincide con la catena d'area, o dà BLOCCATO dove nessun profilo copre l'area.

---

### Note di migrazione

* 2026-04-10 — da un giro sulle aree che chiamava la catena una volta per ciascuna a un calcolo unico su tutte le aree.
* 2026-04-21 — entra il controllo della veste di contesto.
* 2026-09-25 — l'ereditato si legge dalla sua sede, e conta solo la veste OPERATORE: prima contavano i profili di tutte le vesti dell'utente.
* 2026-12-23 — la catena si legge dalla sua sede, `fn_get_permessi_effettivi_aree`: la copia che la mappa teneva è ritirata.

---

{% include-markdown "signature-core.md" %}
