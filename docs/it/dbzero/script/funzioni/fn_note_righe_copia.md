# ⚙️ Funzione `fn_note_righe_copia`

```sql
CREATE FUNCTION fn_note_righe_copia(p_note regclass, p_tipo_origine text, p_righe_origine bigint[], p_tipo_destinazione text, p_testata_destinazione bigint, p_righe_destinazione bigint[], p_una_volta boolean)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_note_righe_copia(p_note regclass, p_tipo_origine text, p_righe_origine bigint[], p_tipo_destinazione text, p_testata_destinazione bigint, p_righe_destinazione bigint[], p_una_volta boolean)
 RETURNS integer
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_chi CONSTANT dbops.error_log.function_name%TYPE := 'script.fn_note_righe_copia';
    v_n   integer;  -- nudo: un conteggio di note scritte
BEGIN
    -- =========================================================
    -- Scopo:
    --   Le note di riga (anchor_tipo RIGA) di righe di un documento si
    --   copiano su righe di un altro: le note di p_righe_origine[i]
    --   vanno sulla riga p_righe_destinazione[i], sotto la testata
    --   p_testata_destinazione. Si copiano posizione (BEFORE, AFTER),
    --   testo, flag di stampa (in_stampa), stile e lingua; l'ordine
    --   resta quello della riga d'origine (seq, poi id), in coda alle
    --   note che la riga di destinazione ha gia' nella stessa posizione.
    --   Le note di testata non viaggiano: sono del documento.
    --   Restituisce quante note ha scritto.
    --
    --   p_una_volta: una nota che la riga di destinazione ha gia', o
    --   che due righe d'origine dirette alla stessa riga portano uguale
    --   (stessa posizione, stesso testo), si scrive una volta sola. E'
    --   la regola della riga di fattura che raccoglie piu' attivita'.
    --   Senza, si copia tutto.
    --
    -- Uso:
    --   PERFORM script.fn_note_righe_copia(
    --       'vendite.note', 'PREVENTIVO', ARRAY[<righe preventivo>],
    --       'ORDINE_VENDITA', <ordine_id>, ARRAY[<righe ordine>], false);
    --
    -- SECURITY INVOKER: legge e scrive con gli occhi di chi chiama, sotto
    --   le policy e i guard delle note (il lucchetto fuori bozza, la
    --   riga che appartiene alla testata). Un chiamante SECURITY DEFINER
    --   scrive da proprietario.
    -- Solleva E_DBOPS_CHIAMATA_NON_VALIDA se gli elenchi non sono due
    --   elenchi della stessa lunghezza senza vuoti, o se mancano tabella,
    --   tipi o testata.
    -- =========================================================
    IF p_note IS NULL OR p_tipo_origine IS NULL OR p_tipo_destinazione IS NULL
       OR p_testata_destinazione IS NULL OR p_una_volta IS NULL
       OR p_righe_origine IS NULL OR p_righe_destinazione IS NULL
       OR cardinality(p_righe_origine) <> cardinality(p_righe_destinazione)
       OR array_position(p_righe_origine, NULL) IS NOT NULL
       OR array_position(p_righe_destinazione, NULL) IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_DBOPS_CHIAMATA_NON_VALIDA',
            jsonb_build_object('note',                 p_note::text,
                               'tipo_origine',         p_tipo_origine,
                               'tipo_destinazione',    p_tipo_destinazione,
                               'testata_destinazione', p_testata_destinazione,
                               'righe_origine',        to_jsonb(p_righe_origine),
                               'righe_destinazione',   to_jsonb(p_righe_destinazione)),
            NULL::uuid,
            v_chi, 'tabella, tipi, testata e una scelta per p_una_volta; righe d''origine e di destinazione in due elenchi della stessa lunghezza, senza vuoti');
    END IF;

    IF cardinality(p_righe_origine) = 0 THEN
        RETURN 0;
    END IF;

    EXECUTE format($q$
        WITH coppie AS (
            SELECT c.riga_o, c.riga_d, c.ord
              FROM unnest($1::bigint[], $2::bigint[]) WITH ORDINALITY AS c(riga_o, riga_d, ord)
        ), sorgenti AS (
            SELECT c.riga_d, c.ord, n.id, n.posizione, n.seq,
                   n.testo, n.testo_md, n.in_stampa, n.id_stile, n.id_lingua
              FROM coppie c
              JOIN %1$s n
                ON n.target_tipo    = $3
               AND n.anchor_tipo    = 'RIGA'
               AND n.target_riga_id = c.riga_o
        ), scelte AS (
            SELECT s.*
              FROM sorgenti s
             WHERE NOT $6
                OR (NOT EXISTS (
                        SELECT 1
                          FROM sorgenti s2
                         WHERE s2.riga_d    = s.riga_d
                           AND s2.posizione = s.posizione
                           AND s2.testo    IS NOT DISTINCT FROM s.testo
                           AND s2.testo_md IS NOT DISTINCT FROM s.testo_md
                           AND (s2.ord, s2.seq, s2.id) < (s.ord, s.seq, s.id))
                    AND NOT EXISTS (
                        SELECT 1
                          FROM %1$s f
                         WHERE f.target_tipo    = $4
                           AND f.target_id      = $5
                           AND f.target_riga_id = s.riga_d
                           AND f.posizione      = s.posizione
                           AND f.testo    IS NOT DISTINCT FROM s.testo
                           AND f.testo_md IS NOT DISTINCT FROM s.testo_md))
        )
        INSERT INTO %1$s
            (target_tipo, target_id, target_riga_id, anchor_tipo, posizione, seq,
             testo, testo_md, in_stampa, id_stile, id_lingua)
        SELECT $4, $5, s.riga_d, 'RIGA', s.posizione,
               COALESCE((SELECT max(f.seq)
                           FROM %1$s f
                          WHERE f.target_tipo    = $4
                            AND f.target_id      = $5
                            AND f.target_riga_id = s.riga_d
                            AND f.posizione      = s.posizione), -1)
               + row_number() OVER (PARTITION BY s.riga_d, s.posizione
                                    ORDER BY s.ord, s.seq, s.id),
               s.testo, s.testo_md, s.in_stampa, s.id_stile, s.id_lingua
          FROM scelte s
         ORDER BY s.riga_d, s.posizione, s.ord, s.seq, s.id
    $q$, p_note)
    USING p_righe_origine, p_righe_destinazione, p_tipo_origine,
          p_tipo_destinazione, p_testata_destinazione, p_una_volta;

    GET DIAGNOSTICS v_n = ROW_COUNT;
    RETURN v_n;
END
$function$

COMMENT ON FUNCTION script.fn_note_righe_copia(p_note regclass, p_tipo_origine text, p_righe_origine bigint[], p_tipo_destinazione text, p_testata_destinazione bigint, p_righe_destinazione bigint[], p_una_volta boolean)
IS 'Building block: copia le note di riga (anchor_tipo RIGA) di righe di un documento su righe di un altro. Le note di p_righe_origine[i] (target_tipo p_tipo_origine, nella famiglia di note p_note, per esempio vendite.note) vanno sulla riga p_righe_destinazione[i] del documento p_testata_destinazione (target_tipo p_tipo_destinazione), con posizione, testo, flag di stampa (in_stampa), stile e lingua; seq in coda alle note che la riga di destinazione ha già nella stessa posizione, nell''ordine della riga d''origine. Le note di testata non viaggiano. Con p_una_volta una nota che la riga di destinazione ha già, o che più righe d''origine dirette alla stessa riga portano uguale (stessa posizione, stesso testo), si scrive una volta sola. Restituisce quante note ha scritto. SECURITY INVOKER: legge e scrive sotto le policy e i guard delle note di chi chiama. Gli elenchi sbagliati (lunghezze diverse, vuoti) o un argomento mancante: E_DBOPS_CHIAMATA_NON_VALIDA. Lo chiamano le funzioni che generano un documento da un altro (vendite.fn_push_preventivo_a_ordine, vendite.fn_crea_revisione_preventivo, vendite.fn_genera_ordine_da_offerta, vendite.fn_genera_ddt_da_ordine, vendite.fn_genera_ddt_riconsegna), l''emissione delle attività (vendite.fn_emit_attivita_fatturabili_da_commessa) e la copia sulla riga di fattura (vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura, con p_una_volta).';
```

</div>

---
{% include-markdown "signature-core.md" %}
