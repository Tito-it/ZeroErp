{% include-markdown "it/dbzero/script/manual/fn_resolve_indirizzo_slot.md" %}
# ⚙️ Funzione `fn_resolve_indirizzo_slot`

```sql
CREATE FUNCTION fn_resolve_indirizzo_slot(p_ambito character varying, p_tipo_indirizzo_id integer, p_soggetto_ruolo_id bigint, p_istanza_utility_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_resolve_indirizzo_slot(p_ambito character varying, p_tipo_indirizzo_id integer, p_soggetto_ruolo_id bigint, p_istanza_utility_id bigint)
 RETURNS TABLE(snapshot jsonb, origine_indirizzo_id bigint, origine_soggetto_ruolo_id bigint)
 LANGUAGE plpgsql
 STABLE ROWS 1
AS $function$
-- Lo slot di un documento, dal tipo dello slot e poi dal suo ripiego.
DECLARE
    v_slot_cod    config.tipi_indirizzi.codice_interno%TYPE;
    v_ripiego_cod config.tipi_indirizzi.codice_interno%TYPE;
BEGIN
    SELECT t.codice_interno, r.codice_interno
      INTO v_slot_cod, v_ripiego_cod
      FROM config.tipi_indirizzi_allowed a
      JOIN config.tipi_indirizzi t ON t.id = a.tipo_indirizzo_id
      LEFT JOIN config.tipi_indirizzi r ON r.id = a.ripiego_tipo_indirizzo_id
     WHERE a.ambito = p_ambito
       AND a.tipo_indirizzo_id = p_tipo_indirizzo_id
       AND a.attivo;

    -- Chi chiede uno slot che l'ambito non ammette sbaglia la chiamata: zero
    -- righe direbbe «il cliente non ha l'indirizzo».
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_resolve_indirizzo_slot', 'E_CONFIG_MANCANTE',
            jsonb_build_object('ambito', p_ambito, 'tipo_indirizzo_id', p_tipo_indirizzo_id),
            NULL::uuid,
            format('slot di indirizzo non ammesso: ambito %s, tipo %s',
                   COALESCE(p_ambito, '<null>'), COALESCE(p_tipo_indirizzo_id::text, '<null>')));
    END IF;

    RETURN QUERY
    SELECT r.snapshot, r.origine_indirizzo_id, r.origine_soggetto_ruolo_id
      FROM script.fn_resolve_indirizzo_documento(
               p_soggetto_ruolo_id, p_istanza_utility_id, v_slot_cod) AS r;

    -- Il ripiego sostituisce un indirizzo che non c'e' a nessun livello.
    IF NOT FOUND AND v_ripiego_cod IS NOT NULL THEN
        RETURN QUERY
        SELECT r.snapshot, r.origine_indirizzo_id, r.origine_soggetto_ruolo_id
          FROM script.fn_resolve_indirizzo_documento(
                   p_soggetto_ruolo_id, p_istanza_utility_id, v_ripiego_cod) AS r;
    END IF;
END;
$function$

COMMENT ON FUNCTION script.fn_resolve_indirizzo_slot(p_ambito character varying, p_tipo_indirizzo_id integer, p_soggetto_ruolo_id bigint, p_istanza_utility_id bigint)
IS 'Building block: risolve uno SLOT di indirizzo di un documento per un cliente. Prova il tipo dello slot e, se il cliente non lo ha a nessun livello, il ripiego dichiarato in config.tipi_indirizzi_allowed (ripiego_tipo_indirizzo_id). p_ambito e'' il codice della sorgente del documento. Risposta di script.fn_resolve_indirizzo_documento: snapshot, origine_indirizzo_id, origine_soggetto_ruolo_id; zero righe se mancano tutti e due. Chi scrive il documento mette lo snapshot nello slot chiesto, anche quando viene dal ripiego. Uno slot non ammesso nell''ambito, o spento, e'' E_CONFIG_MANCANTE. Lettori: vendite.fn_doc_indirizzo_default, vendite.fn_snapshot_indirizzi_fattura. STABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
