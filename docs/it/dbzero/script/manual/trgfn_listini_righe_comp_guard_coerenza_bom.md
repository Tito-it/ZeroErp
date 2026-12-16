# trgfn_listini_righe_comp_guard_coerenza_bom

> **Ultimo aggiornamento**: 16 dicembre 2026
>
> **Vedi anche**
>
> - [vendite.listini_righe_componenti](/dbzero/vendite/manual/listini_righe_componenti) — tabella su cui il trigger opera
> - [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — sorgente verità BoM
> - [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — padre e figlio per check IVA e is_composito
> - [script.fn_log_and_raise_error](/dbzero/script/funzioni/fn_log_and_raise_error) — gestione errori strutturata

## Scopo

Esegue 4 guard di coerenza (1–4) per garantire che ogni riga inserita o aggiornata in `vendite.listini_righe_componenti` sia allineata con la BoM del catalogo. È il punto di verità centralizzato per l'integrità della tabella bundle: senza questi guard, le colonne denorm (`articolo_padre_id`, `articolo_figlio_id`) potrebbero divergere dalla BoM.

> La coerenza IVA padre=figlio **non** è più verificata qui: era il Guard 5, rimosso il 2026-06-03 perché ridondante. L'invariante è garantito a punto unico alla sorgente da [`catalogo.trgfn_articoli_componenti_guard_componente`](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_guard_componente) (motivo `E_BOM_IVA_DISCORDANTE`, INSERT + riattivazione) e [`catalogo.trgfn_articoli_guard_iva_bom_attiva`](/dbzero/catalogo/funzioni/trgfn_articoli_guard_iva_bom_attiva).

---

## Schema DB

`script` (funzione generica cross-dominio)

## Firma

```sql
CREATE OR REPLACE FUNCTION script.trgfn_listini_righe_comp_guard_coerenza_bom()
RETURNS trigger
LANGUAGE plpgsql
```

## Trigger associato

| Attributo | Valore |
| --- | --- |
| Nome trigger | `trg_listrighe_comp_a10_guard_coerenza_bom_ins_upd` |
| Tabella | `vendite.listini_righe_componenti` |
| Evento | `BEFORE INSERT OR UPDATE` |
| Fase | `_a10_` (guard) |
| Scope | `FOR EACH ROW` |

---

## Guard attivi

| # | Condizione verificata | Causa errore se fallisce |
| --- | --- | --- |
| 1 | `articolo_componente_id` esiste in `catalogo.articoli_componenti` e `attivo = TRUE` | `articolo_componente_id non trovato o non attivo` |
| 2 | `NEW.articolo_padre_id = ac.prodotto_id` (denorm coerente) | `articolo_padre_id non coincide con BoM.prodotto_id` |
| 3 | `NEW.articolo_figlio_id = ac.componente_id` (denorm coerente) | `articolo_figlio_id non coincide con BoM.componente_id` |
| 4 | `padre.is_composito = TRUE` | `articolo padre non e'' composito` |
| ~~5~~ | ~~`figlio.iva_id = padre.iva_id`~~ | **RIMOSSO** (20260603-03): coerenza IVA garantita a punto unico alla sorgente `articoli_componenti` (guard IVA su INSERT+riattivazione, guard B su `iva_id`, freeze struttura). Il ri-controllo a valle era ridondante |
| ~~6~~ | ~~`NEW.validita ⊆ ac.validita`~~ | **RIMOSSO** (20260514-13): sostituito dalla temporal FK `fk_listrighe_comp_articoli_comp_temporal` su `(articolo_componente_id, PERIOD validita)` → `articoli_componenti (id, PERIOD validita)` |
| ~~7~~ | ~~periodo della riga dentro quello della versione~~ | **RITIRATO** (20261216-22): il prezzo di un componente porta il periodo del legame, non quello della versione |

Tutti i guard attivi sollevano `E_LISTINO_COMPONENTE_COERENZA_BOM` (447) con la causa specifica nel contesto JSON.

---

## Logica di esecuzione

La funzione legge in una **singola query** il legame di distinta e l'articolo padre, cioè tutto ciò che serve ai
guard 1–4. La versione del listino non si legge: il periodo della riga non si confronta con quello della versione.

---

## Codici errore

| Codice | ID | Quando |
| --- | --- | --- |
| `E_LISTINO_COMPONENTE_COERENZA_BOM` | 447 | Qualsiasi guard attivo fallisce; la causa specifica è nel contesto JSON |

Il campo `causa` nel contesto JSON identifica quale guard ha prodotto l'errore.

---

## Dipendenze

| Oggetto | Tipo | Motivo |
| --- | --- | --- |
| `catalogo.articoli_componenti` | Tabella | Sorgente verità BoM (guard 1–4) |
| `catalogo.articoli` | Tabella | `is_composito` del padre (guard 4) |
| `fk_listrighe_comp_articoli_comp_temporal` | FK temporale PG 18 | Sostituisce guard 6: containment `riga.validita ⊆ ac.validita` garantito per costruzione |
| `script.fn_log_and_raise_error` | Funzione | Registrazione e raise strutturato dell'errore |

---

## Note operative

- **Guard 6 rimosso (20260514-13)**: il containment `riga.validita ⊆ ac.validita` era ridondante con la temporal FK `fk_listrighe_comp_articoli_comp_temporal` introdotta in PG 18. La FK garantisce la proprietà per costruzione, senza codice procedurale.
- **Guard 7 ritirato (`20261216-22`)**: chiedeva che il periodo della riga stesse dentro quello della versione. Il prezzo di un componente porta il periodo del suo **legame** di distinta, e può quindi cominciare prima della versione o finire dopo. Chi legge un prezzo passa sempre dalla versione, che dice da sola quando vale.
- **Guard 5 rimosso (20260603-03)**: la coerenza IVA padre=figlio è ora garantita a punto unico alla sorgente `catalogo.articoli_componenti`. Con guard IVA su INSERT+riattivazione (oggi il guard di tabella della distinta, `catalogo.trgfn_articoli_componenti_guard_componente`), guard B su `iva_id` (`trgfn_articoli_guard_iva_bom_attiva`) e freeze struttura (`componente_id` immutabile), una BoM attiva non può avere padre e figlio a IVA diversa: il ri-controllo nel listino era ridondante e creava asimmetria con i guard documento (che non controllano l'IVA).

---

## Storico revisioni

| Rev | Migration | Modifica |
| --- | --- | --- |
| 2026-05-13 | 20260513-19 | Creazione — guards 1–7, due query separate |
| 2026-05-14 | 20260514-05 | STORED generated su `listini_righe_componenti`: guards 6+7 usano `valido_dal/valido_al` invece di `NEW.validita` (NULL nei BEFORE trigger) |
| 2026-05-14 | 20260514-13 | Guard 6 rimosso — sostituito da temporal FK |
| 2026-05-14 | 20260514-14 | Ottimizzazione: unica query con LEFT JOIN (elimina round-trip extra per guard 7) |
| 2026-05-15 | 20260515-01 | Fix COALESCE simmetrico su `v_new_validita`: corregge mismatch `upper_inf=true` vs `upper='infinity'::date` in `@>` quando `valido_al = NULL` |
| 2026-06-03 | 20260603-03 | Guard 5 rimosso (coerenza IVA a punto unico alla sorgente); eliminati JOIN `a_figlio` e colonne `iva_id` dalla query |
| 2026-12-16 | 20261216-22 | Guard 7 ritirato: il periodo della riga è quello del legame. Dalla query esce la versione |
