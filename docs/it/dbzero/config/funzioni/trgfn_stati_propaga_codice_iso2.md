{% include-markdown "it/dbzero/config/manual/trgfn_stati_propaga_codice_iso2.md" %}
# ⚙️ Funzione `trgfn_stati_propaga_codice_iso2`

```sql
CREATE FUNCTION trgfn_stati_propaga_codice_iso2()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.trgfn_stati_propaga_codice_iso2()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- Scopo: portare il codice ISO2 nuovo dello Stato nelle due copie
    --   stato_iso2. Il trigger la chiama solo quando il codice cambia.

    -- Le copie sono obbligatorie: senza codice non si puo' propagare.
    -- (Due spazi in un char(2) sono un codice assente.)
    IF btrim(COALESCE(NEW.codice_iso2, '')) = ''
       AND (EXISTS (SELECT 1 FROM config.forme_giuridiche fg
                     WHERE fg.stato_id = NEW.id)
            OR EXISTS (SELECT 1 FROM config.tipi_soggetto_dettaglio td
                        WHERE td.stato_id = NEW.id)) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'config.trgfn_stati_propaga_codice_iso2',
            'E_PARAMETRO_INVALIDO',
            jsonb_build_object('campo',           'codice_iso2',
                               'stato_id',        NEW.id,
                               'codice_iso2_old', OLD.codice_iso2),
            NULL::uuid,
            'il codice ISO2 dello Stato ' || NEW.descrizione
            || ' serve alle sue forme giuridiche o nature dei soggetti');
    END IF;

    UPDATE config.forme_giuridiche fg
       SET stato_iso2 = NEW.codice_iso2
     WHERE fg.stato_id = NEW.id
       AND fg.stato_iso2 IS DISTINCT FROM NEW.codice_iso2;

    UPDATE config.tipi_soggetto_dettaglio td
       SET stato_iso2 = NEW.codice_iso2
     WHERE td.stato_id = NEW.id
       AND td.stato_iso2 IS DISTINCT FROM NEW.codice_iso2;

    RETURN NULL;
END;
$function$

COMMENT ON FUNCTION config.trgfn_stati_propaga_codice_iso2()
IS 'Trigger AFTER UPDATE su config.stati, quando codice_iso2 cambia: porta il codice nuovo in stato_iso2 delle forme giuridiche (config.forme_giuridiche) e delle nature dei soggetti (config.tipi_soggetto_dettaglio) di quello Stato. E'' l''altra meta'' di script.trgfn_sync_stato_iso2, che allinea la copia quando si scrive la riga figlia. Le due copie sono obbligatorie: togliere il codice a uno Stato che le ha solleva E_PARAMETRO_INVALIDO, campo codice_iso2.';
```

</div>

---
{% include-markdown "signature-core.md" %}
