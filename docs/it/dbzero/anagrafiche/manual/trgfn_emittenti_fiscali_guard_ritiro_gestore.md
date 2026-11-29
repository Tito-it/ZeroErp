## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_emittenti_fiscali_guard_ritiro_gestore`

> **Ultimo aggiornamento**: 29 novembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'azienda e la sua data di ritiro
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — il collegamento `is_default`, il gestore globale
>
> Guide:
>
> * [Gli Emittenti Fiscali](/guide/emittenti-fiscali) — il gestore globale, e il ritiro dell'azienda

---

### 🎯 Scopo Principale

Il **gestore globale** (il collegamento `is_default`, senza billing account) e una **data di ritiro**
(`emittenti_fiscali.obsoleto_dal`) non stanno sulla stessa azienda, nemmeno con una data futura.

Il gestore globale decide l'azienda dei billing account che **nasceranno** senza un'azienda di chi agisce. Su
un'azienda ritirata sarebbe una radice del nuovo, e dal giorno del ritiro ogni billing account di quel tipo
sarebbe respinto. Il conflitto si dice quando si scrive la data, non quel giorno.

---

### I due montaggi

| Tabella | Momento | Che cosa rifiuta | Campo |
| --- | --- | --- | --- |
| `anagrafiche.emittenti_fiscali` | `BEFORE INSERT OR UPDATE OF obsoleto_dal` | la data di ritiro sull'azienda che ha il gestore | `obsoleto_dal` |
| `anagrafiche.emittenti_fiscali_billing_account` | `BEFORE INSERT OR UPDATE OF emittente_soggetto_ruolo_id, is_default` | il gestore che nasce o si sposta su un'azienda con una data di ritiro | `emittente_soggetto_ruolo_id` |

Togliere la data passa sempre, e riscriverla uguale passa (si confronta il valore, non la menzione). Il rimedio è
«Rendi predefinita» su un'altra azienda, poi il ritiro.

Le due tabelle non hanno la row level security: le letture sono da invocante.

---

### Codici errore

* `E_EMITTENTE_RITIRO_GESTORE_GLOBALE` (conflitto di stato) — VARIADIC il codice dell'azienda; bersaglio
  sull'azienda.

---

### Test

* `db/pgtap/anagrafiche/test-emittente-ritirato-v1.sql` — l'azienda col gestore globale non riceve una data
  futura (test 24).

---

### Note di migrazione

* 2026-11-29 — nasce col ritiro dell'azienda (brief-db-revisione-anagrafiche §27.4 D-T12-4).

---

{% include-markdown "signature-core.md" %}
