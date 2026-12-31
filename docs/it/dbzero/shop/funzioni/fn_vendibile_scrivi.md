{% include-markdown "it/dbzero/shop/manual/fn_vendibile_scrivi.md" %}
# ⚙️ Funzione `fn_vendibile_scrivi`

```sql
CREATE FUNCTION fn_vendibile_scrivi(p_articolo_id uuid, p_emittente_soggetto_ruolo_id bigint, p_vendibile boolean, p_omaggio boolean, p_categoria_ids bigint[])
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_vendibile_scrivi(p_articolo_id uuid, p_emittente_soggetto_ruolo_id bigint, p_vendibile boolean, p_omaggio boolean DEFAULT false, p_categoria_ids bigint[] DEFAULT NULL::bigint[])
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_vendibile_scrivi';
    v_utente integer;
    v_id     shop.articoli_vendibili.id%TYPE;
    -- La riga non c'e' ancora: una risposta, non una colonna.
    v_nuova  boolean;
BEGIN
    -- Scopo: dice se un articolo e' in vendita nel negozio di un'azienda
    --   (o di tutte), se e' un omaggio, e in quali categorie sta.
    v_utente := shop.fn_guard_scrittura_negozio(c_chi);
    PERFORM shop.fn_guard_azienda_negozio(v_utente, p_emittente_soggetto_ruolo_id, c_chi);

    -- L'articolo c'e'?
    IF NOT EXISTS (SELECT 1 FROM catalogo.articoli a WHERE a.id = p_articolo_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_ARTICOLO_NON_MERCE',
            jsonb_build_object('campo', 'articolo_id', 'articolo_id', p_articolo_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- Che cosa si mette in vendita lo dice la check degli articoli di riga,
    -- la stessa che legge il picker (catalogo.fn_articoli_ammessi): solo
    -- merce, e un articolo ritirato non entra con una riga nuova. Togliere
    -- dalla vendita vale sempre.
    IF coalesce(p_vendibile, false) THEN
        v_nuova := NOT EXISTS (
            SELECT 1
              FROM shop.articoli_vendibili v
             WHERE v.articolo_id = p_articolo_id
               AND v.emittente_soggetto_ruolo_id IS NOT DISTINCT FROM p_emittente_soggetto_ruolo_id);

        PERFORM script.fn_raise_primo_motivo_se_presente(
            'shop', c_chi,
            script.fn_check_articolo_riga(
                'ARTICOLO_VENDIBILE', NULL, p_articolo_id, NULL, NULL, NULL, v_nuova),
            'articolo_id');
    END IF;

    IF coalesce(p_omaggio, false) AND p_emittente_soggetto_ruolo_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_OMAGGIO_SOLO_AZIENDA',
            jsonb_build_object('campo', 'omaggio', 'articolo_id', p_articolo_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    INSERT INTO shop.articoli_vendibili AS v (
        articolo_id, emittente_soggetto_ruolo_id, vendibile, omaggio)
    VALUES (
        p_articolo_id, p_emittente_soggetto_ruolo_id,
        coalesce(p_vendibile, false), coalesce(p_omaggio, false))
    ON CONFLICT (articolo_id, emittente_soggetto_ruolo_id) DO UPDATE
       SET vendibile = EXCLUDED.vendibile,
           omaggio   = EXCLUDED.omaggio
    RETURNING v.id INTO v_id;

    -- Le categorie: l'insieme chiesto sostituisce quello che c'era.
    -- NULL = non toccarle.
    IF p_categoria_ids IS NOT NULL THEN
        IF EXISTS (SELECT 1
                     FROM unnest(p_categoria_ids) AS x(id)
                    WHERE x.id IS NULL
                       OR NOT EXISTS (SELECT 1 FROM shop.categorie c WHERE c.id = x.id)) THEN
            PERFORM script.fn_log_and_raise_error(
                'shop', c_chi, 'E_SHOP_CATEGORIA_NON_TROVATA',
                jsonb_build_object('campo', 'categoria_ids',
                                   'categoria_ids', to_jsonb(p_categoria_ids)),
                NULL::uuid,
                VARIADIC ARRAY[]::text[]);
        END IF;

        DELETE FROM shop.articoli_vendibili_categorie avc
         WHERE avc.articolo_vendibile_id = v_id
           AND avc.categoria_id <> ALL (p_categoria_ids);

        -- Il guard della tabella rifiuta la categoria di un'altra azienda.
        INSERT INTO shop.articoli_vendibili_categorie (articolo_vendibile_id, categoria_id)
        SELECT DISTINCT v_id, x.id
          FROM unnest(p_categoria_ids) AS x(id)
        ON CONFLICT (articolo_vendibile_id, categoria_id) DO NOTHING;
    END IF;

    RETURN v_id;
END;
$function$

COMMENT ON FUNCTION shop.fn_vendibile_scrivi(p_articolo_id uuid, p_emittente_soggetto_ruolo_id bigint, p_vendibile boolean, p_omaggio boolean, p_categoria_ids bigint[])
IS 'Verbo dell''operatore sul negozio: scrive, in un gesto solo, se un articolo e'' in vendita per un''azienda (p_emittente_soggetto_ruolo_id) o per tutte (vuoto), se e'' un omaggio, e le sue categorie. La riga nasce o si aggiorna, per articolo e azienda. p_categoria_ids: l''insieme chiesto sostituisce quello che c''era; vuoto le toglie tutte; NULL non le tocca. Rende l''id della riga. Permesso: shop.fn_guard_scrittura_negozio (E_PERMESSO_NEGATO) e shop.fn_guard_azienda_negozio (E_SCOPE_EMITTENTE; la riga comune la scrive il solo super admin, E_MODIFICA_RISERVATA_AMMINISTRATORE). Che cosa si puo'' mettere in vendita lo dice la check degli articoli di riga col documento ARTICOLO_VENDIBILE (script.fn_check_articolo_riga, la stessa del picker catalogo.fn_articoli_ammessi), e il verbo ne solleva il primo motivo: E_ARTICOLO_OBSOLETO (un articolo ritirato, quando la riga per quell''articolo e quell''azienda non c''e'' ancora) e E_SHOP_ARTICOLO_NON_MERCE (la natura non e'' merce). Togliere dalla vendita vale sempre. Altri errori: E_SHOP_ARTICOLO_NON_MERCE anche per l''articolo che non c''e''; E_SHOP_OMAGGIO_SOLO_AZIENDA (omaggio sulla riga comune); E_SHOP_CATEGORIA_NON_TROVATA; E_SHOP_CATEGORIA_ALTRA_AZIENDA (dal guard della tabella). SECURITY DEFINER: l''operatore non scrive le tabelle del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
