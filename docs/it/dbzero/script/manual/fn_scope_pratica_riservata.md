## 📘 Documentazione Concettuale – Funzione `script.fn_scope_pratica_riservata`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) — la pratica della richiesta
>
> Approfondimento funzioni:
>
> * [script.fn_scope_pratica_riservata_via](/dbzero/script/funzioni/fn_scope_pratica_riservata_via) — la stessa regola per le righe collegate
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — la regola dell'azienda, che resta
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — la richiesta all'amministratore nel motore delle pratiche

---

### 🎯 Scopo Principale

La regola di chi vede una pratica riservata: chi l'ha aperta e il `SUPER_ADMIN`. Una pratica non riservata passa sempre. La
usano le policy di `pratiche.pratiche`, accanto a quella dell'azienda: tolgono righe, non ne aggiungono.

---

### Leggere e modificare sono due regole

| Chi | Legge | Modifica |
| --- | --- | --- |
| Chi ha aperto la pratica | sì | no |
| `SUPER_ADMIN` | sì | sì |
| Gli altri | no | no |

La policy di modifica passa un utente vuoto, e resta il solo `SUPER_ADMIN`. Così chi ha chiesto non può chiudersi la richiesta
da sé.

La funzione è pura: chi guarda lo calcola la policy, una volta per istruzione. Non risponde mai `NULL`.

---

### Test

* `pratiche/test-richiesta-amministratore-riservatezza-v1`
* `script/test-policy-funzioni-cost-v1`

---

### Note di migrazione

* 2026-12-27 — nasce con la richiesta all'amministratore (brief-db-richiesta-all-amministratore).

---

{% include-markdown "signature-core.md" %}
