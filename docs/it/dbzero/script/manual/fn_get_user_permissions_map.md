## 📘 Documentazione Concettuale – Funzione `script.fn_get_user_permissions_map`

> **Ultimo aggiornamento**: 20 dicembre 2026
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
> * [script.fn_resolve_livello_area](/dbzero/script/funzioni/fn_resolve_livello_area) — la catena d'area su un'area sola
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

Per ogni area attiva vale la stessa catena di `fn_resolve_livello_area`, nello stesso ordine: una sessione in una veste che non è OPERATORE dà tutto BLOCCATO; senza una veste OPERATORE attiva, tutto BLOCCATO; il super admin ha TUTTO; poi l'override individuale valido alla data operativa; poi l'ereditato dal profilo della sola veste OPERATORE (`fn_get_permessi_ereditati_aree`); altrimenti BLOCCATO.

Le aree spente non compaiono. La chiave di ogni area è il suo schema.

---

### ⚠️ Che cosa oggi non copre

* **La catena è una copia.** La mappa non legge `fn_resolve_livello_area`: ricalcola da sé contesto, identità, super admin, override ed ereditato. Oggi le due copie coincidono, ma una correzione fatta su una non arriva all'altra da sola. Per gli oggetti e le azioni le mappe leggono invece una sede unica.
* **Una veste di contesto con un valore che non è un ruolo applicativo** non dà tutto BLOCCATO come le altre vesti non OPERATORE: la lettura del contesto si interrompe con un errore grezzo di conversione.

---

### Codici errore

`E_ADMIN_VALIDAZIONE` — l'utente manca o non è un id valido.

---

### Test

`db/pgtap/script/test-fn-get-permessi-ereditati-v1.sql`: su tutte le aree attive la mappa coincide con la catena d'area, o dà BLOCCATO dove nessun profilo copre l'area.

---

### Note di migrazione

* 2026-04-10 — da un giro sulle aree che chiamava la catena una volta per ciascuna a un calcolo unico su tutte le aree.
* 2026-04-21 — entra il controllo della veste di contesto.
* 2026-09-25 — l'ereditato si legge dalla sua sede, e conta solo la veste OPERATORE: prima contavano i profili di tutte le vesti dell'utente.

---

{% include-markdown "signature-core.md" %}
