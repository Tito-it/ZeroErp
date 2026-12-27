{% include-markdown "it/dbzero/pratiche/manual/fn_agenda_conteggi.md" %}
# ⚙️ Funzione `fn_agenda_conteggi`

```sql
CREATE FUNCTION fn_agenda_conteggi(p_vista text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_agenda_conteggi(p_vista text DEFAULT 'PERSONALE'::text)
 RETURNS TABLE(fascia text, giorni integer, numero bigint)
 LANGUAGE plpgsql
 STABLE ROWS 10
AS $function$
DECLARE
    v_ctx       record;
    v_perimetro bigint[];  -- il perimetro calcolato: nessuna colonna
BEGIN
    -- Scopo: quante voci per fascia, dalle stesse righe dell'agenda. Ogni
    --   fascia c'e' sempre, anche a zero.
    SELECT * INTO STRICT v_ctx FROM pratiche.fn_agenda_contesto(p_vista);

    RETURN QUERY
    SELECT e.e_fascia, e.e_giorni, count(v.fascia)
      FROM (VALUES (1, 'RISPOSTA',   NULL::integer),
                   (2, 'SCADUTA',    NULL),
                   (3, 'OGGI',       0),
                   (4, 'PRESTO',     v_ctx.giorni_presto),
                   (5, 'PROSSIMA',   v_ctx.giorni_prossima),
                   (6, 'OLTRE',      NULL),
                   (7, 'SENZA_DATA', NULL),
                   (8, 'IN_ATTESA',  NULL),
                   (9, 'SOSPESA',    NULL)) e(e_ordine, e_fascia, e_giorni)
      LEFT JOIN pratiche.fn_agenda_voci(p_vista) v ON v.fascia = e.e_fascia
     GROUP BY e.e_ordine, e.e_fascia, e.e_giorni
     ORDER BY e.e_ordine;

    -- Quelle da prendere: i criteri sono della coda di lavoro, che risponde
    --   per un'azienda alla volta.
    IF v_ctx.legge_attivita AND NOT v_ctx.di_reparto THEN
        v_perimetro := script.fn_get_emittenti_scope_pk_ids(v_ctx.auth_user_id);
        RETURN QUERY
        SELECT 'DA_PRENDERE'::text, NULL::integer, count(*)
          FROM anagrafiche.emittenti_fiscali ef
         CROSS JOIN LATERAL pratiche.fn_coda_lavoro_operatore(v_ctx.risorsa_umana_id, ef.id) c
         WHERE script.fn_scope_ef_perimetro(v_perimetro, ef.id)
           AND c.livello <> 'ASSEGNATO';
    END IF;
END;
$function$

COMMENT ON FUNCTION pratiche.fn_agenda_conteggi(p_vista text)
IS 'Gli avvisi al login: quante voci dell''agenda per fascia, contate sulle righe di pratiche.fn_agenda_voci, nell''ordine in cui si mostrano. Ogni fascia ha la sua riga, anche a zero. giorni: per PRESTO e PROSSIMA la soglia in uso, per OGGI zero, vuoto per le altre. Le scadenze sono SCADUTA, OGGI, PRESTO, PROSSIMA, OLTRE e SENZA_DATA; RISPOSTA, IN_ATTESA e SOSPESA si contano a parte. In fondo, DA_PRENDERE: gli step non assegnati che chi guarda puo'' prendere, coi criteri di pratiche.fn_coda_lavoro_operatore su ogni azienda del suo perimetro; la riga non c''e'' nella vista del reparto ne'' per chi non puo'' leggere le pratiche. Rifiuti: quelli di pratiche.fn_agenda_contesto. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
