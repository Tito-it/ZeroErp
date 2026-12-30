# ⚙️ Funzione `fn_scrivi_testo_articolo`

```sql
CREATE FUNCTION fn_scrivi_testo_articolo(p_testo_id integer, p_articolo_id uuid, p_descrizione character varying, p_ordine smallint, p_attivo boolean)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION catalogo.fn_scrivi_testo_articolo(p_testo_id integer, p_articolo_id uuid, p_descrizione character varying, p_ordine smallint DEFAULT NULL::smallint, p_attivo boolean DEFAULT true)
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'catalogo.fn_scrivi_testo_articolo';
    v_testo  vendite.articoli_descrizioni_aggiuntive.descrizione%TYPE := NULLIF(btrim(p_descrizione), '');
    v_ordine vendite.articoli_descrizioni_aggiuntive.ordine%TYPE;
    v_id     vendite.articoli_descrizioni_aggiuntive.id%TYPE;
BEGIN
    -- Scopo: un testo dell'articolo, nuovo (p_testo_id vuoto) o corretto.
    PERFORM catalogo.fn_articolo_contenuti_blocca(p_articolo_id, c_chi);

    IF v_testo IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'catalogo', c_chi, 'E_VALIDAZIONE',
            jsonb_build_object('campo', 'descrizione'),
            NULL::uuid,
            'il testo dell''articolo non puo'' essere vuoto');
    END IF;

    IF p_testo_id IS NULL THEN
        SELECT COALESCE(p_ordine, COALESCE(max(d.ordine), 0) + 1) INTO v_ordine
          FROM vendite.articoli_descrizioni_aggiuntive d
         WHERE d.articolo_id = p_articolo_id;

        INSERT INTO vendite.articoli_descrizioni_aggiuntive (articolo_id, descrizione, ordine, attivo)
        VALUES (p_articolo_id, v_testo, v_ordine, COALESCE(p_attivo, true))
        RETURNING id INTO v_id;

        RETURN v_id;
    END IF;

    UPDATE vendite.articoli_descrizioni_aggiuntive d
       SET descrizione = v_testo,
           ordine      = COALESCE(p_ordine, d.ordine),
           attivo      = COALESCE(p_attivo, d.attivo)
     WHERE d.id = p_testo_id
       AND d.articolo_id = p_articolo_id
    RETURNING d.id INTO v_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'catalogo', c_chi, 'E_ARTICOLO_TESTO_NON_TROVATO',
            jsonb_build_object('campo', 'testo_id', 'testo_id', p_testo_id,
                               'articolo_id', p_articolo_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN v_id;
END
$function$

COMMENT ON FUNCTION catalogo.fn_scrivi_testo_articolo(p_testo_id integer, p_articolo_id uuid, p_descrizione character varying, p_ordine smallint, p_attivo boolean)
IS 'Verbo: scrive un testo di un articolo (vendite.articoli_descrizioni_aggiuntive), quello che la scheda del negozio mostra sotto la descrizione, e ne ritorna l''id. Con p_testo_id vuoto ne aggiunge uno, in coda se p_ordine e'' vuoto; altrimenti corregge quello indicato, lasciando ordine e attivo come sono se arrivano vuoti. Un testo si spegne (p_attivo falso) senza toglierlo: quello spento non esce nel negozio. Testo vuoto: E_VALIDAZIONE. Il testo che non c''e'' o di un altro articolo: E_ARTICOLO_TESTO_NON_TROVATO. Permesso: il livello di scrittura sull''articolo. I testi sono dell''articolo, comuni a tutte le aziende. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
