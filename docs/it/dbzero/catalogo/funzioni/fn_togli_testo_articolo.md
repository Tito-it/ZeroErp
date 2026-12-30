# ⚙️ Funzione `fn_togli_testo_articolo`

```sql
CREATE FUNCTION fn_togli_testo_articolo(p_testo_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION catalogo.fn_togli_testo_articolo(p_testo_id integer)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'catalogo.fn_togli_testo_articolo';
    v_articolo vendite.articoli_descrizioni_aggiuntive.articolo_id%TYPE;
BEGIN
    -- Scopo: toglie un testo dell'articolo.
    PERFORM script.fn_guard_livello(
                script.fn_utente_di_sessione(c_chi), 'catalogo', 'articolo',
                'TUTTO'::config.livello_accesso);

    SELECT d.articolo_id INTO v_articolo
      FROM vendite.articoli_descrizioni_aggiuntive d
     WHERE d.id = p_testo_id;

    IF FOUND THEN
        PERFORM catalogo.fn_articolo_contenuti_blocca(v_articolo, c_chi);
        DELETE FROM vendite.articoli_descrizioni_aggiuntive d WHERE d.id = p_testo_id;
    END IF;

    IF v_articolo IS NULL OR NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'catalogo', c_chi, 'E_ARTICOLO_TESTO_NON_TROVATO',
            jsonb_build_object('campo', 'testo_id', 'testo_id', p_testo_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;
END
$function$

COMMENT ON FUNCTION catalogo.fn_togli_testo_articolo(p_testo_id integer)
IS 'Verbo: toglie un testo di un articolo (vendite.articoli_descrizioni_aggiuntive). Il testo che non c''e'': E_ARTICOLO_TESTO_NON_TROVATO. Permesso: il livello di scrittura sull''articolo. Per nasconderlo al negozio senza perderlo si spegne, con catalogo.fn_scrivi_testo_articolo. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
