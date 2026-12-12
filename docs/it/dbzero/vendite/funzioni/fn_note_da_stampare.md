{% include-markdown "it/dbzero/vendite/manual/fn_note_da_stampare.md" %}
# ⚙️ Funzione `fn_note_da_stampare`

```sql
CREATE FUNCTION fn_note_da_stampare(p_target_tipo character varying, p_target_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_note_da_stampare(p_target_tipo character varying, p_target_id bigint)
 RETURNS TABLE(nota_id bigint, target_riga_id bigint, anchor_tipo character varying, posizione character varying, seq integer, testo text, in_markdown boolean, stile character varying, target_kit_key text)
 LANGUAGE plpgsql
AS $function$
-- Scopo: le note da stampare del documento (p_target_tipo, p_target_id),
--   di testata, di riga e di kit, una per riga, in ordine stabile. Nessuna
--   nota = nessuna riga.
BEGIN
    -- Guard di parametro: un id nullo o non positivo lo produce solo
    -- un chiamante rotto (TECNICO).
    IF p_target_id IS NULL OR p_target_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_note_da_stampare', 'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('parametro', 'p_target_id', 'valore', p_target_id),
            NULL::uuid,
            'vendite.fn_note_da_stampare',
            'p_target_id obbligatorio e maggiore di zero');
    END IF;

    -- Il tipo e' una partizione di vendite.note: letto dal catalogo,
    -- non da un elenco. Un tipo senza partizione darebbe zero note
    -- in silenzio.
    IF p_target_tipo IS NULL OR NOT EXISTS (
           SELECT 1
             FROM pg_catalog.pg_inherits i
             JOIN pg_catalog.pg_class c ON c.oid = i.inhrelid
            WHERE i.inhparent = 'vendite.note'::regclass
              AND pg_catalog.pg_get_expr(c.relpartbound, c.oid)
                  = format('FOR VALUES IN (%L)', p_target_tipo)) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_note_da_stampare', 'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('parametro', 'p_target_tipo', 'valore', p_target_tipo),
            NULL::uuid,
            'vendite.fn_note_da_stampare',
            'p_target_tipo deve essere un tipo che ha note di vendita');
    END IF;

    RETURN QUERY
    SELECT x.id, x.target_riga_id, x.anchor_tipo, x.posizione, x.seq,
           x.testo, x.in_markdown, x.stile, x.target_kit_key
      FROM (
            SELECT n.id, n.target_riga_id, n.target_kit_key, n.anchor_tipo, n.posizione, n.seq,
                   COALESCE(n.testo, n.testo_md)              AS testo,
                   (n.testo IS NULL)                          AS in_markdown,
                   s.codice_interno                           AS stile,
                   -- la testata, poi le righe, poi le teste dei kit
                   CASE n.anchor_tipo
                       WHEN 'DOCUMENTO' THEN 0
                       WHEN 'RIGA'      THEN 1
                       ELSE 2
                   END                                        AS k_ancora,
                   CASE n.posizione
                       WHEN 'HEADER'  THEN 1
                       WHEN 'SEZIONE' THEN 2
                       WHEN 'FOOTER'  THEN 3
                       WHEN 'BEFORE'  THEN 1
                       WHEN 'AFTER'   THEN 2
                   END                                        AS k_posizione
              FROM vendite.note n
              JOIN config.note_stili s ON s.id = n.id_stile
             WHERE n.target_tipo = p_target_tipo
               AND n.target_id   = p_target_id
               AND n.in_stampa
           ) x
     ORDER BY x.k_ancora, x.target_riga_id NULLS FIRST, x.target_kit_key NULLS FIRST,
              x.k_posizione, x.seq, x.id;
END;
$function$

COMMENT ON FUNCTION vendite.fn_note_da_stampare(p_target_tipo character varying, p_target_id bigint)
IS 'Le note che il documento (p_target_tipo, p_target_id) stampa: quelle con in_stampa = true, di testata, di riga e della testa di un kit, una per riga, in un ordine stabile: prima la testata, poi le righe per target_riga_id, poi le teste dei kit per target_kit_key; nella testata HEADER, SEZIONE, FOOTER; nella riga e nella testa del kit BEFORE, AFTER; poi seq e id. Dentro una posizione è l''ordine della carta; dove sta ogni posizione, e in che ordine le righe, lo decide il modello (la sezione e il piede dopo le righe, le righe per riga_nr). Una nota con anchor_tipo KIT si aggancia alla testa del kit per target_kit_key, la kit_key della riga KIT_PADRE di vendite.vw_fattura_righe_esposte: se la testa si ripete (due periodi, due aliquote) la nota sta su ognuna. target_kit_key è vuota sulle altre note. Nessuna nota = nessuna riga. Il testo è testo se c''è, altrimenti testo_md, e in_markdown lo dice; stile è il codice_interno di config.note_stili. La lingua non filtra. Legge con la policy di chi chiama (INVOKER): un documento fuori perimetro non ha note. La chiama il builder della stampa. Solleva E_VENDITE_CHIAMATA_NON_VALIDA su un id nullo o non positivo, o su un tipo che non è una partizione di vendite.note.';
```

</div>

---
{% include-markdown "signature-core.md" %}
