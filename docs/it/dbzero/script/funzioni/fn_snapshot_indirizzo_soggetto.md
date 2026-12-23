{% include-markdown "it/dbzero/script/manual/fn_snapshot_indirizzo_soggetto.md" %}
# ⚙️ Funzione `fn_snapshot_indirizzo_soggetto`

```sql
CREATE FUNCTION fn_snapshot_indirizzo_soggetto(p_soggetto_id uuid, p_tipo_indirizzo_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_snapshot_indirizzo_soggetto(p_soggetto_id uuid, p_tipo_indirizzo_id integer)
 RETURNS TABLE(snapshot jsonb)
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: lo snapshot canonico di un indirizzo del layer SOGGETTO
--        (anagrafiche.indirizzi_soggetti), che non ha riga in
--        anagrafiche.indirizzi e quindi non e' raggiungibile da
--        script.fn_snapshot_indirizzo. La forma la compone
--        script.fn_snapshot_indirizzo_componi.
-- Uso:   fallback della catena di risoluzione, dopo il layer RUOLO
--        (script.fn_resolve_indirizzo_documento).
BEGIN
    -- Guard input. Il soggetto e' un uuid: si controlla solo il
    -- NULL; il tipo e' un id numerico e vale la regola generale
    -- (errore se NULL o <= 0, mai normalizzazione silenziosa).
    IF p_soggetto_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_snapshot_indirizzo_soggetto', 'E_VALIDAZIONE',
            jsonb_build_object('p_soggetto_id', p_soggetto_id),
            NULL::uuid, 'p_soggetto_id obbligatorio');
    END IF;

    IF p_tipo_indirizzo_id IS NULL OR p_tipo_indirizzo_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_snapshot_indirizzo_soggetto', 'E_VALIDAZIONE',
            jsonb_build_object('p_tipo_indirizzo_id', p_tipo_indirizzo_id),
            NULL::uuid, 'p_tipo_indirizzo_id deve essere > 0');
    END IF;

    -- La coppia (soggetto, tipo) e' UNIQUE
    -- (uq_indirizzi_soggetti_soggetto_tipo): la riga e' una sola per
    -- costruzione. Assenza = zero righe, NON errore: e' il caso normale
    -- di un fallback, e chi chiama deve poter scendere di livello.
    RETURN QUERY
    SELECT script.fn_snapshot_indirizzo_componi(
               s.ragione_sociale_completa::text,
               r.is_normalizzato,
               r.via_norm::text,
               r.civico::text,
               r.indirizzo_libero::text,
               r.cap::text,
               r.comune_descrizione::text,
               r.provincia_sigla::text,
               r.stato_iso2::text,
               r.indirizzo_display::text)
      FROM anagrafiche.vw_indirizzi_resolved_soggetto r
      LEFT JOIN anagrafiche.soggetti s ON s.id = r.soggetto_id
     WHERE r.soggetto_id = p_soggetto_id
       AND r.tipo_indirizzo_id = p_tipo_indirizzo_id;
END;
$function$

COMMENT ON FUNCTION script.fn_snapshot_indirizzo_soggetto(p_soggetto_id uuid, p_tipo_indirizzo_id integer)
IS 'Gemella di script.fn_snapshot_indirizzo per il layer SOGGETTO: lo stesso snapshot canonico (intestazione, via, cap, citta, prov, stato, display), composto da script.fn_snapshot_indirizzo_componi, a partire da (soggetto_id, tipo_indirizzo_id). Esiste perche'' gli indirizzi di soggetto stanno in anagrafiche.indirizzi_soggetti e non hanno riga in anagrafiche.indirizzi: non c''e'' un p_indirizzo_id da passare alla gemella, e la colonna indirizzo_id della vista soggetto e'' la PK di un''ALTRA tabella; passarla alla gemella renderebbe in silenzio l''indirizzo di ruolo con lo stesso numero. Prende la coppia (soggetto, tipo) proprio per rendere impossibile quello scambio. Assenza = zero righe e non errore: e'' il fallback della catena e il chiamante deve poter scendere di livello. Una riga al piu'', per uq_indirizzi_soggetti_soggetto_tipo. STABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
