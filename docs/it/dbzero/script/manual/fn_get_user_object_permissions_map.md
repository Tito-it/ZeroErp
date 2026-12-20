## 📘 Documentazione Concettuale – Funzione `script.fn_get_user_object_permissions_map`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.area_model_overrides](/dbzero/config/tabelle/area_model_overrides) — il catalogo degli oggetti, una chiave ciascuno
>
> Approfondimento funzioni:
>
> * [script.fn_get_permessi_effettivi_oggetti](/dbzero/script/funzioni/fn_get_permessi_effettivi_oggetti) — la catena degli oggetti, scritta una volta
> * [script.fn_get_user_profile](/dbzero/script/funzioni/fn_get_user_profile) — il profilo di `/me/`, che porta questa mappa
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — la catena degli oggetti e il tetto d'area

---

### 🎯 Scopo Principale

Restituisce in una sola chiamata il livello effettivo di un operatore su ogni oggetto del catalogo degli override. Alimenta i permessi per oggetto di `/me/`.

---

### ⭐ Il valore è già quello col tetto d'area

Il livello di ogni oggetto viene da `fn_get_permessi_effettivi_oggetti`: è il più restrittivo fra l'override sull'oggetto e il livello della sua area. Il frontend lo legge e basta, senza ricalcolare la catena. La chiave è l'oggetto, applicazione e modello insieme.

---

### Codici errore

`E_ADMIN_VALIDAZIONE` — l'utente manca o non è un id valido.

---

### Note di migrazione

* 2026-10-04 — fino ad allora restituiva solo gli override scritti, e il frontend ricalcolava il livello da sé; da allora porta il livello effettivo.

---

{% include-markdown "signature-core.md" %}
