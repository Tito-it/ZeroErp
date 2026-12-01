## 📘 Documentazione Concettuale – Funzione `vendite.fn_approva_commessa_attivita(...)`

> **Ultimo aggiornamento**: 1 dicembre 2026
>
> 👀 **Vedi anche**
>
[vendite.commesse](/dbzero/vendite/tabelle/commesse)
> [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita)
> [vendite.fn_cambia_stato_commessa](/dbzero/vendite/funzioni/fn_cambia_stato_commessa)
> [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa)

---
### 🎯 Scopo Principale
`vendite.fn_approva_commessa_attivita(p_commessa_id, p_righe_ids)` porta le righe
`commesse_attivita` da `stato_approvazione = 'BOZZA'` a `'APPROVATA'`.

È il **prerequisito di riga per l'emissione**: `fn_emit_attivita_fatturabili_da_commessa`
emette solo righe `APPROVATA`, e il guard transizione `→ PRONTA_FATTURAZIONE`
(`trgfn_commesse_guard_transizione`) richiede almeno una riga `APPROVATA` + `NON_EMESSA`.

La chiamano la madre dell'invio in commessa,
[`vendite.fn_rendi_commessa_emittibile`](/dbzero/vendite/funzioni/fn_rendi_commessa_emittibile), che subito
dopo porta la testata allo stato emittibile, e l'approvazione manuale delle righe dal backend. Nell'invio il
documento accettato è l'autorizzazione: le righe nate dall'invio si approvano senza un altro intervento.

---

### Regole principali

* Approva solo righe in `stato_approvazione = 'BOZZA'` **e** `stato_emissione = 'NON_EMESSA'`.
* `p_righe_ids` **opzionale**: `NULL` = tutte le righe `NON_EMESSA` della commessa; altrimenti
  solo le righe il cui `id` è nell'array.
* **Idempotente**: le righe già `APPROVATA` non rientrano nel `WHERE` → seconda invocazione
  ritorna 0.
* La commessa deve esistere.
* Chi approva non lo passa il chiamante: `user_update` delle righe lo scrive il trigger di
  audit, con l'operatore della sessione (GUC `app.jwt_user`).

---

### Parametri

| Parametro | Tipo | Note |
|-----------|------|------|
| `p_commessa_id` | `vendite.commesse.id%TYPE` | ID della commessa. Obbligatorio. |
| `p_righe_ids` | `bigint[]` | ID righe da approvare. Default `NULL` = tutte le `NON_EMESSA`. |

---

### 📦 Output

| Tipo | Descrizione |
|------|-------------|
| `integer` | Numero di righe effettivamente portate ad `APPROVATA` |

---

### Codici errore

| Codice | Quando |
|--------|--------|
| `E_COMMESSA_NON_TROVATA` | Commessa inesistente |

---

### Esempio d'uso

```sql
-- Approva tutte le righe non emesse della commessa
SELECT vendite.fn_approva_commessa_attivita(42);

-- Approva solo righe specifiche
SELECT vendite.fn_approva_commessa_attivita(42, ARRAY[1001, 1002]::bigint[]);
```

---

{% include-markdown "signature-core.md" %}
