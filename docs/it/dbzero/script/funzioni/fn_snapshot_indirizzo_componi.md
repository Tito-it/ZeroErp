{% include-markdown "it/dbzero/script/manual/fn_snapshot_indirizzo_componi.md" %}
# ⚙️ Funzione `fn_snapshot_indirizzo_componi`

```sql
CREATE FUNCTION fn_snapshot_indirizzo_componi(p_intestazione text, p_is_normalizzato boolean, p_via_norm text, p_civico text, p_indirizzo_libero text, p_cap text, p_citta text, p_prov text, p_stato text, p_display text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_snapshot_indirizzo_componi(p_intestazione text, p_is_normalizzato boolean, p_via_norm text, p_civico text, p_indirizzo_libero text, p_cap text, p_citta text, p_prov text, p_stato text, p_display text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    -- Scopo: lo snapshot canonico di un indirizzo, dai suoi pezzi. E' la sola
    --   sede della forma: le chiavi intestazione, via, cap, citta, prov, stato,
    --   display.
    -- La via: normalizzato -> via_norm + civico; libero -> indirizzo_libero.
    -- ⚠️ NULLIF(btrim(...)) su OGNI valore: `prov` e `stato` arrivano da colonne
    --   a larghezza fissa, e senza btrim lo snapshot congelerebbe il riempimento
    --   a spazi. Le chiavi vuote spariscono con jsonb_strip_nulls.
    -- ⚠️ STABLE e non IMMUTABLE: jsonb_build_object lo e'. Nessun SET: si
    --   espande in linea.
    SELECT jsonb_strip_nulls(jsonb_build_object(
        'intestazione', NULLIF(btrim(p_intestazione), ''),
        'via',          NULLIF(btrim(
                            CASE
                              WHEN p_is_normalizzato
                                THEN NULLIF(trim(both ' ' FROM
                                       COALESCE(p_via_norm, '') || ' ' ||
                                       COALESCE(p_civico, '')), '')
                              ELSE p_indirizzo_libero
                            END), ''),
        'cap',          NULLIF(btrim(p_cap), ''),
        'citta',        NULLIF(btrim(p_citta), ''),
        'prov',         NULLIF(btrim(p_prov), ''),
        'stato',        NULLIF(btrim(p_stato), ''),
        'display',      NULLIF(btrim(p_display), '')
    ));
$function$

COMMENT ON FUNCTION script.fn_snapshot_indirizzo_componi(p_intestazione text, p_is_normalizzato boolean, p_via_norm text, p_civico text, p_indirizzo_libero text, p_cap text, p_citta text, p_prov text, p_stato text, p_display text)
IS 'BB: lo snapshot canonico di un indirizzo (intestazione, via, cap, citta, prov, stato, display), composto dai suoi pezzi. E'' la sola sede della forma: la via e'' via_norm piu'' civico se l''indirizzo e'' normalizzato, indirizzo_libero altrimenti; ogni valore passa da NULLIF(btrim(...)), perche'' prov e stato arrivano da colonne a larghezza fissa e senza btrim lo snapshot congelerebbe il riempimento a spazi (la Provincia della FatturaPA e'' di due caratteri); le chiavi vuote spariscono con jsonb_strip_nulls. Non legge tabelle: i pezzi li trova chi chiama, nel suo layer. Lettori: script.fn_snapshot_indirizzo (il layer di ruolo, da un id che deve esistere) e script.fn_snapshot_indirizzo_soggetto (il layer di soggetto, da soggetto e tipo, dove l''assenza non e'' un errore). LANGUAGE sql STABLE senza SET: si espande in linea.';
```

</div>

---
{% include-markdown "signature-core.md" %}
