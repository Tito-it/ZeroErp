# ⚙️ Funzione `fn_business_pronto`

```sql
CREATE FUNCTION fn_business_pronto(p_emittente_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_business_pronto(p_emittente_soggetto_ruolo_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(emittente_soggetto_ruolo_id bigint, emittente_codice character varying, utility_id integer, utility_codice character varying, utility_descrizione character varying, supportato boolean, pronto boolean, blocchi jsonb, avvisi jsonb)
 LANGUAGE sql
 STABLE
AS $function$
    -- Il perimetro di chi chiama, letto una volta: NULL = tutte le aziende,
    -- elenco vuoto = nessuna.
    WITH perimetro AS MATERIALIZED (
        SELECT script.fn_get_emittenti_scope_sr_ids(
                   script.fn_utente_di_sessione('anagrafiche.fn_business_pronto')) AS sr_ids
    ),
    -- Le righe: azienda in uso (accesa e non ritirata), nel perimetro, e i
    -- business che gestisce.
    business AS (
        SELECT ef.soggetto_ruolo_id AS ef_sr,
               ef.codice            AS ef_codice,
               u.id                 AS utility_id,
               u.codice             AS utility_codice,
               u.descrizione        AS utility_descrizione,
               u.supportato
          FROM anagrafiche.emittenti_fiscali ef
          JOIN anagrafiche.emittenti_fiscali_utilities e
            ON e.emittente_soggetto_ruolo_id = ef.soggetto_ruolo_id
          JOIN config.utilities u ON u.id = e.utility_id
         CROSS JOIN perimetro p
         WHERE ef.attivo IS TRUE
           AND NOT script.fn_e_obsoleto(ef.obsoleto_dal)
           AND (p_emittente_soggetto_ruolo_id IS NULL
                OR ef.soggetto_ruolo_id = p_emittente_soggetto_ruolo_id)
           AND script.fn_scope_ef_perimetro(p.sr_ids, ef.soggetto_ruolo_id)
    )
    SELECT b.ef_sr,
           b.ef_codice,
           b.utility_id,
           b.utility_codice,
           b.utility_descrizione,
           b.supportato,
           jsonb_array_length(bl.blocchi) = 0,
           bl.blocchi,
           av.avvisi
      FROM business b
     -- Le coppie (tipo documento, natura) senza registro: la fattura da una
     -- parte, le note dall'altra.
     CROSS JOIN LATERAL (
            SELECT jsonb_agg(x.coppia ORDER BY x.tipo, x.natura, x.tipo_id, x.natura_id)
                       FILTER (WHERE x.e_fattura)     AS fatture,
                   jsonb_agg(x.coppia ORDER BY x.tipo, x.natura, x.tipo_id, x.natura_id)
                       FILTER (WHERE NOT x.e_fattura) AS note
              FROM (SELECT t.descrizione AS tipo, n.descrizione AS natura,
                           t.id AS tipo_id, n.id AS natura_id,
                           n.codice_interno = 'FATTURA' AS e_fattura,
                           jsonb_build_object(
                               'tipo_doc_fiscale_id', t.id,
                               'tipo_documento',      t.descrizione,
                               'natura_doc_id',       n.id,
                               'natura',              n.descrizione) AS coppia
                      FROM vendite.fn_coppie_fattura_scoperte(b.ef_sr, b.utility_id) k
                      JOIN config.tipi_doc_fiscale t   ON t.id = k.tipo_doc_fiscale_id
                      JOIN config.nature_doc_fiscale n ON n.id = k.natura_doc_id) x
           ) c
     -- Le famiglie senza registro: quelle che portano alla fattura, e quelle
     -- che vengono dopo (elenco chiuso: una famiglia nuova sta fra le prime).
     CROSS JOIN LATERAL (
            SELECT jsonb_agg(x.famiglia ORDER BY x.descrizione, x.codice)
                       FILTER (WHERE NOT x.dopo) AS prima,
                   jsonb_agg(x.famiglia ORDER BY x.descrizione, x.codice)
                       FILTER (WHERE x.dopo)     AS dopo
              FROM (SELECT k.descrizione, k.famiglia_documento AS codice,
                           k.famiglia_documento IN ('RESO_VENDITA', 'DISTINTA_INCASSO') AS dopo,
                           jsonb_build_object(
                               'famiglia_documento', k.famiglia_documento,
                               'descrizione',        k.descrizione) AS famiglia
                      FROM vendite.fn_famiglie_senza_registro(b.ef_sr, b.utility_id) k) x
           ) f
     CROSS JOIN LATERAL (
            SELECT COALESCE(jsonb_agg(m.motivo ORDER BY m.ordine), '[]'::jsonb) AS blocchi
              FROM (
                    -- 1. Il ruolo cliente non e' ammesso per il business: la
                    --    tendina del conto non lo propone.
                    SELECT 1 AS ordine,
                           jsonb_build_object(
                               'reason',     'RUOLO_CLIENTE_NON_AMMESSO',
                               'reason_key', 'anagrafiche.business_pronto.blocco_reason.ruolo_cliente_non_ammesso',
                               'dettaglio',  jsonb_build_object('ruolo', 'CL')) AS motivo
                     WHERE NOT EXISTS (
                             SELECT 1
                               FROM anagrafiche.fn_utilities_emittente(b.ef_sr, 'CL') x
                              WHERE x.utility_id = b.utility_id)
                    UNION ALL
                    -- 2. Nessun tipo di listino ammesso: ferma il listino e le
                    --    righe di offerta e contratto.
                    SELECT 2,
                           jsonb_build_object(
                               'reason',     'NESSUN_TIPO_LISTINO',
                               'reason_key', 'anagrafiche.business_pronto.blocco_reason.nessun_tipo_listino',
                               'dettaglio',  '{}'::jsonb)
                     WHERE NOT EXISTS (
                             SELECT 1
                               FROM config.listini_tipologie lt
                              WHERE config.fn_tipologia_listino_ammessa(b.utility_id, lt.id))
                    UNION ALL
                    -- 3. La fattura non ha un registro: ferma l'emissione.
                    SELECT 3,
                           jsonb_build_object(
                               'reason',     'REGISTRO_FATTURE_MANCANTE',
                               'reason_key', 'anagrafiche.business_pronto.blocco_reason.registro_fatture_mancante',
                               'dettaglio',  jsonb_build_object('coppie', c.fatture))
                     WHERE c.fatture IS NOT NULL
                    UNION ALL
                    -- 4. Un documento che porta alla fattura non ha un registro:
                    --    ferma la sua nascita.
                    SELECT 4,
                           jsonb_build_object(
                               'reason',     'REGISTRO_DOCUMENTO_MANCANTE',
                               'reason_key', 'anagrafiche.business_pronto.blocco_reason.registro_documento_mancante',
                               'dettaglio',  jsonb_build_object('famiglie', f.prima))
                     WHERE f.prima IS NOT NULL
                   ) m
           ) bl
     CROSS JOIN LATERAL (
            SELECT COALESCE(jsonb_agg(m.motivo ORDER BY m.ordine), '[]'::jsonb) AS avvisi
              FROM (
                    -- 1. Nessun listino con un prezzo: non ferma nessuno, ma la
                    --    prima riga d'ordine non trova da dove prenderlo.
                    SELECT 1 AS ordine,
                           jsonb_build_object(
                               'reason',     'NESSUN_LISTINO_CON_PREZZO',
                               'reason_key', 'anagrafiche.business_pronto.controllo_avviso.nessun_listino_con_prezzo',
                               'dettaglio',  '{}'::jsonb) AS motivo
                     WHERE NOT vendite.fn_business_ha_listino_con_prezzo(b.ef_sr, b.utility_id)
                    UNION ALL
                    -- 2. Le note di credito e di debito non hanno un registro.
                    SELECT 2,
                           jsonb_build_object(
                               'reason',     'REGISTRO_NOTE_MANCANTE',
                               'reason_key', 'anagrafiche.business_pronto.controllo_avviso.registro_note_mancante',
                               'dettaglio',  jsonb_build_object('coppie', c.note))
                     WHERE c.note IS NOT NULL
                    UNION ALL
                    -- 3. Un documento che viene dopo la fattura non ha un registro.
                    SELECT 3,
                           jsonb_build_object(
                               'reason',     'REGISTRO_SUCCESSIVO_MANCANTE',
                               'reason_key', 'anagrafiche.business_pronto.controllo_avviso.registro_successivo_mancante',
                               'dettaglio',  jsonb_build_object('famiglie', f.dopo))
                     WHERE f.dopo IS NOT NULL
                    UNION ALL
                    -- 4. Processi di un passo scritto per il business senza regola
                    --    di ripresa: il lotto li esegue, senza registrarne la corsa.
                    SELECT 4,
                           jsonb_build_object(
                               'reason',     'PASSO_FATTURAZIONE_SENZA_REGOLA',
                               'reason_key', 'anagrafiche.business_pronto.controllo_avviso.passo_fatturazione_senza_regola',
                               'dettaglio',  jsonb_build_object('processi', s.processi))
                      FROM (SELECT jsonb_agg(
                                       jsonb_build_object(
                                           'pipeline_id', k.pipeline_id,
                                           'task_code',   k.task_code)
                                       ORDER BY k.pipeline_id, k.task_code) AS processi
                              FROM vendite.fn_pipeline_processi_senza_policy(b.utility_id) k) s
                     WHERE s.processi IS NOT NULL
                   ) m
           ) av
     ORDER BY b.ef_codice, b.utility_codice, b.ef_sr, b.utility_id;
$function$

COMMENT ON FUNCTION anagrafiche.fn_business_pronto(p_emittente_soggetto_ruolo_id bigint)
IS 'LETTORE: per ogni azienda in uso (accesa e non ritirata, script.fn_e_obsoleto) nel perimetro di chi chiama (o per quella indicata) e per ogni business che gestisce, che cosa manca per arrivare alla prima fattura. pronto = nessun blocco; gli avvisi non lo cambiano. blocchi e avvisi sono elenchi di {reason, reason_key, dettaglio}, vuoti se non c''e'' niente da dire. Blocchi, nell''ordine: RUOLO_CLIENTE_NON_AMMESSO (anagrafiche.fn_utilities_emittente col ruolo cliente non propone il business), NESSUN_TIPO_LISTINO (config.fn_tipologia_listino_ammessa non ammette nessun tipo), REGISTRO_FATTURE_MANCANTE (vendite.fn_coppie_fattura_scoperte per la natura FATTURA, dettaglio.coppie), REGISTRO_DOCUMENTO_MANCANTE (vendite.fn_famiglie_senza_registro tolte le famiglie che vengono dopo la fattura, dettaglio.famiglie). Avvisi, nell''ordine: NESSUN_LISTINO_CON_PREZZO (vendite.fn_business_ha_listino_con_prezzo), REGISTRO_NOTE_MANCANTE (vendite.fn_coppie_fattura_scoperte per le altre nature, dettaglio.coppie), REGISTRO_SUCCESSIVO_MANCANTE (le famiglie RESO_VENDITA e DISTINTA_INCASSO di vendite.fn_famiglie_senza_registro, dettaglio.famiglie), PASSO_FATTURAZIONE_SENZA_REGOLA (vendite.fn_pipeline_processi_senza_policy, dettaglio.processi: il lotto esegue quei processi senza registrarne la corsa). Una famiglia di documento nuova e'' un blocco finche'' non entra fra quelle che vengono dopo la fattura. Le reason_key stanno negli spazi anagrafiche.business_pronto.blocco_reason e anagrafiche.business_pronto.controllo_avviso. Nessuna regola e'' riscritta qui: ogni voce chiama la funzione che la dice a chi esegue. Perimetro da script.fn_get_emittenti_scope_sr_ids: tutte le aziende per il super admin, nessuna senza utente di sessione. Non solleva, tranne che per un utente di sessione malformato. STABLE, LANGUAGE sql, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
