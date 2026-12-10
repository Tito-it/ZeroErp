{% include-markdown "it/dbzero/magazzino/manual/fn_libera_blocco.md" %}
# ⚙️ Funzione `fn_libera_blocco`

```sql
CREATE FUNCTION fn_libera_blocco(p_blocco_id bigint, p_nota text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION magazzino.fn_libera_blocco(p_blocco_id bigint, p_nota text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: liberare un blocco manuale con un atto — chi, quando, perche'.
--   L'altro modo di chiuderlo e' l'uscita verso il beneficiario
--   (magazzino.fn_consuma_blocchi): qui si rinuncia alla riserva.
DECLARE
    v_utente config.user_override_azioni.auth_user_id%TYPE;
    v_stato  magazzino.movimenti_attesi.stato%TYPE;
BEGIN
    v_utente := script.fn_utente_di_sessione('magazzino.fn_libera_blocco');
    PERFORM script.fn_guard_azione(v_utente, 'blocca_merce');

    IF p_blocco_id IS NULL OR p_blocco_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error('magazzino', 'magazzino.fn_libera_blocco',
            'E_MAG_CHIAMATA_NON_VALIDA',
            jsonb_build_object('detail', 'blocco obbligatorio e maggiore di zero',
                               'p_blocco_id', p_blocco_id),
            NULL::uuid, 'magazzino.fn_libera_blocco', 'p_blocco_id (obbligatorio, maggiore di zero)');
    END IF;

    -- Il blocco, FOR UPDATE, nel perimetro; solo i blocchi manuali (senza sorgente).
    SELECT a.stato INTO v_stato
      FROM magazzino.movimenti_attesi a
     WHERE a.id = p_blocco_id
       AND a.sorgente_tipo_id IS NULL
       AND script.fn_scope_ef_whitelist_via_magazzino(v_utente, a.magazzino_id)
       FOR UPDATE;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error('magazzino', 'magazzino.fn_libera_blocco',
            'E_MAG_BLOCCO_NON_TROVATO',
            jsonb_build_object('blocco_id', p_blocco_id),
            NULL::uuid, p_blocco_id::text);
    END IF;
    IF v_stato <> 'APERTA' THEN
        PERFORM script.fn_log_and_raise_error('magazzino', 'magazzino.fn_libera_blocco',
            'E_MAG_BLOCCO_GIA_CHIUSO',
            jsonb_build_object('blocco_id', p_blocco_id, 'stato', v_stato),
            NULL::uuid, p_blocco_id::text);
    END IF;

    UPDATE magazzino.movimenti_attesi a
       SET stato          = 'CHIUSA',
           data_chiusura  = now(),
           meta           = a.meta || jsonb_build_object(
                                'liberato_da',      v_utente,
                                'liberato_il',      now(),
                                'nota_liberazione', NULLIF(btrim(p_nota), ''))
     WHERE a.id = p_blocco_id;
END;
$function$

COMMENT ON FUNCTION magazzino.fn_libera_blocco(p_blocco_id bigint, p_nota text)
IS 'VERBO: libera un blocco manuale, cioe'' rinuncia alla riserva. Prima riga: il permesso blocca_merce. SECURITY DEFINER: il blocco dev''essere nel perimetro di chi agisce e SENZA documento, altrimenti E_MAG_BLOCCO_NON_TROVATO. Un blocco gia'' CHIUSA, liberato prima o consumato dall''uscita verso il suo beneficiario (magazzino.fn_consuma_blocchi), e'' E_MAG_BLOCCO_GIA_CHIUSO. Porta lo stato a CHIUSA con data_chiusura e scrive in meta liberato_da, liberato_il e nota_liberazione. Non cancella mai.';
```

</div>

---
{% include-markdown "signature-core.md" %}
