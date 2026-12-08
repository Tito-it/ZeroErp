## 📘 Documentazione Concettuale – Funzione `vendite.trgfn_promo_articoli_guard_data_driven()`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
Approfondimento tabelle:
> [vendite.promo_articoli](/dbzero/vendite/tabelle/promo_articoli)
> [config.messaggi_errore](/dbzero/config/tabelle/messaggi_errore)
>
Approfondimento funzioni:
> [vendite.fn_promo_vincoli_temporali](/dbzero/vendite/funzioni/fn_promo_vincoli_temporali) — la regola del tempo: stato, colonne ferme, date minime
> [script.fn_capability_promo_articolo](/dbzero/script/funzioni/fn_capability_promo_articolo) — il form, che legge la stessa regola
> [vendite.trgfn_promo_articoli_guard_campi_fermi](/dbzero/vendite/funzioni/trgfn_promo_articoli_guard_campi_fermi) — la metà dei campi fermi (promo scaduta o iniziata), che parla prima
> [script.fn_log_and_raise_error](/dbzero/script/funzioni/fn_log_and_raise_error)
> `script.trgfn_guard_date_validita` — il guard comune dell'ordine delle date (automazione `DATE_VALIDITA`)
> [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2)
>
Pattern correlato:
> [vendite.trgfn_listini_versioni_guard_transizione_stato](/dbzero/vendite/funzioni/trgfn_listini_versioni_guard_transizione_stato)
> [vendite.trgfn_contratti_guard_transizione_stato](/dbzero/vendite/funzioni/trgfn_contratti_guard_transizione_stato)
>
Linee guida:
> [Linee guida SQL §7c — Ciclo stato + finestra di validita'](/linee-guida-sql)

### 🎯 Scopo Principale

(latest review 27-04-2026)

Le regole **data-driven** delle promo articoli (STADIO 0 del resolver
pricing v5) sono divise fra due funzioni:

* **questa**, `vendite.trgfn_promo_articoli_guard_data_driven()`, tiene
  il **valore**: le date non vanno nel passato. All'INSERT l'inizio
  (`valido_dal`) e' dopo oggi; in UPDATE un inizio cambiato e' dopo oggi
  e una fine (`valido_al`) cambiata non e' prima di oggi;
* [vendite.trgfn_promo_articoli_guard_campi_fermi](/dbzero/vendite/funzioni/trgfn_promo_articoli_guard_campi_fermi)
  tiene i **campi fermi**: su una promo scaduta nessun campo di dominio
  cambia (**immutabilita' terminale**); su una promo iniziata cambiano
  solo descrizione, `valido_al` e `meta` (**whitelist ristretta**).

«Oggi» e' il giorno operativo, `script.fn_data_operativa()`.

Le date minime non sono scritte qui: le dice
[vendite.fn_promo_vincoli_temporali](/dbzero/vendite/funzioni/fn_promo_vincoli_temporali),
la regola del tempo della promo, la stessa che legge la capability del
form. Questa funzione chiede i minimi di una promo che nasce (inizio dal
giorno dopo, fine dal giorno stesso) e li applica a ogni data che si
scrive.

Questa funzione e' applicata dal trigger
`trg_promo_articoli_a10_guard_data_driven_ins_upd`
(fase `_a10_`, `BEFORE INSERT OR UPDATE` `FOR EACH ROW`). Single trigger
per INSERT + UPDATE perche' la regola "no retroattivita'" e' la stessa
predicato (INSERT e' un caso degenere di UPDATE su promo FUTURA con OLD
assente). I campi fermi stanno nel trigger
`trg_promo_articoli_a03_guard_campi_fermi_upd` (fase `_a03_`,
`BEFORE UPDATE` `FOR EACH ROW`).

---

### ⭐ Chi parla prima

I trigger della stessa tabella girano in ordine di nome, e la fase nel
nome decide chi parla per primo. Il tempo non torna indietro: una promo
iniziata non torna futura, una scaduta non torna in corso. Per questo i
campi fermi (a03) parlano prima della chiave inesistente (a09) e dei
guard di valore (a10), fra cui questo: chi cambia l'articolo di una promo
scaduta, anche con un id che non esiste, riceve
`E_PROMO_SCADUTA_IMMUTABILE`; su una promo iniziata riceve
`E_PROMO_INIZIATA_CAMPI_RISTRETTI`.

Di conseguenza questa funzione non ha bisogno di conoscere lo stato
della promo: un inizio cambiato arriva qui solo su una promo futura,
una fine cambiata solo su una promo non scaduta.

A differenza dei guard gemelli `listini_versioni` e `contratti`, qui
**non esiste una colonna `stato`**: lo stato della promo
(FUTURA / INIZIATA / SCADUTA) e' **derivato dalle date**
`valido_dal` / `valido_al` e mai persistito. I campi fermi ricalcolano
lo stato a runtime da `OLD.valido_dal`/`OLD.valido_al` al momento
dell'UPDATE, chiedendolo alla regola del tempo.

---

### Stati derivati dalle date

Gli stati (FUTURA, INIZIATA, SCADUTA), i loro bordi e le colonne che
ciascuno ferma li descrive la regola,
[vendite.fn_promo_vincoli_temporali](/dbzero/vendite/funzioni/fn_promo_vincoli_temporali).

Nota: il resolver pricing
[`vendite.fn_resolve_prezzo_listino_v2`](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2)
filtra le promo applicabili tramite `validita @> data_riferimento`,
**indipendentemente** da qualunque flag di stato. La logica operativa e'
quindi gia' fail-safe sulle date; il guard fornisce **defense-in-depth**
applicativa contro UPDATE diretti SQL che porterebbero la promo in stato
incoerente con lo snapshot pricing gia' chiuso.

---

### Matrice regole

| Operazione | Stato (derivato OLD) | Vincolo | Errore | Chi lo dice |
| --- | --- | --- | --- | --- |
| INSERT | — | `NEW.valido_dal > oggi` | `E_PROMO_RETROATTIVA` | questa (a10) |
| UPDATE | SCADUTA  | nessun campo dominio mutabile (immutabile terminale) | `E_PROMO_SCADUTA_IMMUTABILE` | campi fermi (a03) |
| UPDATE | SCADUTA  | nessun campo dominio cambia (audit-only refresh: `data_update`/`user_update`/`tx_id`) | ammesso | campi fermi (a03) |
| UPDATE | INIZIATA | solo `descrizione`, `valido_al`, `meta` mutabili | `E_PROMO_INIZIATA_CAMPI_RISTRETTI` | campi fermi (a03) |
| UPDATE | non scaduta | nuovo `valido_al < oggi` (tentativo di pre-datare la chiusura) | `E_PROMO_RETROATTIVA` | questa (a10) |
| UPDATE | FUTURA  | tutti i campi mutabili; nuovo `valido_dal > oggi` | `E_PROMO_RETROATTIVA` | questa (a10) |

> Nota INIZIATA: l'unica via per "anticipare la chiusura" di una promo
> in corso e' impostare `valido_al = oggi`. Il giorno dopo la promo
> entra in SCADUTA per costruzione (semantica `valido_al` = ultimo
> giorno **incluso**).

---

### Logica operativa

Prima, in a03, i campi fermi: li descrive la pagina di
[vendite.trgfn_promo_articoli_guard_campi_fermi](/dbzero/vendite/funzioni/trgfn_promo_articoli_guard_campi_fermi).

Poi, in a10, questa funzione, che non deriva lo stato. Le date minime
le chiede alla regola del tempo, per una promo che nasce:

1. **`INSERT`**: l'inizio non e' prima del minimo (il giorno dopo oggi). Il vincolo
   `valido_al >= valido_dal` lo verifica il guard comune delle date
   (`script.trgfn_guard_date_validita`, automazione `DATE_VALIDITA`),
   e sotto di lui la colonna generata `validita`; non serve ripeterlo
   nel guard.

2. **`UPDATE`**: un `valido_dal` cambiato non e' prima del minimo
   dell'inizio (domani), un `valido_al` cambiato non e' prima del
   minimo della fine (oggi). Confronti `IS DISTINCT
   FROM` evitano falsi positivi su no-op.

3. Su violazione: `script.fn_log_and_raise_error` con codice + contesto
   JSONB e tre placeholder `%s` per il template messaggio (vedi
   [config.messaggi_errore](/dbzero/config/tabelle/messaggi_errore) id
   394/395/396). Nel contesto di `E_PROMO_RETROATTIVA` il campo `op`
   vale `INSERT` o `UPDATE`.

I due trigger sono **senza clausola `WHEN`**: scattano su ogni INSERT/UPDATE.
La protezione contro falsi positivi su no-op e' interna alla funzione
(confronti `IS DISTINCT FROM`), permettendo cosi' di lasciar passare
gli UPDATE applicativi che toccano solo le colonne audit.

---

### Errori sollevati

| Codice | Contesto | Quando | Chi lo dice |
| --- | --- | --- | --- |
| `E_PROMO_RETROATTIVA` | `op` (`INSERT` o `UPDATE`), `campo`, `valore`, `oggi`. Tre `%s` nel template (`config.messaggi_errore` id 394). | INSERT con `valido_dal <= oggi`; UPDATE con un `valido_dal` cambiato `<= oggi` o un `valido_al` cambiato `< oggi`. | questa (a10) |
| `E_PROMO_INIZIATA_CAMPI_RISTRETTI` | `promo_id`, `codice`, `valido_dal`, `oggi`. Tre `%s` nel template (id 395). | UPDATE su INIZIATA che tocca campi fuori whitelist. | campi fermi (a03) |
| `E_PROMO_SCADUTA_IMMUTABILE` | `promo_id`, `codice`, `valido_al`, `oggi`. Tre `%s` nel template (id 396). | UPDATE su SCADUTA con almeno una colonna dominio modificata. | campi fermi (a03) |

Tutti e tre i codici sono mappati lato backend in
`apps.core.services.error_policies`:

* `E_PROMO_RETROATTIVA` -> HTTP 400 + `highlight_form_fields`
* `E_PROMO_INIZIATA_CAMPI_RISTRETTI` -> HTTP 409 + `show_toast_error`
* `E_PROMO_SCADUTA_IMMUTABILE` -> HTTP 409 + `show_toast_error`

---

### Esempi

**1) Creazione promo programmata (ammessa):**

```sql
INSERT INTO vendite.promo_articoli(
    codice, descrizione, articolo_id, uom_id,
    tipo_variazione, valore_variazione, valido_dal, valido_al)
VALUES ('PROMO_2026Q3', 'Sconto estate', '...', 1,
        'PERCENTUALE', 15, CURRENT_DATE + 30, CURRENT_DATE + 90);
-- ok
```

**2) Tentativo di INSERT retroattivo (bloccato):**

```sql
INSERT INTO vendite.promo_articoli(
    codice, descrizione, articolo_id, uom_id,
    tipo_variazione, valore_variazione, valido_dal, valido_al)
VALUES ('PROMO_BACKDATE', 'Promo retroattiva', '...', 1,
        'PERCENTUALE', 10, CURRENT_DATE - 1, CURRENT_DATE + 30);
-- ERROR:  P0001 — Promo articolo: il campo valido_dal ha valore <data> antecedente o uguale a oggi (<oggi>).
```

**3) UPDATE descrizione su promo INIZIATA (ammesso):**

```sql
UPDATE vendite.promo_articoli
   SET descrizione = 'Descrizione corretta'
 WHERE id = 42;  -- promo con valido_dal=oggi-5, valido_al=oggi+10
-- ok
```

**4) UPDATE prezzo su promo INIZIATA (bloccato):**

```sql
UPDATE vendite.promo_articoli
   SET valore_variazione = 25
 WHERE id = 42;  -- promo INIZIATA
-- ERROR:  P0001 — Promo articolo 42 gia' iniziata (valido_dal=<...> <= oggi=<...>): solo descrizione, valido_al e meta sono modificabili.
```

**5) Chiusura anticipata di promo INIZIATA (pattern data-driven):**

```sql
-- Imposto valido_al = oggi: la promo e' gia' applicata oggi
-- (semantica "ultimo giorno incluso") e domani entra in SCADUTA.
UPDATE vendite.promo_articoli
   SET valido_al = CURRENT_DATE
 WHERE id = 42;
-- ok (rimane in INIZIATA fino a fine giornata; passa in SCADUTA dal giorno successivo)
```

**5-bis) Articolo inesistente su promo SCADUTA (bloccato dai campi fermi):**

```sql
UPDATE vendite.promo_articoli
   SET articolo_id = -1
 WHERE id = 42;  -- promo SCADUTA
-- ERROR:  P0001 — E_PROMO_SCADUTA_IMMUTABILE: i campi fermi (a03) parlano
-- prima della chiave inesistente (a09).
```

**6) UPDATE su promo SCADUTA (bloccato):**

```sql
UPDATE vendite.promo_articoli
   SET valido_al = CURRENT_DATE + 30
 WHERE id = 42;  -- promo con valido_al < oggi
-- ERROR:  P0001 — Promo articolo 42 scaduta (valido_al=<...> < oggi=<...>): non modificabile.
```

**7) UPDATE no-op su SCADUTA (ammesso):**

```sql
-- Nessun campo dominio cambia, solo audit refresh: il guard lo lascia
-- passare (es. tx_id manager dei trigger di sistema).
UPDATE vendite.promo_articoli
   SET descrizione = descrizione
 WHERE id = 42;  -- promo SCADUTA
-- ok
```

---

### Coerenza con lo snapshot pricing v5

Una promo gia' applicata su righe `commesse_attivita` lascia traccia
permanente nello **snapshot pricing v5** tramite la FK
`commesse_attivita.promo_id` + le colonne `prezzo_base_snapshot`,
`origine_prezzo`, etc. Il guard tutela questa traccia:

* **INIZIATA**: cambiare `tipo_variazione`/`valore_variazione`/`articolo`
  altererebbe la formula gia' applicata sulle righe attive del giorno.
* **SCADUTA**: cambiare qualunque campo dominio retroagirebbe sulla
  storia delle righe gia' chiuse che riferiscono la promo via FK.

Lo snapshot pricing in se' resta **frozen** (i valori puntuali non
vengono riletti dalla promo a posteriori), ma la coerenza fra
"promo sorgente" e "snapshot derivato" e' parte del contratto
applicativo del modello v5.

---

### Note operative

* **Due metà, due fasi**: i campi fermi (a03) dicono cio' che lo stato
  vieta, questa funzione (a10) il valore delle date. Lo stato lo
  conoscono solo i campi fermi, e lo chiedono alla regola del tempo.
* **Una regola, tre lettori**: lo stato, le colonne ferme e le date
  minime li dice `vendite.fn_promo_vincoli_temporali`; la leggono i due
  guard e la capability del form, che propone cio' che il guard accetta
  (linee-guida-sql §12.2).
* **Single trigger per INSERT + UPDATE**: dispatch via `TG_OP`. Pattern
  diverso dai gemelli listini-versioni/contratti che usano
  `BEFORE UPDATE OF stato` perche' qui non c'e' colonna stato e la
  regola e' la stessa per le due operazioni.
* **Defense-in-depth**: il backend `apps.vendite.services.promo_articoli_service.PromoArticoliService` applica le stesse regole a livello applicativo. Il guard DB garantisce uniformita' anche per UPDATE diretti SQL e script di manutenzione.
* **Nessuna clausola `WHEN`** sul trigger: la protezione contro falsi positivi e' interna alla fn (`IS DISTINCT FROM` per ogni colonna confrontata).
* **Pattern data-driven puro**: e' la variante "senza colonna stato" del pattern documentato in [linee-guida-sql §7c](/linee-guida-sql). I gemelli VARCHAR/FK trattano stato esplicito + finestra; qui la finestra **e'** lo stato.

---

### Test

* `db/pgtap/vendite/test-promo-articoli-guard-data-driven-v1.sql` — le
  regole delle due metà; i test 5b e 10b: un articolo inesistente su una
  promo SCADUTA o INIZIATA riceve il rifiuto dei campi fermi, che
  parlano prima della chiave inesistente.
* `db/pgtap/vendite/test-promo-vincoli-temporali-v1.sql` — la regola del
  tempo e i suoi tre lettori: la data minima dell'inizio (domani) passa
  su una promo futura.

---

### Note di migrazione

* 2026-12-08 — la funzione si divide in due: lo stato SCADUTA e
  INIZIATA passa a `vendite.trgfn_promo_articoli_guard_campi_fermi` (a03),
  qui restano le date nel passato (a10), senza derivare lo stato. Il
  campo `op` del contesto di `E_PROMO_RETROATTIVA` vale sempre `UPDATE`
  in modifica.
* 2026-12-08 — le date minime le dice `vendite.fn_promo_vincoli_temporali`
  (la regola del tempo, condivisa con la capability del form): stesso
  esito, stessi codici.

---

{% include-markdown "signature-core.md" %}

---
