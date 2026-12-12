-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- SQL una tantum per Zero ERP — NON e' un changeSet
--
-- Lotto D del brief-db-righe-documento-posizione-descrizione-note (§13.2,
-- Q-LD-6, Tid 2026-12-09): le copie dei modelli degli EMITTENTI passano alla
-- forma dei dati che stampa le note, come i loro standard (20261208-59).
--
-- QUANDO: subito DOPO il riavvio del backend che porta i sei tipi alla forma
--   nuova (preventivo 3, contratto 3, offerta 3, ordine 4, DDT 3, fattura 7;
--   §7 riga 6 del brief). Prima, le versioni nella forma nuova non
--   stamperebbero (409 E_DOCUMENTI_VERSIONE_CONTESTO_DIVERSA).
-- DOVE: i database di sviluppo (dbdev). Non c'e' produzione. Sono dati
--   dell'applicazione: per questo non e' un changeSet (brief dei modelli
--   standard, §4.1 Q-5).
-- COME:  psql -X -v ON_ERROR_STOP=1 -f <questo file>   (come owner: titodb)
--
-- COSA FA, per ogni modello di un emittente (non standard, attivo) dei sei
--   tipi, la cui versione stampata oggi dichiara la forma di prima e non
--   stampa ancora le note:
--   * copia quella versione in una BOZZA con la stessa trasformazione dello
--     standard: le sostituzioni a testo esatto dove il testo c'e' una volta
--     (il numero di riga del preventivo, i testi del software sulla carta),
--     poi le note (pg_temp.fn_html_con_note) e il loro CSS in coda al foglio;
--   * la bozza dichiara la forma nuova e si pubblica dalla data operativa:
--     la versione di prima diventa OBSOLETA (le ristampe non cambiano).
--   SALTA, e lo dice nel riepilogo, una copia che:
--   * ha gia' una BOZZA attiva (un lavoro in corso di qualcuno);
--   * non ha i punti d'aggancio delle note (ritoccata): resta
--     CONTESTO_SUPERATO nello scarto, e la ripubblica chi amministra i
--     modelli (guida documenti-e-stampe §4.3).
--   Criterio, non id: rilanciato non trova piu' niente da fare.
--   Il COMMIT e' in fondo.
-- ⚠️ Le tre funzioni pg_temp, le costanti e l'elenco dei sei tipi sono il
--   testo del 20261208-59, ricavato da lui (non e' una copia da estrarre:
--   questo file si cancella all'archiviazione del brief, come lo script K-S2
--   della forma 6).
-- ------------------------------------------------------------

BEGIN;

CREATE TEMP TABLE lotto_d_riepilogo (
    template_id  bigint,
    emittente_id bigint,
    codice       text,
    esito        text,
    da_versione  integer,
    versione_id  bigint,
    forma        integer,
    obsolete     integer
) ON COMMIT DROP;

-- Quante volte p_ago compare in p_testo.
CREATE FUNCTION pg_temp.fn_conta(p_testo text, p_ago text) RETURNS integer
LANGUAGE sql IMMUTABLE AS $fn$
    SELECT (length(p_testo) - length(replace(p_testo, p_ago, ''))) / length(p_ago);
$fn$;

-- La posizione dell'ULTIMA occorrenza di p_ago in p_testo (0 se manca).
CREATE FUNCTION pg_temp.fn_ultima(p_testo text, p_ago text) RETURNS integer
LANGUAGE sql IMMUTABLE AS $fn$
    SELECT CASE WHEN strpos(reverse(p_testo), reverse(p_ago)) = 0 THEN 0
                ELSE length(p_testo) - strpos(reverse(p_testo), reverse(p_ago))
                     - length(p_ago) + 2
           END;
$fn$;

-- L'HTML di un modello con le note del documento. p_ciclo e' il tag del
-- ciclo delle righe. Solleva se un punto d'aggancio manca o si ripete.
CREATE FUNCTION pg_temp.fn_html_con_note(p_html text, p_ciclo text) RETURNS text
LANGUAGE plpgsql AS $fn$
DECLARE
    c_macro CONSTANT text := array_to_string(ARRAY[
        '',
        '  {#- Le note del documento: le sceglie e le ordina il database',
        '      (vendite.fn_note_da_stampare), qui si stampano e basta. Una nota e''',
        '      {testo, html, stile}: html esiste solo per una nota in Markdown, gia''',
        '      ripulita dal backend; testo passa con l''escape del render. #}',
        '  {%- macro nota(n) -%}',
        '    {%- if n.get("html") -%}',
        '      <div class="nota nota-html nota-{{ n.get("stile") }}">{{ n.get("html") | safe }}</div>',
        '    {%- else -%}',
        '      <div class="nota nota-{{ n.get("stile") }}">{{ n.get("testo") }}</div>',
        '    {%- endif -%}',
        '  {%- endmacro %}',
        '  {%- macro note_testata(elenco, classe) -%}',
        '    {%- if elenco %}',
        '    <section class="section note-documento {{ classe }}">',
        '      {%- for n in elenco %}',
        '      {{ nota(n) }}',
        '      {%- endfor %}',
        '    </section>',
        '    {%- endif -%}',
        '  {%- endmacro %}',
        '  {%- macro note_riga(elenco, colonne) -%}',
        '    {%- for n in elenco or [] %}',
        '            <tr class="nota-riga">',
        '              <td></td>',
        '              <td colspan="{{ colonne - 1 }}">{{ nota(n) }}</td>',
        '            </tr>',
        '    {%- endfor -%}',
        '  {%- endmacro %}'], E'\n');
    c_else  CONSTANT text := '{% else %}';
    c_sez   CONSTANT text := '<section class="section">';
    v       text := p_html;
    -- posizioni e conteggi di sottostringhe: nessuna colonna di cui siano il riflesso
    v_pos   integer;
    v_vuota integer;
    v_else  integer;
    v_col   text;
BEGIN
    IF pg_temp.fn_conta(v, '<body>') <> 1 OR pg_temp.fn_conta(v, '</main>') <> 1
       OR pg_temp.fn_conta(v, p_ciclo) <> 1 THEN
        RAISE EXCEPTION '<body>, </main> o «%» non compaiono una volta sola: il template e'' stato ritoccato.', p_ciclo;
    END IF;

    -- Il piede, prima di </main>.
    v := replace(v, '</main>',
                 '  {{ note_testata(note_documento.get("piede"), "note-piede") }}' || E'\n' || '  </main>');

    -- La riga «vuota» del ciclo: da li' le colonne della tabella.
    v_pos   := strpos(v, p_ciclo);
    v_col   := substring(substr(v, v_pos) FROM 'colspan="([0-9]+)" class="muted"');
    IF v_col IS NULL THEN
        RAISE EXCEPTION 'Dopo «%» non c''e'' la riga vuota del ciclo (colspan … class="muted").', p_ciclo;
    END IF;
    v_vuota := v_pos - 1 + strpos(substr(v, v_pos), 'colspan="' || v_col || '" class="muted"');

    -- Le note sotto la riga: prima del {% else %} del ciclo.
    v_else := pg_temp.fn_ultima(left(v, v_vuota - 1), c_else);
    IF v_else <= v_pos THEN
        RAISE EXCEPTION 'Il ciclo «%» non ha il suo {%% else %%} prima della riga vuota.', p_ciclo;
    END IF;
    v := left(v, v_else - 1)
         || '{{ note_riga(r.get("note_dopo"), ' || v_col || ') }}' || E'\n' || '          '
         || substr(v, v_else);

    -- La sezione, dopo la </section> che chiude la tabella delle righe.
    v_vuota := v_pos - 1 + strpos(substr(v, v_pos), 'colspan="' || v_col || '" class="muted"');
    v_else  := v_vuota - 1 + strpos(substr(v, v_vuota), '</section>');
    IF v_else < v_vuota THEN
        RAISE EXCEPTION 'La tabella delle righe non chiude la sua <section>.';
    END IF;
    v := left(v, v_else - 1 + length('</section>'))
         || E'\n\n' || '    {{ note_testata(note_documento.get("sezione"), "note-sezione") }}'
         || substr(v, v_else + length('</section>'));

    -- Le note sopra la riga: subito dopo il tag del ciclo.
    v := left(v, v_pos - 1 + length(p_ciclo))
         || E'\n' || '            {{ note_riga(r.get("note_prima"), ' || v_col || ') }}'
         || substr(v, v_pos + length(p_ciclo));

    -- L'intestazione, prima della <section> che apre la tabella delle righe.
    v_else := pg_temp.fn_ultima(left(v, v_pos - 1), c_sez);
    IF v_else = 0 THEN
        RAISE EXCEPTION 'La tabella delle righe non sta in una <section class="section">.';
    END IF;
    v := left(v, v_else - 1)
         || '{{ note_testata(note_documento.get("intestazione"), "note-intestazione") }}' || E'\n\n' || '    '
         || substr(v, v_else);

    -- Le macro, in testa al body.
    v := replace(v, '<body>', '<body>' || c_macro);
    RETURN v;
END;
$fn$;

DO $lottod$
DECLARE
    c_marcatore CONSTANT documenti.template_documenti_versioni.html_template%TYPE := 'note_documento';
    c_css       CONSTANT documenti.template_documenti_versioni.css_template%TYPE := array_to_string(ARRAY[
        '',
        '/* Le note del documento: testata e righe. Una classe per stile di config.note_stili. */',
        '.nota { white-space: pre-line; margin: 1px 0; }',
        '.nota-html { white-space: normal; }',
        '.nota-html p { margin: 0 0 2px 0; }',
        '.note-documento { margin-top: 6px; }',
        'tr.nota-riga td { border-top: none; padding-top: 0; padding-bottom: 2px; }',
        '.nota-GRASSETTO { font-weight: 700; }',
        '.nota-AVVISO { font-weight: 700; color: #92400e; }',
        '.nota-PICCOLO { font-size: 7.5pt; color: #6b7280; }',
        ''], E'\n');
    -- Q-LD-7, a testo esatto. Il preventivo: il numero e il blocco morto.
    c_prev_nr_vecchio CONSTANT text := '<td>{{ r.get("ordine") or loop.index }}</td>';
    c_prev_nr_nuovo   CONSTANT text := '<td>{{ r.get("riga_nr") or loop.index }}</td>';
    c_prev_note_vecchio CONSTANT text := array_to_string(ARRAY[
        '                {% if r.get("note") %}',
        '                  <div class="row-note">{{ r.get("note") }}</div>',
        '                {% endif %}',
        ''], E'\n');
    -- I testi del software sulla carta.
    c_demo_prev CONSTANT text := array_to_string(ARRAY[
        '    <section class="conditions">',
        '      <strong>Note demo.</strong>',
        '      Template HTML di prova per stampa preventivo. Il contenuto usa solo il',
        '      document context PREVENTIVO e non esegue query o chiamate esterne.',
        '    </section>',
        ''], E'\n');
    c_demo_contr CONSTANT text := array_to_string(ARRAY[
        '    <section class="conditions">',
        '      <strong>Note demo.</strong>',
        '      Template HTML di prova per stampa contratto. Il contenuto usa solo il',
        '      document context CONTRATTO e non esegue query o chiamate esterne.',
        '    </section>',
        ''], E'\n');
    c_demo_ord CONSTANT text := array_to_string(ARRAY[
        '    <section class="conditions">',
        '      <strong>Note demo.</strong>',
        '      Template HTML di prova per stampa conferma d''ordine. Il contenuto usa solo il',
        '      document context ORDINE_VENDITA e non esegue query o chiamate esterne.',
        '    </section>',
        ''], E'\n');
    c_demo_off_vecchio CONSTANT text := array_to_string(ARRAY[
        '      <strong>Note demo.</strong>',
        '      Template HTML di prova per stampa offerta commerciale. Il contenuto usa',
        '      solo il document context `OFFERTA_COMMERCIALE` e non esegue query o',
        '      chiamate esterne. La validita'' della presente offerta e'' quella indicata'], E'\n');
    c_demo_off_nuovo CONSTANT text :=
        '      La validita'' della presente offerta e'' quella indicata';
    c_ddt_vecchio CONSTANT text := array_to_string(ARRAY[
        '      Il presente documento non costituisce fattura. Template HTML basato sul',
        '      document context DDT_VENDITA: nessuna query o chiamata esterna.'], E'\n');
    c_ddt_nuovo CONSTANT text := '      Il presente documento non costituisce fattura.';
    c_fatt_vecchio CONSTANT text := array_to_string(ARRAY[
        '      Documento leggibile prodotto dal document context FATTURA (nessuna query o chiamata',
        '      esterna). Il documento fiscale valido è la fattura elettronica trasmessa al Sistema di'], E'\n');
    c_fatt_nuovo CONSTANT text :=
        '      Il documento fiscale valido è la fattura elettronica trasmessa al Sistema di';
    v_oggi      CONSTANT documenti.template_documenti_versioni.valido_dal%TYPE := script.fn_data_operativa();
    r           record;
    c           record;
    -- un indice nell'elenco delle sostituzioni: nessuna colonna
    i           integer;
    v_html      documenti.template_documenti_versioni.html_template%TYPE;
    v_nuova     documenti.template_documenti_versioni.id%TYPE;
    v_esito     record;
BEGIN
    FOR r IN
        SELECT x.sorgente, x.output, x.codice, x.forma, x.ciclo, x.sostituzioni
          FROM (VALUES
                ('PREVENTIVO', 'PREVENTIVO', 'preventivo', 3, '{% for r in righe %}',
                 ARRAY[c_prev_nr_vecchio, c_prev_nr_nuovo, c_prev_note_vecchio, '', c_demo_prev, '']),
                ('CONTRATTO', 'CONTRATTO', 'contratto', 3, '{% for r in righe %}',
                 ARRAY[c_demo_contr, '']),
                ('OFFERTA_COMMERCIALE', 'OFFERTA_COMMERCIALE', 'offerta_commerciale', 3, '{% for r in eccezioni %}',
                 ARRAY[c_demo_off_vecchio, c_demo_off_nuovo]),
                ('ORDINE_VENDITA', 'ORDINE_VENDITA', 'ordine_vendita', 4, '{% for r in righe %}',
                 ARRAY[c_demo_ord, '']),
                ('DDT_VENDITA', 'DDT_VENDITA', 'ddt_vendita', 3, '{% for r in righe %}',
                 ARRAY[c_ddt_vecchio, c_ddt_nuovo]),
                ('FATTURA', 'FATTURA_VENDITA', 'fattura_vendita', 7, '{% for r in righe %}',
                 ARRAY[c_fatt_vecchio, c_fatt_nuovo])
               ) AS x(sorgente, output, codice, forma, ciclo, sostituzioni)
    LOOP
        FOR c IN
            SELECT DISTINCT ON (t.id)
                   t.id AS template_id, t.emittente_fiscale_id, t.codice_interno, v.*
              FROM documenti.template_documenti t
              JOIN config.sorgenti s ON s.id = t.sorgente_tipo_id
              JOIN documenti.tipi_documento_output o ON o.id = t.tipo_documento_output_id
              JOIN documenti.template_documenti_versioni v ON v.template_documento_id = t.id
             WHERE NOT t.standard
               AND t.attivo
               AND s.codice_interno = r.sorgente
               AND o.codice_interno = r.output
               AND v.stato = 'PUBBLICATA'
               AND v.attivo
               AND v.validita @> v_oggi
             ORDER BY t.id, v.versione DESC, v.id DESC
        LOOP
            -- Solo le copie nella forma di prima che non stampano ancora le note.
            CONTINUE WHEN c.versione_contesto <> r.forma - 1 OR strpos(c.html_template, c_marcatore) > 0;

            IF EXISTS (SELECT 1 FROM documenti.template_documenti_versioni b
                        WHERE b.template_documento_id = c.template_id
                          AND b.stato = 'BOZZA' AND b.attivo) THEN
                INSERT INTO lotto_d_riepilogo VALUES (c.template_id, c.emittente_fiscale_id, c.codice_interno,
                    'saltata: ha una BOZZA attiva', c.versione, NULL, NULL, NULL);
                CONTINUE;
            END IF;

            -- Le sostituzioni a testo esatto, solo dove il testo c'e' una volta.
            v_html := c.html_template;
            FOR i IN 1 .. array_length(r.sostituzioni, 1) BY 2 LOOP
                IF pg_temp.fn_conta(v_html, r.sostituzioni[i]) = 1 THEN
                    v_html := replace(v_html, r.sostituzioni[i], r.sostituzioni[i + 1]);
                END IF;
            END LOOP;

            -- I punti d'aggancio delle note: una copia ritoccata si salta.
            BEGIN
                v_html := pg_temp.fn_html_con_note(v_html, r.ciclo);
            EXCEPTION WHEN raise_exception THEN
                INSERT INTO lotto_d_riepilogo VALUES (c.template_id, c.emittente_fiscale_id, c.codice_interno,
                    'saltata: ' || SQLERRM, c.versione, NULL, NULL, NULL);
                CONTINUE;
            END;

            INSERT INTO documenti.template_documenti_versioni (
                template_documento_id, stato, titolo,
                formato_template, html_template, css_template,
                markdown_template, render_engine_id, page_format,
                page_orientation, margin_top_mm, margin_right_mm,
                margin_bottom_mm, margin_left_mm, context_schema,
                versione_contesto, derivata_da_versione_id, meta)
            VALUES (
                c.template_id, 'BOZZA', c.titolo,
                c.formato_template, v_html,
                COALESCE(c.css_template, '') || c_css,
                c.markdown_template, c.render_engine_id, c.page_format,
                c.page_orientation, c.margin_top_mm, c.margin_right_mm,
                c.margin_bottom_mm, c.margin_left_mm, c.context_schema,
                r.forma, c.derivata_da_versione_id,
                c.meta || jsonb_build_object(
                    'brief',               'brief-db-righe-documento-posizione-descrizione-note',
                    'origine',             'Q-LD-6, SQL una tantum',
                    'origine_versione_id', c.id,
                    'motivo',              'le note del documento in stampa; forma ' || r.forma))
            RETURNING id INTO v_nuova;

            SELECT * INTO v_esito
              FROM documenti.fn_pubblica_template_documento_versione(v_nuova, v_oggi, r.forma, NULL);

            INSERT INTO lotto_d_riepilogo VALUES (c.template_id, c.emittente_fiscale_id, c.codice_interno,
                'pubblicata', c.versione, v_nuova, r.forma, v_esito.versioni_obsolete);
        END LOOP;
    END LOOP;
END
$lottod$;

SELECT * FROM lotto_d_riepilogo ORDER BY codice, emittente_id, template_id;

DROP FUNCTION pg_temp.fn_html_con_note(text, text);
DROP FUNCTION pg_temp.fn_ultima(text, text);
DROP FUNCTION pg_temp.fn_conta(text, text);

COMMIT;
