# ⚙️ Funzione `fn_categoria_scrivi`

```sql
CREATE FUNCTION fn_categoria_scrivi(p_categoria_id bigint, p_emittente_soggetto_ruolo_id bigint, p_codice character varying, p_descrizione character varying, p_ordine integer, p_attivo boolean)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_categoria_scrivi(p_categoria_id bigint, p_emittente_soggetto_ruolo_id bigint, p_codice character varying, p_descrizione character varying, p_ordine integer DEFAULT 0, p_attivo boolean DEFAULT true)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_categoria_scrivi';
    v_utente    integer;
    v_id        shop.categorie.id%TYPE;
    v_emittente shop.categorie.emittente_soggetto_ruolo_id%TYPE;
BEGIN
    -- Scopo: crea una categoria del negozio (p_categoria_id vuoto) o ne
    --   cambia codice, descrizione, ordine e acceso/spento.
    v_utente := shop.fn_guard_scrittura_negozio(c_chi);

    IF p_categoria_id IS NULL THEN
        PERFORM shop.fn_guard_azienda_negozio(v_utente, p_emittente_soggetto_ruolo_id, c_chi);

        INSERT INTO shop.categorie (
            emittente_soggetto_ruolo_id, codice, descrizione, ordine, attivo)
        VALUES (
            p_emittente_soggetto_ruolo_id, p_codice, p_descrizione,
            coalesce(p_ordine, 0), coalesce(p_attivo, true))
        RETURNING id INTO v_id;
        RETURN v_id;
    END IF;

    -- La categoria che non c'e' e quella di un'azienda che l'operatore
    -- non gestisce rispondono uguale.
    SELECT c.id, c.emittente_soggetto_ruolo_id INTO v_id, v_emittente
      FROM shop.categorie c
     WHERE c.id = p_categoria_id
       AND (c.emittente_soggetto_ruolo_id IS NULL
            OR script.fn_scope_ef_perimetro(
                   script.fn_get_emittenti_scope_sr_ids(v_utente),
                   c.emittente_soggetto_ruolo_id))
       FOR UPDATE;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_CATEGORIA_NON_TROVATA',
            jsonb_build_object('campo', 'categoria_id', 'categoria_id', p_categoria_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- L'azienda di una categoria non si cambia: vale quella che ha.
    PERFORM shop.fn_guard_azienda_negozio(v_utente, v_emittente, c_chi);

    UPDATE shop.categorie c
       SET codice      = p_codice,
           descrizione = p_descrizione,
           ordine      = coalesce(p_ordine, c.ordine),
           attivo      = coalesce(p_attivo, c.attivo)
     WHERE c.id = v_id;

    RETURN v_id;
END;
$function$

COMMENT ON FUNCTION shop.fn_categoria_scrivi(p_categoria_id bigint, p_emittente_soggetto_ruolo_id bigint, p_codice character varying, p_descrizione character varying, p_ordine integer, p_attivo boolean)
IS 'Verbo dell''operatore sul negozio: crea una categoria (p_categoria_id vuoto), per un''azienda o comune a tutte (azienda vuota), o ne cambia codice, descrizione, ordine e acceso/spento. In modifica l''azienda resta quella che la categoria ha: p_emittente_soggetto_ruolo_id non si legge. Una categoria non si cancella: si spegne, e spenta non compare piu'' nel negozio. Rende l''id. Permesso: shop.fn_guard_scrittura_negozio (E_PERMESSO_NEGATO) e shop.fn_guard_azienda_negozio (E_SCOPE_EMITTENTE; la categoria comune la scrive il solo super admin, E_MODIFICA_RISERVATA_AMMINISTRATORE). Errori: E_SHOP_CATEGORIA_NON_TROVATA (non c''e'', o e'' di un''azienda che l''operatore non gestisce). SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
