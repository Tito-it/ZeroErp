{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_righe_guard_colonne_verbo.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_righe_guard_colonne_verbo`

```sql
CREATE FUNCTION trgfn_vendite_contabili_righe_guard_colonne_verbo()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_righe_guard_colonne_verbo()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: le colonne del fondo, del ripensamento e dell'esito dello scarto le
--   scrive solo il verbo che ne e' la sede, e solo nel momento giusto.
-- Uso: BEFORE INSERT OR UPDATE OF <le sette colonne> FOR EACH ROW, a10.
-- ⭐ «Il verbo» e' il proprietario della tabella
--    (script.fn_is_proprietario_tabella): dentro un verbo SECURITY
--    DEFINER si', per l'applicazione mai. Nessuna GUC: il fatto lo
--    porta la colonna stessa.
-- ⭐ Se lo scarto si chiude lo dice script.fn_check_scarto_chiudibile,
--    la stessa check del verbo e della superficie: il guard non
--    riscrive il predicato, ne porta il primo motivo nel dettaglio.
--    In un BEFORE la check legge la riga com'era (OLD).
DECLARE
    -- NUDO di proposito: la risposta di una funzione, non una colonna.
    v_proprietario   boolean;
    -- NUDI di proposito: il nome di una colonna e un motivo, non colonne.
    v_colonna        text;
    v_motivo         text;
BEGIN
    v_proprietario := script.fn_is_proprietario_tabella(TG_RELID);

    IF TG_OP = 'INSERT' THEN
        -- Il ripensamento nasce solo dal verbo.
        IF num_nulls(NEW.ripensa_riga_id, NEW.ruolo_ripensamento) < 2
           AND v_proprietario IS NOT TRUE
        THEN
            v_colonna := 'ripensa_riga_id';
            v_motivo  := 'RIPENSAMENTO_SOLO_DAL_VERBO';
        -- Il legame col fondo nasce solo dal sync dei fondi.
        ELSIF num_nulls(NEW.fondo_source_id) = 0
              AND v_proprietario IS NOT TRUE
        THEN
            v_colonna := 'fondo_source_id';
            v_motivo  := 'FONDO_SOLO_DAL_VERBO';
        -- Nessuna riga nasce con lo scarto gia' chiuso.
        ELSIF num_nulls(NEW.esito_scarto, NEW.nota_esito_scarto,
                        NEW.data_esito_scarto, NEW.user_esito_scarto) < 4
        THEN
            v_colonna := 'esito_scarto';
            v_motivo  := 'ESITO_ALLA_NASCITA';
        END IF;
    ELSE
        -- Il ripensamento non cambia dopo la nascita, per nessuno.
        IF NEW.ripensa_riga_id IS DISTINCT FROM OLD.ripensa_riga_id
           OR NEW.ruolo_ripensamento IS DISTINCT FROM OLD.ruolo_ripensamento
        THEN
            v_colonna := 'ripensa_riga_id';
            v_motivo  := 'RIPENSAMENTO_IMMUTABILE';
        -- Il fondo da cui la riga nasce non cambia, per nessuno.
        ELSIF NEW.fondo_source_id IS DISTINCT FROM OLD.fondo_source_id THEN
            v_colonna := 'fondo_source_id';
            v_motivo  := 'FONDO_IMMUTABILE';
        ELSIF NEW.esito_scarto IS DISTINCT FROM OLD.esito_scarto
           OR NEW.nota_esito_scarto IS DISTINCT FROM OLD.nota_esito_scarto
           OR NEW.data_esito_scarto IS DISTINCT FROM OLD.data_esito_scarto
           OR NEW.user_esito_scarto IS DISTINCT FROM OLD.user_esito_scarto
        THEN
            v_colonna := 'esito_scarto';
            IF v_proprietario IS NOT TRUE THEN
                v_motivo := 'ESITO_SOLO_DAL_VERBO';
            ELSIF NEW.esito_scarto IS NULL THEN
                v_motivo := 'ESITO_ASSENTE';
            -- L'esito si scrive senza cambiare lo stato: la check
            -- legge quello di prima.
            ELSIF NEW.stato_id IS DISTINCT FROM OLD.stato_id THEN
                v_motivo := 'STATO_CAMBIATO';
            ELSE
                -- DISTINTA_NON_REGISTRATA, NON_ATTIVA, NON_SCARTATA,
                -- GIA_CHIUSA, RIPENSATA: NULL se lo scarto si chiude.
                v_motivo := script.fn_check_scarto_chiudibile(OLD.id) -> 0 ->> 'reason';
            END IF;
        END IF;
    END IF;

    IF v_motivo IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'pagamenti.trgfn_vendite_contabili_righe_guard_colonne_verbo',
            'E_RIGA_CONTABILE_COLONNA_DEL_VERBO',
            jsonb_build_object(
                'contabile_riga_id', NEW.id,
                'contabile_id',      NEW.contabile_id,
                'colonna',           v_colonna,
                'operazione',        TG_OP,
                'reason',            v_motivo),
            NULL::uuid,
            v_colonna,
            NEW.id::text);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_righe_guard_colonne_verbo()
IS 'Guard delle colonne della riga contabile che scrive solo un verbo (BEFORE INSERT OR UPDATE OF fondo_source_id, ripensa_riga_id, ruolo_ripensamento, esito_scarto, nota_esito_scarto, data_esito_scarto, user_esito_scarto; fase a10). Il verbo e'' il proprietario della tabella (script.fn_is_proprietario_tabella), cioe'' una funzione SECURITY DEFINER. (1) ripensa_riga_id e ruolo_ripensamento si scrivono alla nascita e solo dal proprietario (pagamenti.fn_ripensa_righe), e poi non cambiano per nessuno. (2) Le quattro colonne dell''esito dello scarto non si scrivono alla nascita; si scrivono dal proprietario (pagamenti.fn_chiudi_scartata), con esito_scarto valorizzato, senza cambiare lo stato, e solo dove lo scarto si chiude: lo dice script.fn_check_scarto_chiudibile sulla riga com''era, la stessa check del verbo e della superficie (riga attiva di una distinta registrata, scartata, senza esito, non ripensata). Ogni violazione solleva E_RIGA_CONTABILE_COLONNA_DEL_VERBO (TECNICO), con il motivo nel dettaglio: RIPENSAMENTO_SOLO_DAL_VERBO, RIPENSAMENTO_IMMUTABILE, ESITO_ALLA_NASCITA, ESITO_SOLO_DAL_VERBO, ESITO_ASSENTE, STATO_CAMBIATO, o il primo motivo della check (DISTINTA_NON_REGISTRATA, NON_ATTIVA, NON_SCARTATA, GIA_CHIUSA, RIPENSATA). (3) fondo_source_id, l''atto del fondo fattura da cui la riga nasce, si scrive alla nascita e solo dal proprietario (vendite.fn_sync_contabili_fondo_fattura), e poi non cambia: FONDO_SOLO_DAL_VERBO, FONDO_IMMUTABILE. La completezza delle colonne la dicono i vincoli CHECK della tabella.';
```

</div>

---
{% include-markdown "signature-core.md" %}
