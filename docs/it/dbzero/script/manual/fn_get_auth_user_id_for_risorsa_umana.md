## 📘 Documentazione Concettuale – Funzione `script.fn_get_auth_user_id_for_risorsa_umana`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste OPERATORE che porta la credenziale
> * [anagrafiche.risorse_umane](/dbzero/anagrafiche/tabelle/risorse_umane) — la risorsa umana di partenza
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_notify_cambio_reparto](/dbzero/anagrafiche/funzioni/fn_notify_cambio_reparto) — il chiamante
> * [script.fn_get_uo_id_for_user](/dbzero/script/funzioni/fn_get_uo_id_for_user) — la gemella nel verso opposto (utente → risorsa umana → UO)
> * [script.fn_veste_di_riferimento](/dbzero/script/funzioni/fn_veste_di_riferimento) — la regola «quale veste si guarda» dal lato della credenziale
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — risorsa umana, veste e credenziale

---

### 🎯 Scopo Principale

Dice quale credenziale ha una risorsa umana: segue la catena risorsa umana → ruolo del soggetto → veste OPERATORE
→ credenziale, e restituisce NULL se la risorsa non ha una veste operatore.

---

### ⭐ Non guarda se la veste è accesa

La risposta comprende anche una veste spenta: chi la chiama vuole la persona collegata anche quando l'accesso è
spento (la notifica del cambio di reparto deve poterla nominare). Se la risorsa ha più vesti operatore vince
l'accesa, poi la spenta più recente (per data di inserimento, poi per id): è la regola comune di
`script.fn_veste_di_riferimento`, che fa la stessa domanda partendo dalla credenziale. Chi vuole solo le vesti accese filtra da sé.

Nessun guard sul parametro: un id che non esiste dà NULL.

---

### Chi la usa

* `anagrafiche.fn_notify_cambio_reparto`, per l'utente da avvisare quando una risorsa umana cambia reparto.

---

### Test

* `db/pgtap/script/test-veste-della-risorsa-umana-v1.sql` — veste accesa, veste spenta, risorsa assente, e l'ordine
  fra le vesti uguale a quello di `script.fn_veste_di_riferimento`. Il caso di due vesti spente con data e id in
  ordine opposto è costruito (casi 7 e 8): vince la più recente per data, non quella con l'id più alto.
* `db/pgtap/anagrafiche/test-risorse-umane-guard-identita-attiva-v1.sql` — la fixture creata dalla madre
  dell'operatore è legata nel verso risorsa umana → credenziale da questa funzione.

---

### Note di migrazione

* 2026-09-12 — nasce quando si ritira la vista `anagrafiche.risorse_umane_auth_user`, che due funzioni leggevano
  per la stessa catena; oggi la sincronizzazione dell'accesso delle risorse umane passa da
  `anagrafiche.fn_sync_auth_user_is_active` per ogni veste operatore, e il chiamante è uno.
* 2026-12-23 — fra le vesti spente vince la più recente per data di inserimento e poi per id, come in
  `script.fn_veste_di_riferimento`: prima l'ordine era solo per id.

---

{% include-markdown "signature-core.md" %}
