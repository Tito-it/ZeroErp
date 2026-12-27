-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- SQL una tantum per Zero ERP — NON e' un changeSet
--
-- Le copie del modello della fattura degli EMITTENTI passano alla forma dei dati 8,
-- come lo standard (20261227-13). Brief: brief-db-be-residui-fattura-numerata, §8.2 (D-RF-9).
--
-- QUANDO: subito DOPO il riavvio del backend che porta la fattura a
--   CONTEXT_VERSION = 8. Prima, le versioni in forma 8 non stamperebbero.
-- DOVE: i database di sviluppo. Sono dati dell'applicazione: per questo non e' un
--   changeSet (brief-db-modelli-documento-standard §4.1 Q-5).
-- COME:  psql -X -v ON_ERROR_STOP=1 -f <questo file>   (come owner)
--
-- COSA FA, per ogni modello attivo e non standard la cui versione stampata oggi
--   dichiara la forma 7: la copia in una versione nuova, con le stesse sostituzioni
--   dello standard, e la pubblica dalla data operativa. Una copia con le righe
--   «Sconto» o «Totale» ritoccate, o con una BOZZA attiva, ferma e annulla tutto.
--   Rilanciato non trova piu' niente. Il COMMIT e' in fondo.
-- ------------------------------------------------------------

BEGIN;

DO $copie$
DECLARE
    -- Pezzi di html_template, a testo esatto.
    c_sconto    CONSTANT documenti.template_documenti_versioni.html_template%TYPE := array_to_string(ARRAY[
        '        <tr>',
        '          <th>Sconto</th>',
        '          <td>{% if fattura.totali.sconto is not none %}{{ fattura.totali.sconto }}{% else %}-{% endif %} {{ fattura.totali.valuta_codice or "" }}</td>',
        '        </tr>',
        ''], E'\n');
    c_tot_prima CONSTANT documenti.template_documenti_versioni.html_template%TYPE := array_to_string(ARRAY[
        '        <tr class="grand-total">',
        '          <th>Totale</th>',
        '          <td>{% if fattura.totali.documento is not none %}{{ fattura.totali.documento }}{% else %}-{% endif %} {{ fattura.totali.valuta_codice or "" }}</td>',
        '        </tr>',
        ''], E'\n');
    c_tot_dopo  CONSTANT documenti.template_documenti_versioni.html_template%TYPE := array_to_string(ARRAY[
        '        <tr class="grand-total">',
        '          <th>Totale documento</th>',
        '          <td>{% if fattura.totali.documento is not none %}{{ fattura.totali.documento }}{% else %}-{% endif %} {{ fattura.totali.valuta_codice or "" }}</td>',
        '        </tr>',
        '        {# Forma 8: cio'' che separa il totale del documento dal totale a pagare. Le due',
        '           voci possono compensarsi: contano loro, non la differenza fra i totali. #}',
        '        {% set zero = [none, "0,00"] %}',
        '        {% if fattura.totali.fondi not in zero or fattura.totali.arrotondamento not in zero %}',
        '          {% if fattura.totali.fondi not in zero %}',
        '          <tr>',
        '            <th>Fondi</th>',
        '            <td>{{ fattura.totali.fondi }} {{ fattura.totali.valuta_codice or "" }}</td>',
        '          </tr>',
        '          {% endif %}',
        '          {% if fattura.totali.arrotondamento not in zero %}',
        '          <tr>',
        '            <th>Arrotondamento</th>',
        '            <td>{{ fattura.totali.arrotondamento }} {{ fattura.totali.valuta_codice or "" }}</td>',
        '          </tr>',
        '          {% endif %}',
        '          <tr class="grand-total">',
        '            <th>Totale a pagare</th>',
        '            <td>{{ fattura.totali.a_pagare }} {{ fattura.totali.valuta_codice or "" }}</td>',
        '          </tr>',
        '        {% endif %}',
        ''], E'\n');
    c_chiave    CONSTANT documenti.template_documenti_versioni.html_template%TYPE := 'totali.sconto';
    c_forma     CONSTANT documenti.template_documenti_versioni.versione_contesto%TYPE := 8;
    v_oggi      CONSTANT documenti.template_documenti_versioni.valido_dal%TYPE := script.fn_data_operativa();
    r           record;
    v_html      documenti.template_documenti_versioni.html_template%TYPE;
    v_nuova     documenti.template_documenti_versioni.id%TYPE;
BEGIN
    FOR r IN
        SELECT DISTINCT ON (t.id)
               t.id AS template_id, t.emittente_fiscale_id, t.codice_interno, v.*
          FROM documenti.template_documenti t
          JOIN config.sorgenti s ON s.id = t.sorgente_tipo_id
          JOIN documenti.tipi_documento_output o ON o.id = t.tipo_documento_output_id
          JOIN documenti.template_documenti_versioni v ON v.template_documento_id = t.id
         WHERE NOT t.standard
           AND t.attivo
           AND s.codice_interno = 'FATTURA'
           AND o.codice_interno = 'FATTURA_VENDITA'
           AND v.stato = 'PUBBLICATA'
           AND v.attivo
           AND v.validita @> v_oggi
         ORDER BY t.id, v.versione DESC, v.id DESC
    LOOP
        CONTINUE WHEN r.versione_contesto <> c_forma - 1;

        IF EXISTS (SELECT 1 FROM documenti.template_documenti_versioni b
                    WHERE b.template_documento_id = r.template_id
                      AND b.stato = 'BOZZA' AND b.attivo) THEN
            RAISE EXCEPTION 'Modello % (%, emittente %): c''e'' gia'' una BOZZA attiva. Guardarla prima; niente e'' stato scritto.',
                r.template_id, r.codice_interno, r.emittente_fiscale_id;
        END IF;

        IF array_length(string_to_array(r.html_template, c_sconto), 1) <> 2
           OR array_length(string_to_array(r.html_template, c_tot_prima), 1) <> 2 THEN
            RAISE EXCEPTION 'Modello % (%, emittente %), versione %: le righe «Sconto» e «Totale» sono state ritoccate. Niente e'' stato scritto.',
                r.template_id, r.codice_interno, r.emittente_fiscale_id, r.versione;
        END IF;

        v_html := replace(replace(r.html_template, c_sconto, ''), c_tot_prima, c_tot_dopo);
        IF strpos(v_html, c_chiave) > 0 THEN
            RAISE EXCEPTION 'Modello % (%, emittente %): resta una lettura di %. Niente e'' stato scritto.',
                r.template_id, r.codice_interno, r.emittente_fiscale_id, c_chiave;
        END IF;

        INSERT INTO documenti.template_documenti_versioni (
            template_documento_id, stato, titolo,
            formato_template, html_template, css_template,
            markdown_template, render_engine_id, page_format,
            page_orientation, margin_top_mm, margin_right_mm,
            margin_bottom_mm, margin_left_mm, context_schema,
            versione_contesto, derivata_da_versione_id, meta)
        VALUES (
            r.template_id, 'BOZZA', r.titolo,
            r.formato_template, v_html, r.css_template,
            r.markdown_template, r.render_engine_id, r.page_format,
            r.page_orientation, r.margin_top_mm, r.margin_right_mm,
            r.margin_bottom_mm, r.margin_left_mm, r.context_schema,
            c_forma, r.derivata_da_versione_id,
            r.meta || jsonb_build_object(
                'brief',               'brief-db-be-residui-fattura-numerata',
                'origine',             'D-RF-9, SQL una tantum',
                'origine_versione_id', r.id,
                'motivo',              'forma 8: fondi, arrotondamento e totale a pagare; via lo sconto di testata'))
        RETURNING id INTO v_nuova;

        PERFORM documenti.fn_pubblica_template_documento_versione(v_nuova, v_oggi, c_forma, NULL);
    END LOOP;
END
$copie$;

\echo 'Che cosa stampa la fattura oggi (ogni riga deve avere forma 8 e legge_sconto f):'
SELECT t.id AS template_id, t.standard, t.emittente_fiscale_id, v.versione,
       v.versione_contesto AS forma, strpos(v.html_template, 'totali.sconto') > 0 AS legge_sconto
  FROM documenti.template_documenti t
  JOIN config.sorgenti s ON s.id = t.sorgente_tipo_id AND s.codice_interno = 'FATTURA'
  JOIN documenti.template_documenti_versioni v
    ON v.template_documento_id = t.id AND v.stato = 'PUBBLICATA' AND v.attivo
   AND v.validita @> script.fn_data_operativa()
 WHERE t.attivo
 ORDER BY t.standard DESC, t.id;

COMMIT;
