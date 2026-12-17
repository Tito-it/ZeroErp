{% include-markdown "it/dbzero/pagamenti/manual/fn_modifica_ente_incasso.md" %}
# ⚙️ Funzione `fn_modifica_ente_incasso`

```sql
CREATE FUNCTION fn_modifica_ente_incasso(p_id bigint, p_dati jsonb)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_modifica_ente_incasso(p_id bigint, p_dati jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_utente  config.user_override_aree.auth_user_id%TYPE;
    v_ammesse text[];  -- nomi di colonna: nessuna colonna di cui siano il riflesso
    v_riga    jsonb;
BEGIN
    -- Scopo: il gesto «modifica il canale» dell'operatore, ritiro compreso: il
    --   delta p_dati sulle colonne modificabili. Ritorna la riga.
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_modifica_ente_incasso');
    PERFORM script.fn_guard_livello_area(v_utente, 'pagamenti', 'TUTTO');

    v_ammesse := pagamenti.fn_enti_incasso_colonne_ammesse('modifica');
    PERFORM script.fn_guard_campi_ammessi(
        p_dati, v_ammesse,
        'database', 'pagamenti.fn_modifica_ente_incasso',
        jsonb_build_object('id', p_id));

    -- No-leak: fuori perimetro e inesistente rispondono uguale. FOR UPDATE si
    -- scontra col lucchetto della distinta che nasce su questo canale.
    PERFORM 1
       FROM pagamenti.enti_incasso e
      WHERE e.id = p_id
        AND script.fn_check_user_emittente_scope(
                v_utente,
                script.fn_resolve_emittente_fiscale_id('soggetto_ruolo', e.emittente_soggetto_ruolo_id))
        FOR UPDATE;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_modifica_ente_incasso', 'E_ENTE_INCASSO_NON_TROVATO',
            jsonb_build_object('ente_incasso_id', p_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    v_riga := script.fn_scrivi_riga_da_jsonb(
                  'pagamenti.enti_incasso'::regclass, p_dati, jsonb_build_object('id', p_id));

    RETURN (SELECT jsonb_object_agg(e.key, e.value)
              FROM jsonb_each(v_riga) AS e
             WHERE e.key = 'id' OR e.key = ANY (v_ammesse));
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_modifica_ente_incasso(p_id bigint, p_dati jsonb)
IS 'VERBO: il gesto «modifica il canale d''incasso» dell''operatore, ritiro compreso (obsoleto_dal). p_dati e'' il delta: si scrivono solo le chiavi mandate, una chiave a null scrive NULL, un delta vuoto non scrive niente. Passi: script.fn_guard_livello_area(utente, pagamenti, TUTTO) (E_PERMESSO_NEGATO); le sole chiavi della lista modifica di pagamenti.fn_enti_incasso_colonne_ammesse (E_CAMPO_NON_AMMESSO); il canale c''e'' ed e'' nel perimetro dell''operatore, letto FOR UPDATE, altrimenti E_ENTE_INCASSO_NON_TROVATO senza dire quale dei due; la scrittura, coi guard della tabella: identita'' (E_ENTE_INCASSO_IDENTITA_IMMUTABILE), ritiro (script.fn_check_ente_incasso_ritirabile), prestatore, centro. Nessun DELETE. SECURITY DEFINER del proprietario, search_path bloccato. Ritorna la riga: id e colonne modificabili.';
```

</div>

---
{% include-markdown "signature-core.md" %}
