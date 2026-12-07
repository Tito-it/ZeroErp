{% include-markdown "it/dbzero/script/manual/fn_doc_testata_in_stato.md" %}
# ⚙️ Funzione `fn_doc_testata_in_stato`

```sql
CREATE FUNCTION fn_doc_testata_in_stato(p_tabella regclass, p_stato text, p_sempre jsonb, p_id text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_doc_testata_in_stato(p_tabella regclass, p_stato text, p_sempre jsonb DEFAULT '[]'::jsonb, p_id text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 WITH sempre AS (
          SELECT s.colonna,
             s.k AS ordine
            FROM jsonb_array_elements_text(COALESCE(fn_doc_testata_in_stato.p_sempre, '[]'::jsonb)) WITH ORDINALITY s(colonna, k)
         ), lucchetto AS (
          SELECT DISTINCT u.colonna
            FROM unnest(dbops.fn_lucchetto_colonne(fn_doc_testata_in_stato.p_tabella, fn_doc_testata_in_stato.p_id)) u(colonna)
         ), nominate AS (
          SELECT (x.e ->> 'colonna'::text) AS colonna,
             (script.fn_doc_lock_colonna_bloccata(m.regola, fn_doc_testata_in_stato.p_stato, ARRAY[(x.e ->> 'colonna'::text)]) IS NULL) AS aperta,
             row_number() OVER (ORDER BY m.trigger_nome, x.k) AS ordine
            FROM (script.fn_doc_lock_montaggi(fn_doc_testata_in_stato.p_tabella) m(trigger_nome, regola)
              CROSS JOIN LATERAL jsonb_array_elements((m.regola -> 'colonne'::text)) WITH ORDINALITY x(e, k))
           WHERE ((m.regola ->> 'building_block'::text) = 'TESTATA'::text)
         ), elenco AS (
          SELECT s.colonna,
             1 AS gruppo,
             s.ordine
            FROM sempre s
         UNION ALL
          SELECT l.colonna,
             2,
             row_number() OVER (ORDER BY l.colonna) AS row_number
            FROM lucchetto l
         UNION ALL
          SELECT n.colonna,
             3,
             n.ordine
            FROM nominate n
           WHERE (NOT n.aperta)
         ), primo AS (
          SELECT DISTINCT ON (e.colonna) e.colonna,
             e.gruppo,
             e.ordine
            FROM elenco e
           ORDER BY e.colonna, e.gruppo, e.ordine
         )
  SELECT jsonb_build_object('modificabile', COALESCE(( SELECT bool_or(n.aperta) AS bool_or
            FROM nominate n), false), 'non_modificabili', COALESCE(( SELECT jsonb_agg(p.colonna ORDER BY p.gruppo, p.ordine) AS jsonb_agg
            FROM primo p), '[]'::jsonb)) AS jsonb_build_object;
END

COMMENT ON FUNCTION script.fn_doc_testata_in_stato(p_tabella regclass, p_stato text, p_sempre jsonb, p_id text)
IS 'Building block: la testata del documento p_id in p_stato (codice_interno), letta da cio'' che il database rifiuta. jsonb {modificabile, non_modificabili}: non_modificabili = p_sempre (le colonne che la capability dichiara non modificabili e che nessun lock nomina), poi il lucchetto di colonna del documento (dbops.fn_lucchetto_colonne: il lucchetto vivo della tabella, fermo in ogni stato, codice_interno compreso, e le regole condizionali attive che valgono per il documento), poi le colonne nominate dal montaggio del lock di testata che in p_stato non si cambiano (script.fn_doc_lock_montaggi, decisione di script.fn_doc_lock_colonna_bloccata), nell''ordine del montaggio; senza doppioni, ogni colonna al primo posto in cui compare. modificabile = almeno una colonna nominata dal montaggio si cambia in p_stato (in bozza tutte; senza lock di testata false). p_id NULL e'' una domanda senza documento: una regola condizionale attiva conta come bloccata. La leggono le capability di ordine, DDT, contratto, offerta, preventivo e reso (script.fn_available_actions_*), che passano sempre l''id: il form blocca le stesse colonne che il database rifiuterebbe.';
```

</div>

---
{% include-markdown "signature-core.md" %}
