{% include-markdown "it/dbzero/script/manual/fn_note_righe_copia.md" %}
# ⚙️ Funzione `fn_note_righe_copia`

```sql
CREATE FUNCTION fn_note_righe_copia(p_note regclass, p_tipo_origine text, p_righe_origine bigint[], p_tipo_destinazione text, p_testata_destinazione bigint, p_righe_destinazione bigint[], p_una_volta boolean, p_ancora_origine text, p_ancora_destinazione text, p_kit_destinazione text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_note_righe_copia(p_note regclass, p_tipo_origine text, p_righe_origine bigint[], p_tipo_destinazione text, p_testata_destinazione bigint, p_righe_destinazione bigint[], p_una_volta boolean, p_ancora_origine text DEFAULT 'RIGA'::text, p_ancora_destinazione text DEFAULT 'RIGA'::text, p_kit_destinazione text DEFAULT NULL::text)
 RETURNS integer
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_chi CONSTANT dbops.error_log.function_name%TYPE := 'script.fn_note_righe_copia';
    v_n   integer;  -- nudo: un conteggio di note scritte
    -- I pezzi dell'istruzione che dipendono dalle due ancore: testo SQL, nudi.
    v_da      text;  -- come si lega la nota d'origine alla riga
    v_verso   text;  -- le note che la destinazione ha gia'
    v_colonna text;  -- la colonna della chiave del kit, solo se si scrive
    v_valore  text;  -- il suo valore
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
    --   Le ancore, RIGA se il chiamante non le dice. Con KIT la nota e'
    --   quella della testa di un kit in fattura, che non ha una riga sua:
    --     * in origine, la nota KIT di un'attivita' fatturabile, il cui
    --       target_id e' p_righe_origine[i];
    --     * in destinazione, sull'attivita' (nessuna chiave) o sulla
    --       fattura, con la chiave p_kit_destinazione. Tutte le coppie
    --       vanno sulla stessa testa.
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
    --   elenchi della stessa lunghezza senza vuoti, se mancano tabella,
    --   tipi o testata, se un'ancora non e' RIGA o KIT, o se una chiave di
    --   kit arriva senza l'ancora KIT in destinazione.
    -- =========================================================
    IF p_note IS NULL OR p_tipo_origine IS NULL OR p_tipo_destinazione IS NULL
       OR p_testata_destinazione IS NULL OR p_una_volta IS NULL
       OR p_righe_origine IS NULL OR p_righe_destinazione IS NULL
       OR cardinality(p_righe_origine) <> cardinality(p_righe_destinazione)
       OR array_position(p_righe_origine, NULL) IS NOT NULL
       OR array_position(p_righe_destinazione, NULL) IS NOT NULL
       OR p_ancora_origine IS NULL OR p_ancora_origine NOT IN ('RIGA', 'KIT')
       OR p_ancora_destinazione IS NULL OR p_ancora_destinazione NOT IN ('RIGA', 'KIT')
       OR (p_kit_destinazione IS NOT NULL AND p_ancora_destinazione <> 'KIT') THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_DBOPS_CHIAMATA_NON_VALIDA',
            jsonb_build_object('note',                 p_note::text,
                               'tipo_origine',         p_tipo_origine,
                               'tipo_destinazione',    p_tipo_destinazione,
                               'testata_destinazione', p_testata_destinazione,
                               'righe_origine',        to_jsonb(p_righe_origine),
                               'righe_destinazione',   to_jsonb(p_righe_destinazione),
                               'ancora_origine',       p_ancora_origine,
                               'ancora_destinazione',  p_ancora_destinazione,
                               'kit_destinazione',     p_kit_destinazione),
            NULL::uuid,
            v_chi, 'tabella, tipi, testata e una scelta per p_una_volta; righe d''origine e di destinazione in due elenchi della stessa lunghezza, senza vuoti; ancore RIGA o KIT, e la chiave del kit solo con l''ancora KIT in destinazione');
    END IF;

    IF cardinality(p_righe_origine) = 0 THEN
        RETURN 0;
    END IF;

    -- target_kit_key si nomina solo quando serve: le note delle altre
    -- famiglie (acquisti, magazzino, catalogo) non ce l'hanno.
    v_da := CASE p_ancora_origine
                WHEN 'KIT' THEN 'n.target_id = c.riga_o'
                ELSE 'n.target_riga_id = c.riga_o' END;
    v_verso := CASE
                WHEN p_ancora_destinazione = 'RIGA' THEN 'f.target_riga_id = s.riga_d'
                WHEN p_kit_destinazione IS NULL     THEN 'f.anchor_tipo = ''KIT'''
                ELSE 'f.anchor_tipo = ''KIT'' AND f.target_kit_key = $9' END;
    v_colonna := CASE WHEN p_kit_destinazione IS NOT NULL THEN ', target_kit_key' ELSE '' END;
    v_valore  := CASE WHEN p_kit_destinazione IS NOT NULL THEN ', $9' ELSE '' END;

    EXECUTE format($q$
        WITH coppie AS (
            SELECT c.riga_o, c.riga_d, c.ord
              FROM unnest($1::bigint[], $2::bigint[]) WITH ORDINALITY AS c(riga_o, riga_d, ord)
        ), sorgenti AS (
            SELECT CASE WHEN $8 = 'RIGA' THEN c.riga_d END AS riga_d,
                   c.ord, n.id, n.posizione, n.seq,
                   n.testo, n.testo_md, n.in_stampa, n.id_stile, n.id_lingua
              FROM coppie c
              JOIN %1$s n
                ON n.target_tipo    = $3
               AND n.anchor_tipo    = $7
               AND %2$s
        ), scelte AS (
            SELECT s.*
              FROM sorgenti s
             WHERE NOT $6
                OR (NOT EXISTS (
                        SELECT 1
                          FROM sorgenti s2
                         WHERE s2.riga_d    IS NOT DISTINCT FROM s.riga_d
                           AND s2.posizione = s.posizione
                           AND s2.testo    IS NOT DISTINCT FROM s.testo
                           AND s2.testo_md IS NOT DISTINCT FROM s.testo_md
                           AND (s2.ord, s2.seq, s2.id) < (s.ord, s.seq, s.id))
                    AND NOT EXISTS (
                        SELECT 1
                          FROM %1$s f
                         WHERE f.target_tipo    = $4
                           AND f.target_id      = $5
                           AND %3$s
                           AND f.posizione      = s.posizione
                           AND f.testo    IS NOT DISTINCT FROM s.testo
                           AND f.testo_md IS NOT DISTINCT FROM s.testo_md))
        )
        INSERT INTO %1$s
            (target_tipo, target_id, target_riga_id, anchor_tipo, posizione, seq,
             testo, testo_md, in_stampa, id_stile, id_lingua%4$s)
        SELECT $4, $5, s.riga_d, $8, s.posizione,
               COALESCE((SELECT max(f.seq)
                           FROM %1$s f
                          WHERE f.target_tipo    = $4
                            AND f.target_id      = $5
                            AND %3$s
                            AND f.posizione      = s.posizione), -1)
               + row_number() OVER (PARTITION BY s.riga_d, s.posizione
                                    ORDER BY s.ord, s.seq, s.id),
               s.testo, s.testo_md, s.in_stampa, s.id_stile, s.id_lingua%5$s
          FROM scelte s
         ORDER BY s.riga_d, s.posizione, s.ord, s.seq, s.id
    $q$, p_note, v_da, v_verso, v_colonna, v_valore)
    USING p_righe_origine, p_righe_destinazione, p_tipo_origine,
          p_tipo_destinazione, p_testata_destinazione, p_una_volta,
          p_ancora_origine, p_ancora_destinazione, p_kit_destinazione;

    GET DIAGNOSTICS v_n = ROW_COUNT;
    RETURN v_n;
END
$function$

COMMENT ON FUNCTION script.fn_note_righe_copia(p_note regclass, p_tipo_origine text, p_righe_origine bigint[], p_tipo_destinazione text, p_testata_destinazione bigint, p_righe_destinazione bigint[], p_una_volta boolean, p_ancora_origine text, p_ancora_destinazione text, p_kit_destinazione text)
IS 'Building block: copia le note di riga (anchor_tipo RIGA) di righe di un documento su righe di un altro. Le note di p_righe_origine[i] (target_tipo p_tipo_origine, nella famiglia di note p_note, per esempio vendite.note) vanno sulla riga p_righe_destinazione[i] del documento p_testata_destinazione (target_tipo p_tipo_destinazione), con posizione, testo, flag di stampa (in_stampa), stile e lingua; seq in coda alle note che la riga di destinazione ha già nella stessa posizione, nell''ordine della riga d''origine. Le note di testata non viaggiano. Con p_una_volta una nota che la riga di destinazione ha già, o che più righe d''origine dirette alla stessa riga portano uguale (stessa posizione, stesso testo), si scrive una volta sola. Le ancore sono RIGA se il chiamante non le dice; con KIT la nota è quella della testa di un kit: in origine le note KIT delle attività fatturabili p_righe_origine (target_id), in destinazione una nota senza riga, con la chiave p_kit_destinazione (target_kit_key) quando la testata è una fattura. Restituisce quante note ha scritto. SECURITY INVOKER: legge e scrive sotto le policy e i guard delle note di chi chiama. Gli elenchi sbagliati (lunghezze diverse, vuoti), un argomento mancante, un''ancora fuori da RIGA e KIT o una chiave di kit senza l''ancora KIT in destinazione: E_DBOPS_CHIAMATA_NON_VALIDA. Lo chiamano le funzioni che generano un documento da un altro (vendite.fn_push_preventivo_a_ordine, vendite.fn_crea_revisione_preventivo, vendite.fn_crea_revisione_offerta, vendite.fn_genera_ordine_da_offerta, vendite.fn_genera_ddt_da_ordine, vendite.fn_genera_ddt_riconsegna), l''emissione delle attività (vendite.fn_emit_attivita_fatturabili_da_commessa) e la copia sulla riga di fattura (vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura, con p_una_volta). Le ultime due la chiamano anche con l''ancora KIT.';
```

</div>

---
{% include-markdown "signature-core.md" %}
