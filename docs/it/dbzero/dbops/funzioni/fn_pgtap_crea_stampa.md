{% include-markdown "it/dbzero/dbops/manual/fn_pgtap_crea_stampa.md" %}
# ⚙️ Funzione `fn_pgtap_crea_stampa`

```sql
CREATE FUNCTION fn_pgtap_crea_stampa(p_sorgente character varying, p_sorgente_id bigint, p_sorgente_uid uuid, p_emittente_fiscale_id bigint, p_tipo_output character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_crea_stampa(p_sorgente character varying, p_sorgente_id bigint, p_sorgente_uid uuid, p_emittente_fiscale_id bigint, p_tipo_output character varying DEFAULT NULL::character varying)
 RETURNS TABLE(documento_generato_id bigint, file_id bigint)
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_sorgente_tipo_id config.sorgenti.id%TYPE;
    v_tipo_output_id   documenti.tipi_documento_output.id%TYPE;
    v_render_id        documenti.render_engine_documento.id%TYPE;
    v_template_id      documenti.template_documenti.id%TYPE;
    v_versione_id      documenti.template_documenti_versioni.id%TYPE;
    v_progressivo      documenti.documenti_generati.progressivo_sorgente%TYPE;
    v_codice           documenti.template_documenti.codice%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Fixture dei test: la stampa emessa di un documento, col
    --   modello pubblicato dell'azienda e il PDF principale.
    --   Rende la stampa e il suo file. Solo per i pgTAP.
    --
    -- Uso:
    --   SELECT * FROM dbops.fn_pgtap_crea_stampa(
    --       'PREVENTIVO', NULL, <uid del preventivo>, <azienda>);
    --
    -- Regole:
    --   - il documento si indica con la chiave che la sua
    --     sorgente usa: l'id oppure l'uid, mai tutti e due;
    --   - il modello nasce una volta per azienda e tipo, e la
    --     pubblicazione chiede documenti_template_manage: la
    --     fixture la concede a chi chiama;
    --   - la stampa col PDF la scrive
    --     dbops.fn_pgtap_stampa_con_pdf.
    -- =========================================================
    SELECT s.id INTO STRICT v_sorgente_tipo_id
      FROM config.sorgenti s
     WHERE s.codice_interno = p_sorgente;

    -- Il tipo di output: quello chiesto. Senza, quello con lo
    -- stesso codice della sorgente, se c'e'; altrimenti il
    -- primo: a quel test serve una stampa, non quel tipo.
    IF p_tipo_output IS NOT NULL THEN
        SELECT t.id INTO STRICT v_tipo_output_id
          FROM documenti.tipi_documento_output t
         WHERE t.codice_interno = p_tipo_output;
    ELSE
        SELECT t.id INTO STRICT v_tipo_output_id
          FROM documenti.tipi_documento_output t
         ORDER BY (t.codice_interno = p_sorgente) DESC, t.id
         LIMIT 1;
    END IF;

    SELECT r.id INTO STRICT v_render_id
      FROM documenti.render_engine_documento r
     ORDER BY r.id
     LIMIT 1;

    -- Un modello per sorgente, e uno in piu' per ogni tipo chiesto.
    v_codice := 'PGTAP-STAMPA-' || p_sorgente || COALESCE('-' || p_tipo_output, '');

    SELECT t.id INTO v_template_id
      FROM documenti.template_documenti t
     WHERE t.emittente_fiscale_id = p_emittente_fiscale_id
       AND t.sorgente_tipo_id = v_sorgente_tipo_id
       AND t.codice = v_codice;

    IF NOT FOUND THEN
        INSERT INTO documenti.template_documenti (
            tipo_documento_output_id, codice, codice_interno, descrizione,
            sorgente_tipo_id, context_builder_code, emittente_fiscale_id)
        VALUES (v_tipo_output_id, v_codice, lower(v_codice),
                'Modello della fixture delle stampe', v_sorgente_tipo_id,
                'pgtap.builder', p_emittente_fiscale_id)
        RETURNING id INTO v_template_id;

        INSERT INTO documenti.template_documenti_versioni (
            template_documento_id, versione, titolo, html_template,
            render_engine_id, versione_contesto)
        VALUES (v_template_id, 1, 'Versione della fixture', '<html>pgtap</html>',
                v_render_id, 1)
        RETURNING id INTO v_versione_id;

        -- Una versione esce dalla bozza solo dal verbo.
        PERFORM dbops.fn_pgtap_concedi_azione(
                    script.fn_utente_di_sessione(), 'documenti_template_manage');
        PERFORM documenti.fn_pubblica_template_documento_versione(
                    v_versione_id, DATE '2026-01-01', 1, NULL);
    ELSE
        SELECT v.id INTO STRICT v_versione_id
          FROM documenti.template_documenti_versioni v
         WHERE v.template_documento_id = v_template_id
           AND v.versione = 1;
    END IF;

    SELECT COALESCE(max(g.progressivo_sorgente), 0) + 1 INTO v_progressivo
      FROM documenti.documenti_generati g
     WHERE g.sorgente_tipo_id = v_sorgente_tipo_id
       AND g.sorgente_id  IS NOT DISTINCT FROM p_sorgente_id
       AND g.sorgente_uid IS NOT DISTINCT FROM p_sorgente_uid;

    documento_generato_id := dbops.fn_pgtap_stampa_con_pdf(format($i$
        INSERT INTO documenti.documenti_generati (
            tipo_documento_output_id, template_documento_id, template_versione_id,
            sorgente_tipo_id, sorgente_id, sorgente_uid, progressivo_sorgente,
            titolo, nome_file, context_json, context_hash, template_hash, pdf_hash,
            emittente_fiscale_id, versione_sorgente)
        VALUES (%s, %s, %s, %s, %L, %L, %s,
                %L, %L, '{"_meta": {"context_version": 1}}'::jsonb,
                repeat('1', 64), repeat('2', 64), repeat('3', 64), %s, %s)$i$,
        v_tipo_output_id, v_template_id, v_versione_id,
        v_sorgente_tipo_id, p_sorgente_id, p_sorgente_uid, v_progressivo,
        'Stampa della fixture ' || p_sorgente || ' ' || v_progressivo,
        lower('pgtap-' || p_sorgente || '-' || v_progressivo || '.pdf'),
        p_emittente_fiscale_id,
        documenti.fn_versione_sorgente(v_sorgente_tipo_id, p_sorgente_id)));

    SELECT f.id INTO STRICT file_id
      FROM documenti.documenti_generati_file f
     WHERE f.documento_generato_id = fn_pgtap_crea_stampa.documento_generato_id
       AND f.is_principale;

    RETURN NEXT;
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_crea_stampa(p_sorgente character varying, p_sorgente_id bigint, p_sorgente_uid uuid, p_emittente_fiscale_id bigint, p_tipo_output character varying)
IS 'Fixture pgTAP (building block): la stampa emessa di un documento, in un colpo. Data la sorgente del documento (codice_interno di config.sorgenti), la sua chiave (l''id oppure l''uid, quello che la sorgente usa) e l''azienda, crea il modello dell''azienda per quella sorgente se manca, con la sua versione pubblicata dal verbo documenti.fn_pubblica_template_documento_versione (concede a chi chiama documenti_template_manage), e fa nascere la stampa col PDF principale tramite dbops.fn_pgtap_stampa_con_pdf. La stampa porta la versione del documento letta in quel momento (documenti.fn_versione_sorgente). Rende la stampa e il file principale. Una seconda stampa dello stesso documento riusa il modello e prende il progressivo successivo. Il tipo della stampa (documenti.tipi_documento_output) e'' p_tipo_output, col suo modello; senza, e'' quello col codice della sorgente se c''e'', altrimenti il primo del vocabolario: chi prova una regola che guarda il tipo lo indica. SECURITY INVOKER: scrive sotto le policy di chi chiama, quindi l''azienda e'' quella del contesto aperto. Solo per i pgTAP.';
```

</div>

---
{% include-markdown "signature-core.md" %}
