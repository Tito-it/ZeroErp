{% include-markdown "it/dbzero/script/manual/fn_check_magazzino_ritirabile.md" %}
# ⚙️ Funzione `fn_check_magazzino_ritirabile`

```sql
CREATE FUNCTION fn_check_magazzino_ritirabile(p_magazzino_id bigint, p_ubicazione_id bigint, p_dal date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_magazzino_ritirabile(p_magazzino_id bigint, p_ubicazione_id bigint, p_dal date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: i motivi per cui il magazzino (p_ubicazione_id NULL) o una sua
--   ubicazione non si ritira dalla data p_dal. Funzione PURA: non scrive,
--   non solleva (tranne il guard di parametro).
-- Consumatori: magazzino.trgfn_magazzini_guard_ritiro e
--   magazzino.trgfn_ubicazioni_guard_ritiro, che sollevano il primo motivo.
-- Ritorna: [] se si ritira, altrimenti TUTTI i motivi, nell'ordine data >
--   merce > blocchi > documenti > ubicazioni interne:
--   {codice, reason, reason_key, dettaglio, valori}.
DECLARE
    v_motivi     jsonb := '[]'::jsonb;
    v_mag_codice magazzino.magazzini.codice%TYPE;
    v_ubi_codice magazzino.ubicazioni.codice%TYPE;
    -- text: il soggetto della frase, composto qui
    v_cosa       text;
    v_contesto   jsonb;
    v_ultimo     magazzino.magazzini.obsoleto_dal%TYPE;
    -- bigint: conteggi
    v_n          bigint;
    v_articolo   catalogo.articoli.codice%TYPE;
    -- text: l'etichetta composta da fn_magazzino_documenti_aperti
    v_documento  text;
    v_interna    magazzino.ubicazioni.codice%TYPE;
BEGIN
    IF num_nulls(p_magazzino_id, p_dal) > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_check_magazzino_ritirabile',
            'E_MAG_CHIAMATA_NON_VALIDA',
            jsonb_build_object('detail', 'magazzino e data obbligatori',
                               'p_magazzino_id', p_magazzino_id,
                               'p_ubicazione_id', p_ubicazione_id,
                               'p_dal', p_dal),
            NULL::uuid,
            'script.fn_check_magazzino_ritirabile',
            'p_magazzino_id, p_dal (tutti e due obbligatori)');
    END IF;

    -- I codici per la frase, non per decidere.
    SELECT m.codice INTO v_mag_codice FROM magazzino.magazzini m WHERE m.id = p_magazzino_id;
    v_cosa := 'il magazzino ' || COALESCE(v_mag_codice, p_magazzino_id::text);
    IF p_ubicazione_id IS NOT NULL THEN
        SELECT u.codice INTO v_ubi_codice FROM magazzino.ubicazioni u WHERE u.id = p_ubicazione_id;
        v_cosa := 'l''ubicazione ' || COALESCE(v_ubi_codice, p_ubicazione_id::text)
                  || ' del magazzino ' || COALESCE(v_mag_codice, p_magazzino_id::text);
    END IF;
    v_contesto := jsonb_build_object('campo', 'obsoleto_dal', 'magazzino_id', p_magazzino_id,
                                     'ubicazione_id', p_ubicazione_id);

    -- ============================================================
    -- 1) La data: non futura, e non prima dell'ultimo movimento.
    -- ============================================================
    IF p_dal > script.fn_data_operativa() THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_MAG_RITIRO_DATA_FUTURA',
            'reason',     'RITIRO_DATA_FUTURA',
            'reason_key', 'magazzino.ritiro.blocco.data_futura',
            'dettaglio',  v_contesto || jsonb_build_object('obsoleto_dal', p_dal),
            -- «Non si puo' ritirare %s dal %s: ...»
            'valori',     jsonb_build_array(v_cosa, to_char(p_dal, 'DD/MM/YYYY')));
    END IF;

    SELECT script.fn_giorno_operativo(max(m.data_mov)) INTO v_ultimo
      FROM magazzino.movimenti m
     WHERE m.magazzino_id = p_magazzino_id
       AND (p_ubicazione_id IS NULL OR m.ubicazione_id = p_ubicazione_id);
    IF v_ultimo > p_dal THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_MAG_RITIRO_PRIMA_DI_UN_MOVIMENTO',
            'reason',     'RITIRO_PRIMA_DI_UN_MOVIMENTO',
            'reason_key', 'magazzino.ritiro.blocco.prima_di_un_movimento',
            'dettaglio',  v_contesto || jsonb_build_object('obsoleto_dal', p_dal,
                                                           'ultimo_movimento_il', v_ultimo),
            -- «Non si puo' ritirare %s dal %s: l'ultimo movimento e' del %s.»
            'valori',     jsonb_build_array(v_cosa, to_char(p_dal, 'DD/MM/YYYY'),
                                            to_char(v_ultimo, 'DD/MM/YYYY')));
    END IF;

    -- ============================================================
    -- 2) La merce: saldo zero in OGNI posizione, non solo in totale.
    -- ============================================================
    SELECT count(DISTINCT z.articolo_id), min(a.codice)
      INTO v_n, v_articolo
      FROM (SELECT m.articolo_id
              FROM magazzino.movimenti m
             WHERE m.magazzino_id = p_magazzino_id
               AND (p_ubicazione_id IS NULL OR m.ubicazione_id = p_ubicazione_id)
             GROUP BY m.articolo_id, m.lotto_id, m.asset_id, m.ubicazione_id
            HAVING sum(m.qta) <> 0) z
      JOIN catalogo.articoli a ON a.id = z.articolo_id;
    IF v_n > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_MAG_RITIRO_CON_GIACENZA',
            'reason',     'RITIRO_CON_GIACENZA',
            'reason_key', 'magazzino.ritiro.blocco.con_giacenza',
            'dettaglio',  v_contesto || jsonb_build_object('articoli', v_n),
            -- «Non si puo' ritirare %s: non e' vuoto. Articoli con giacenza: %s, a partire da %s.»
            'valori',     jsonb_build_array(v_cosa, v_n::text, v_articolo));
    END IF;

    -- ============================================================
    -- 3) I blocchi e gli altri attesi ancora aperti.
    -- ============================================================
    SELECT count(*), min(a.codice)
      INTO v_n, v_articolo
      FROM magazzino.movimenti_attesi x
      JOIN catalogo.articoli a ON a.id = x.articolo_id
     WHERE x.magazzino_id = p_magazzino_id
       AND x.stato = 'APERTA'
       AND (p_ubicazione_id IS NULL OR x.ubicazione_id = p_ubicazione_id);
    IF v_n > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_MAG_RITIRO_CON_BLOCCHI',
            'reason',     'RITIRO_CON_BLOCCHI',
            'reason_key', 'magazzino.ritiro.blocco.con_blocchi',
            'dettaglio',  v_contesto || jsonb_build_object('blocchi', v_n),
            -- «Non si puo' ritirare %s: ci sono blocchi aperti (%s), a partire dall'articolo %s.»
            'valori',     jsonb_build_array(v_cosa, v_n::text, v_articolo));
    END IF;

    -- ============================================================
    -- 4) I documenti che possono ancora muovere merce qui.
    -- ============================================================
    SELECT count(*), (array_agg(d.etichetta ORDER BY d.famiglia, d.documento_id))[1]
      INTO v_n, v_documento
      FROM script.fn_magazzino_documenti_aperti(p_magazzino_id, p_ubicazione_id) d;
    IF v_n > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_MAG_RITIRO_CON_DOCUMENTI_APERTI',
            'reason',     'RITIRO_CON_DOCUMENTI_APERTI',
            'reason_key', 'magazzino.ritiro.blocco.con_documenti_aperti',
            'dettaglio',  v_contesto || jsonb_build_object('documenti', v_n),
            -- «Non si puo' ritirare %s: ci sono documenti ancora aperti (%s), a partire da: %s.»
            'valori',     jsonb_build_array(v_cosa, v_n::text, v_documento));
    END IF;

    -- ============================================================
    -- 5) Solo l'ubicazione: quelle che contiene sono gia' ritirate.
    -- ============================================================
    IF p_ubicazione_id IS NOT NULL THEN
        SELECT count(*), min(u.codice) INTO v_n, v_interna
          FROM magazzino.ubicazioni u
         WHERE u.parent_id = p_ubicazione_id
           AND u.attivo
           AND NOT script.fn_e_obsoleto(u.obsoleto_dal);
        IF v_n > 0 THEN
            v_motivi := v_motivi || jsonb_build_object(
                'codice',     'E_MAG_RITIRO_CON_UBICAZIONI_IN_USO',
                'reason',     'RITIRO_CON_UBICAZIONI_IN_USO',
                'reason_key', 'magazzino.ritiro.blocco.con_ubicazioni_in_uso',
                'dettaglio',  v_contesto || jsonb_build_object('ubicazioni', v_n),
                -- «Non si puo' ritirare %s: contiene ubicazioni ancora in uso (%s), a partire da %s.»
                'valori',     jsonb_build_array(v_cosa, v_n::text, v_interna));
        END IF;
    END IF;

    RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_magazzino_ritirabile(p_magazzino_id bigint, p_ubicazione_id bigint, p_dal date)
IS 'I motivi per cui un magazzino, o una sua ubicazione (p_ubicazione_id; NULL = il magazzino intero), non si ritira dalla data p_dal. Pura, STABLE, INVOKER: [] se si ritira, altrimenti TUTTI i motivi {codice, reason, reason_key, dettaglio, valori}, in ordine: data futura (E_MAG_RITIRO_DATA_FUTURA) o prima dell''ultimo movimento (E_MAG_RITIRO_PRIMA_DI_UN_MOVIMENTO); merce, cioe'' un saldo diverso da zero in una posizione qualunque, anche se il totale e'' zero (E_MAG_RITIRO_CON_GIACENZA); blocchi aperti (E_MAG_RITIRO_CON_BLOCCHI); documenti che possono ancora muovere merce li'', da script.fn_magazzino_documenti_aperti (E_MAG_RITIRO_CON_DOCUMENTI_APERTI); per l''ubicazione, altre ubicazioni in uso al suo interno (E_MAG_RITIRO_CON_UBICAZIONI_IN_USO). Il magazzino predefinito non e'' un motivo di questa funzione: lo dice il guard, perche'' vale anche per lo spegnimento. La leggono i guard del ritiro, che sollevano il primo motivo. Le reason_key magazzino.ritiro.blocco.* sono chiavi i18n del frontend.';
```

</div>

---
{% include-markdown "signature-core.md" %}
