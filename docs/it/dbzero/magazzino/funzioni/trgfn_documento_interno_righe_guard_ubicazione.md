{% include-markdown "it/dbzero/magazzino/manual/trgfn_documento_interno_righe_guard_ubicazione.md" %}
# ⚙️ Funzione `trgfn_documento_interno_righe_guard_ubicazione`

```sql
CREATE FUNCTION trgfn_documento_interno_righe_guard_ubicazione()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION magazzino.trgfn_documento_interno_righe_guard_ubicazione()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    -- text/bigint e non %TYPE: parametrica su tre famiglie, i nomi dal montaggio.
    v_testata      text := TG_ARGV[0];   -- es. 'trasferimenti'
    v_col_fk       text := TG_ARGV[1];   -- es. 'trasferimento_id'
    v_col_mag      text;                 -- es. 'magazzino_id_from'
    v_col_ubi      text;                 -- es. 'ubicazione_id_da'
    v_doc_id       bigint;
    v_fk_cambiata  boolean;
    v_ubi_id       magazzino.ubicazioni.id%TYPE;
    v_ubi_mag_id   magazzino.ubicazioni.magazzino_id%TYPE;
    v_ubi_codice   magazzino.ubicazioni.codice%TYPE;
    v_mag_id       magazzino.magazzini.id%TYPE;
    v_mag_codice   magazzino.magazzini.codice%TYPE;
    v_mag_ef       magazzino.magazzini.emittente_fiscale_id%TYPE;
    v_ubi_ef       magazzino.magazzini.emittente_fiscale_id%TYPE;
    i              integer;
BEGIN
    -- Scopo: lo scaffale di una riga e' del magazzino della sua testata.
    --   TG_ARGV = testata, colonna FK, poi coppie (colonna del magazzino
    --   sulla testata, colonna dello scaffale sulla riga): una coppia per
    --   inventario e rettifica, due per il trasferimento.
    v_doc_id := (to_jsonb(NEW) ->> v_col_fk)::bigint;
    IF v_doc_id IS NULL THEN
        RETURN NEW;
    END IF;
    v_fk_cambiata := TG_OP = 'INSERT'
                     OR (to_jsonb(OLD) ->> v_col_fk) IS DISTINCT FROM (to_jsonb(NEW) ->> v_col_fk);

    i := 2;
    WHILE i + 1 < TG_NARGS LOOP
        v_col_mag := TG_ARGV[i];
        v_col_ubi := TG_ARGV[i + 1];
        i := i + 2;

        v_ubi_id := (to_jsonb(NEW) ->> v_col_ubi)::bigint;
        CONTINUE WHEN v_ubi_id IS NULL;
        -- Uno scaffale che non cambia, sulla stessa testata, e' gia' stato giudicato.
        CONTINUE WHEN NOT v_fk_cambiata
                  AND (to_jsonb(OLD) ->> v_col_ubi) IS NOT DISTINCT FROM (to_jsonb(NEW) ->> v_col_ubi);

        EXECUTE format('SELECT t.%I FROM magazzino.%I t WHERE t.id = $1', v_col_mag, v_testata)
           INTO v_mag_id USING v_doc_id;
        CONTINUE WHEN v_mag_id IS NULL;          -- testata assente: la giudica il guard dei padri

        SELECT u.magazzino_id, u.codice INTO v_ubi_mag_id, v_ubi_codice
          FROM magazzino.ubicazioni u
         WHERE u.id = v_ubi_id;
        CONTINUE WHEN NOT FOUND;                 -- scaffale assente: lo giudica la chiave esterna
        CONTINUE WHEN v_ubi_mag_id = v_mag_id;

        SELECT m.codice, m.emittente_fiscale_id INTO v_mag_codice, v_mag_ef
          FROM magazzino.magazzini m WHERE m.id = v_mag_id;
        SELECT m.emittente_fiscale_id INTO v_ubi_ef
          FROM magazzino.magazzini m WHERE m.id = v_ubi_mag_id;

        PERFORM script.fn_log_and_raise_error(
            'magazzino', 'magazzino.trgfn_documento_interno_righe_guard_ubicazione',
            'E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO',
            jsonb_build_object('campo', v_col_ubi,
                               'tabella', TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'documento_id', v_doc_id,
                               'ubicazione_id', v_ubi_id,
                               'magazzino_id', v_mag_id),
            NULL::uuid,
            -- Il codice di un'altra azienda non si mostra: l'id al suo posto.
            CASE WHEN v_ubi_ef = v_mag_ef THEN v_ubi_codice::text ELSE v_ubi_id::text END,
            v_mag_codice::text);
    END LOOP;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION magazzino.trgfn_documento_interno_righe_guard_ubicazione()
IS 'Guard delle righe dei documenti interni di magazzino: lo scaffale scritto e'' del magazzino della testata, altrimenti E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO, lo stesso codice della primitiva alla registrazione. TG_ARGV = tabella testata, colonna FK, poi coppie (colonna del magazzino sulla testata, colonna dello scaffale sulla riga): una per inventari_righe e rettifiche_righe, due per trasferimenti_righe (partenza col magazzino di partenza, arrivo con quello d''arrivo). Si giudica alla scrittura perche'' il magazzino della testata e quello dello scaffale non cambiano mai; resta alla registrazione cio'' che puo'' cambiare (scaffali in uso, lotto, seriale). La frase nomina lo scaffale col codice se e'' della stessa azienda del documento, altrimenti con l''id. SECURITY DEFINER: legge testata e scaffale senza la RLS di chi scrive. Uno scaffale NULL, o che non cambia sulla stessa testata, passa; testata o scaffale assenti li giudicano il guard dei padri e la chiave esterna.';
```

</div>

---
{% include-markdown "signature-core.md" %}
