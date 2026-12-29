{% include-markdown "it/dbzero/config/manual/fn_imposta_tipo_listino_utility.md" %}
# ⚙️ Funzione `fn_imposta_tipo_listino_utility`

```sql
CREATE FUNCTION fn_imposta_tipo_listino_utility(p_utility_id integer, p_tipologia_id smallint, p_attivo boolean)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_imposta_tipo_listino_utility(p_utility_id integer, p_tipologia_id smallint, p_attivo boolean)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi    CONSTANT text := 'config.fn_imposta_tipo_listino_utility';
    v_utente config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_id     config.listini_tipologie_utilities.id%TYPE;
BEGIN
    -- Il permesso, prima di ogni altra cosa.
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM script.fn_guard_super_admin(v_utente);

    -- =========================================================
    -- Scopo:
    --   Dire che un'utility ammette, o non ammette piu', un tipo
    --   di listino: la riga della coppia in
    --   config.listini_tipologie_utilities. Ritorna l'id della riga.
    --
    -- Regole:
    --   - la coppia manca: nasce con lo stato chiesto;
    --   - la coppia c'e': cambia solo lo stato, e solo se e' diverso
    --     (una chiamata uguale non tocca la riga);
    --   - spegnere una coppia in uso e' ammesso: i listini e le
    --     righe che ci sono restano;
    --   - argomenti NULL: E_SCRIPT_CHIAMATA_NON_VALIDA.
    -- =========================================================
    IF p_utility_id IS NULL OR p_tipologia_id IS NULL OR p_attivo IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'config', v_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('utility_id',   p_utility_id,
                               'tipologia_id', p_tipologia_id,
                               'attivo',       p_attivo),
            NULL::uuid,
            v_chi,
            'utility, tipo di listino o stato mancanti');
    END IF;

    -- La riga si blocca: due chiamate sulla stessa coppia vanno in fila.
    SELECT ltu.id
      INTO v_id
      FROM config.listini_tipologie_utilities ltu
     WHERE ltu.utility_id   = p_utility_id
       AND ltu.tipologia_id = p_tipologia_id
       FOR UPDATE;

    IF v_id IS NULL THEN
        INSERT INTO config.listini_tipologie_utilities (utility_id, tipologia_id, attivo)
        VALUES (p_utility_id, p_tipologia_id, p_attivo)
        RETURNING id INTO v_id;
    ELSE
        UPDATE config.listini_tipologie_utilities ltu
           SET attivo = p_attivo
         WHERE ltu.id = v_id
           AND ltu.attivo IS DISTINCT FROM p_attivo;
    END IF;

    RETURN v_id;
END;
$function$

COMMENT ON FUNCTION config.fn_imposta_tipo_listino_utility(p_utility_id integer, p_tipologia_id smallint, p_attivo boolean)
IS 'Il verbo con cui il SUPER_ADMIN dice che un''utility ammette, o non ammette più, un tipo di listino: la riga della coppia in config.listini_tipologie_utilities; ritorna l''id della riga. Se la coppia manca nasce con lo stato p_attivo, altrimenti cambia solo lo stato, e una chiamata con lo stato che c''è già non tocca la riga. SECURITY DEFINER: in prima riga chiede il SUPER_ADMIN all''utente di sessione (script.fn_guard_super_admin: E_PERMESSO_NEGATO, anche senza utente), lo stesso controllo dell''endpoint. Spegnere una coppia in uso è ammesso: i listini di quel tipo e le righe di contratto e di offerta già scritte restano, e ne nascono di nuovi solo dopo averla riaccesa (vendite.trgfn_listini_guard_tipologia_utility, script.fn_check_riga_erogazione). Argomenti NULL: E_SCRIPT_CHIAMATA_NON_VALIDA. Utility o tipo inesistenti, tipo ritirato: i trigger della tabella. Su una riga nata dal seed il cambio di stato la rende dell''installazione, e il CSV non la aggiorna più (script.trgfn_seed_primo_impianto). config.listini_tipologie_utilities è in sola lettura per l''applicazione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
