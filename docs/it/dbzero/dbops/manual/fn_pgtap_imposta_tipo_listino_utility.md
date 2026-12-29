## 📘 Documentazione Concettuale – Funzione `dbops.fn_pgtap_imposta_tipo_listino_utility`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [config.fn_imposta_tipo_listino_utility](/dbzero/config/manual/fn_imposta_tipo_listino_utility) — il verbo che chiama
> * [dbops.fn_pgtap_entra_come_super_admin](/dbzero/dbops/manual/fn_pgtap_entra_come_super_admin) / [dbops.fn_pgtap_rimetti_contesto](/dbzero/dbops/funzioni/fn_pgtap_rimetti_contesto) — il contesto del SUPER_ADMIN di fixture
>
> Guide:
>
> * [Come si scrive un test pgTAP](/guide/pgtap-come-si-scrive-un-test) — i builder

---

### 🎯 Scopo Principale

In un pgTAP, ammette o spegne un tipo di listino per un'utility. La matrice
`config.listini_tipologie_utilities` è in sola lettura per l'applicazione, e i test girano come applicazione: la
fixture che deve far nascere un listino su una coppia nuova passa di qui.

```sql
-- ammette (il default)
SELECT dbops.fn_pgtap_imposta_tipo_listino_utility(<utility_id>, <tipologia_id>);
-- spegne
SELECT dbops.fn_pgtap_imposta_tipo_listino_utility(<utility_id>, <tipologia_id>, false);
```

Entra come SUPER_ADMIN di fixture, chiama il verbo vero, e rimette il contesto di prima, anche in errore.
Rende ciò che rende il verbo: l'`id` della riga. Un rifiuto del verbo arriva al test com'è.

---

### ⚠️ Due cose da sapere

* **Chiamare prima, asserire dopo.** Un'istruzione che chiama il builder e nella stessa legge la matrice non vede
  ciò che il builder ha appena scritto: la chiamata va in un'istruzione sua (un `CREATE TEMP TABLE … AS SELECT`
  che ne tiene l'`id`), la lettura in quella dopo.
* **Un test con vincoli differiti aperti e un SUPER_ADMIN suo non lo usa.** Il primo ingresso da SUPER_ADMIN della
  transazione crea una persona e rimette i vincoli `IMMEDIATE`. Quel test chiama il verbo dal suo contesto, come fa
  `db/pgtap/dbops/test-guard-attivo-occhi-del-proprietario-v1.sql`.

---

### Test

* `db/pgtap/config/test-tipi-listino-utility-v1.sql`, asserzioni 15-17 e 19-22 — la riga nasce, si spegne e si
  riaccende, e dopo il builder il contesto è di nuovo quello dell'operatore.

---

### Note di migrazione

* 2026-12-29 — nasce (`brief-db-be-fe-tipi-di-listino-per-utility`).

---

{% include-markdown "signature-core.md" %}
