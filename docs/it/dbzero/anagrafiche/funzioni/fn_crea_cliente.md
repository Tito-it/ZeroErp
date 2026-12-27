{% include-markdown "it/dbzero/anagrafiche/manual/fn_crea_cliente.md" %}
# ⚙️ Funzione `fn_crea_cliente`

```sql
CREATE FUNCTION fn_crea_cliente(p_soggetto_id uuid, p_utility_id integer, p_campi jsonb, p_billing_account jsonb, p_contatto jsonb, p_indirizzi jsonb, p_billing_account_id bigint, p_istanza_utility_id bigint, p_istanza jsonb, p_emittente_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_crea_cliente(p_soggetto_id uuid, p_utility_id integer DEFAULT NULL::integer, p_campi jsonb DEFAULT '{}'::jsonb, p_billing_account jsonb DEFAULT '{}'::jsonb, p_contatto jsonb DEFAULT NULL::jsonb, p_indirizzi jsonb DEFAULT '[]'::jsonb, p_billing_account_id bigint DEFAULT NULL::bigint, p_istanza_utility_id bigint DEFAULT NULL::bigint, p_istanza jsonb DEFAULT '{}'::jsonb, p_emittente_soggetto_ruolo_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(cliente_id bigint, billing_account_id bigint, istanza_utility_id bigint, soggetto_ruolo_id bigint)
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_campi      jsonb := script.fn_togli_chiavi_null(COALESCE(p_campi, '{}'::jsonb));
    v_ba         jsonb := COALESCE(p_billing_account, '{}'::jsonb);
    v_istanza    jsonb := COALESCE(p_istanza, '{}'::jsonb);
    v_nascita    jsonb := '{}'::jsonb;
    v_sr_id      anagrafiche.clienti.soggetto_ruolo_id%TYPE;
    v_ba_id      anagrafiche.clienti.billing_account_id%TYPE := p_billing_account_id;
    v_ist_id     anagrafiche.clienti.istanza_utility_id%TYPE := p_istanza_utility_id;
    v_cliente_id anagrafiche.clienti.id%TYPE;
    -- Gli indirizzi: elementi in jsonb, nessuna colonna dietro.
    v_del_ruolo  jsonb := '[]'::jsonb;   -- quelli che vanno al ruolo
    v_el         jsonb;
    v_proposto   jsonb;
    v_attuale    jsonb;
    v_det_id     anagrafiche.indirizzi.indirizzo_dettaglio_id%TYPE;
    v_riga_id    anagrafiche.indirizzi.id%TYPE;
    v_azienda    anagrafiche.emittenti_fiscali_billing_account.emittente_soggetto_ruolo_id%TYPE;
    v_dest       anagrafiche.clienti.istanza_utility_id%TYPE;
    v_destini    anagrafiche.clienti.istanza_utility_id%TYPE[];
    -- Quattro risposte si'/no: nessuna colonna dietro.
    v_altra_az   boolean;   -- il ruolo ha conti con un'altra azienda
    v_gia        boolean;   -- il ruolo ha gia' un altro conto
    v_tutte      boolean;   -- l'indirizzo vale per tutte le forniture
    v_sua        boolean;   -- la riga trovata e' della fornitura
    -- Le chiavi del backend (_CLIENTE_CREATE_ALLOWED), meno la
    -- fornitura che decide la madre; piu' le date degli stati.
    c_ammesse    CONSTANT text[] := ARRAY[
        'termine_pagamento_id', 'modalita_pagamento_id', 'servizio_da_fatturare',
        'garanzia_tipo', 'garanzia_importo',
        'stato_cliente_id', 'data_attivazione', 'data_sospensione', 'data_chiusura'];
BEGIN
    -- =========================================================
    -- Scopo:
    --   Fare di un soggetto un cliente: il ruolo CL
    --   (get_or_create), il billing account (nuovo per
    --   p_utility_id dal BB, oppure p_billing_account_id), la
    --   riga di clienti coi campi di p_campi, il contatto (se
    --   c'e') e gli indirizzi. Ritorna (cliente_id,
    --   billing_account_id, istanza_utility_id,
    --   soggetto_ruolo_id).
    --
    -- Regole:
    --   - senza stato: AT, attivazione alla data operativa;
    --     con uno stato, le date sono di chi chiama (guard);
    --   - chiave estranea: E_CAMPO_NON_AMMESSO; null = assente;
    --   - BA esistente insieme ai dati di uno nuovo, o nessuno
    --     dei due: E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - gli indirizzi del primo cliente sono del ruolo; di chi
    --     e' gia' cliente, della fornitura nuova o, a richiesta,
    --     di tutte quelle con la stessa azienda (passo 5).
    -- =========================================================
    IF p_soggetto_id IS NULL
       OR jsonb_typeof(v_campi) <> 'object' OR jsonb_typeof(v_ba) <> 'object'
       OR jsonb_typeof(v_istanza) <> 'object'
       OR (p_billing_account_id IS NULL AND p_utility_id IS NULL)
       OR (p_billing_account_id IS NOT NULL
           AND (v_ba <> '{}'::jsonb OR v_istanza <> '{}'::jsonb
                OR p_emittente_soggetto_ruolo_id IS NOT NULL)) THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_crea_cliente', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('soggetto_id',        p_soggetto_id,
                               'utility_id',         p_utility_id,
                               'billing_account_id', p_billing_account_id,
                               'tipo_campi',         jsonb_typeof(v_campi)),
            NULL::uuid,
            'anagrafiche.fn_crea_cliente',
            'soggetto mancante, campi non oggetti, o billing account esistente e nuovo insieme (o nessuno dei due)');
    END IF;

    PERFORM script.fn_guard_campi_ammessi(
        v_campi, c_ammesse,
        'anagrafiche', 'anagrafiche.fn_crea_cliente',
        jsonb_build_object('soggetto_id', p_soggetto_id));

    v_sr_id := script.fn_get_or_create_soggetto_ruolo(
                   p_soggetto_id  := p_soggetto_id,
                   p_cd_int_ruolo := 'CL');

    -- 1. La fornitura: un BA nuovo dal BB, o quello indicato.
    IF v_ba_id IS NULL THEN
        SELECT b.billing_account_id, b.istanza_utility_id
          INTO v_ba_id, v_ist_id
          FROM anagrafiche.fn_crea_billing_account(
                   v_sr_id, p_utility_id, v_ba, p_istanza_utility_id, v_istanza,
                   p_emittente_soggetto_ruolo_id) b;
    ELSIF v_ist_id IS NULL THEN
        SELECT ba.istanza_utility_id
          INTO v_ist_id
          FROM anagrafiche.billing_account ba
         WHERE ba.id = v_ba_id;
    END IF;

    -- 2. Lo stato di nascita: senza stato, AT dalla data operativa
    --    (le chiavi di chi chiama vincono, la data compresa).
    IF NOT jsonb_exists(v_campi, 'stato_cliente_id') THEN
        v_nascita := jsonb_build_object(
            'stato_cliente_id', (SELECT sc.id FROM config.stati_cliente sc
                                  WHERE sc.codice_interno = 'AT'),
            'data_attivazione', script.fn_data_operativa());
    END IF;

    -- 3. Il cliente, riletto a istruzione finita
    --    (uq_clienti_billing_account): sotto la RLS, come il BA.
    v_cliente_id := (script.fn_scrivi_riga_da_jsonb(
                         'anagrafiche.clienti'::regclass,
                         v_nascita || v_campi
                         || jsonb_build_object('billing_account_id', v_ba_id,
                                               'istanza_utility_id', v_ist_id,
                                               'soggetto_ruolo_id',  v_sr_id),
                         NULL,
                         ARRAY['billing_account_id'])
                     ->> 'id')::bigint;

    -- 4. Il contatto del ruolo, dal suo BB.
    IF p_contatto IS NOT NULL THEN
        PERFORM anagrafiche.fn_crea_contatto(p_soggetto_id, v_sr_id, p_contatto);
    END IF;

    -- 5. Gli indirizzi. Quello del ruolo vale per tutte le sue
    --    forniture, anche con altre aziende: lo scrive solo il primo
    --    cliente. Per chi ha gia' un altro conto l'indirizzo e' della
    --    fornitura nuova; con tutte_le_forniture = true, di ogni
    --    fornitura non chiusa con la stessa azienda. Uguale a quello
    --    che la fornitura userebbe: non si scrive.
    v_azienda  := script.fn_get_ba_emittente_sr_id(v_ba_id);
    v_altra_az := EXISTS (
        SELECT 1 FROM unnest(script.fn_get_ruolo_emittenti_sr_ids(v_sr_id)) AS u(az)
         WHERE u.az IS DISTINCT FROM v_azienda);
    v_gia      := v_altra_az OR EXISTS (
        SELECT 1 FROM anagrafiche.billing_account ba
         WHERE ba.soggetto_ruolo_id = v_sr_id AND ba.id <> v_ba_id);

    IF jsonb_typeof(p_indirizzi) IS DISTINCT FROM 'array' THEN
        v_del_ruolo := p_indirizzi;   -- la forma la giudica il BB
    ELSE
        FOR v_el IN SELECT e FROM jsonb_array_elements(p_indirizzi) AS e LOOP
            v_tutte := false;
            IF jsonb_typeof(v_el) = 'object' THEN
                IF jsonb_typeof(v_el -> 'tutte_le_forniture') NOT IN ('boolean', 'null') THEN
                    PERFORM script.fn_log_and_raise_error(
                        'anagrafiche', 'anagrafiche.fn_crea_cliente', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
                        jsonb_build_object('campo', 'tutte_le_forniture',
                                           'soggetto_ruolo_id', v_sr_id),
                        NULL::uuid,
                        'anagrafiche.fn_crea_cliente',
                        'tutte_le_forniture non e'' vero o falso');
                END IF;
                v_tutte := COALESCE((v_el ->> 'tutte_le_forniture')::boolean, false);
                v_el    := v_el - 'tutte_le_forniture';
            END IF;

            v_el := anagrafiche.fn_indirizzo_elemento(
                        v_el, 'anagrafiche.fn_crea_cliente',
                        jsonb_build_object('soggetto_ruolo_id', v_sr_id));

            IF NOT v_gia AND NOT EXISTS (
                   SELECT 1 FROM anagrafiche.indirizzi i
                    WHERE i.soggetto_ruolo_id = v_sr_id
                      AND i.tipo_indirizzo_id = (v_el ->> 'tipo_indirizzo_id')::integer
                      AND (i.istanza_utility_id = v_ist_id OR i.istanza_utility_id IS NULL)) THEN
                v_del_ruolo := v_del_ruolo || jsonb_build_array(v_el);
                CONTINUE;
            END IF;

            -- La stessa forma della riga salvata: testi puliti e stato
            -- proposto, come li scrive il normalize della tabella.
            v_det_id   := anagrafiche.fn_indirizzo_elemento_dettaglio(v_el);
            v_proposto := anagrafiche.fn_indirizzo_elemento_da_riga(
                v_det_id,
                NULLIF(btrim(v_el ->> 'indirizzo_libero'), ''),
                CASE WHEN v_det_id IS NULL
                     THEN COALESCE((v_el ->> 'stato_id')::integer,
                                   script.fn_stato_proposto_id('anagrafiche.fn_crea_cliente')) END,
                (v_el ->> 'comune_id')::integer,
                (v_el ->> 'codice_postale_id')::integer,
                NULLIF(btrim(v_el ->> 'administrative_area'), ''),
                NULLIF(btrim(v_el ->> 'locality'), ''),
                NULLIF(btrim(v_el ->> 'sublocality'), ''),
                NULLIF(btrim(v_el ->> 'postal_code'), ''));

            v_destini := ARRAY[v_ist_id];
            IF v_tutte THEN
                v_destini := v_destini || ARRAY(
                    SELECT DISTINCT cl.istanza_utility_id
                      FROM anagrafiche.clienti cl
                      JOIN config.stati_cliente sc ON sc.id = cl.stato_cliente_id
                     WHERE cl.soggetto_ruolo_id = v_sr_id
                       AND cl.istanza_utility_id <> v_ist_id
                       -- Lo stato, non la data: un attivo puo' avere gia' la
                       -- chiusura futura, e fino ad allora si fattura.
                       AND sc.codice_interno <> ALL (anagrafiche.fn_stati_cliente_chiusi())
                       AND script.fn_get_ba_emittente_sr_id(cl.billing_account_id) = v_azienda);
            END IF;

            FOREACH v_dest IN ARRAY v_destini LOOP
                -- Quello che la fornitura userebbe: il suo, poi quello del
                -- ruolo, se nessun'altra azienda lo puo' cambiare.
                SELECT i.id, i.istanza_utility_id IS NOT NULL,
                       anagrafiche.fn_indirizzo_elemento_da_riga(
                           i.indirizzo_dettaglio_id, i.indirizzo_libero, i.stato_id,
                           i.comune_id, i.codice_postale_id, i.administrative_area,
                           i.locality, i.sublocality, i.postal_code)
                  INTO v_riga_id, v_sua, v_attuale
                  FROM anagrafiche.indirizzi i
                 WHERE i.soggetto_ruolo_id = v_sr_id
                   AND i.tipo_indirizzo_id = (v_el ->> 'tipo_indirizzo_id')::integer
                   AND (i.istanza_utility_id = v_dest
                        OR (i.istanza_utility_id IS NULL AND NOT v_altra_az))
                 ORDER BY i.istanza_utility_id NULLS LAST
                 LIMIT 1;

                CONTINUE WHEN v_proposto IS NOT DISTINCT FROM v_attuale;

                -- L'indirizzo di una fornitura e' dell'istanza, e vale per
                -- ogni sua utility: se ci vive un altro cliente non chiuso,
                -- uno diverso da quello del ruolo cambierebbe anche il suo.
                -- Il motivo e la frase sono del check del tipo.
                IF NOT v_tutte
                   AND EXISTS (
                       SELECT 1
                         FROM anagrafiche.clienti cl
                         JOIN config.stati_cliente sc ON sc.id = cl.stato_cliente_id
                        WHERE cl.istanza_utility_id = v_dest
                          AND cl.id <> v_cliente_id
                          AND sc.codice_interno <> ALL (anagrafiche.fn_stati_cliente_chiusi()))
                   AND NOT EXISTS (
                       SELECT 1
                         FROM anagrafiche.indirizzi i
                        WHERE i.soggetto_ruolo_id = v_sr_id
                          AND i.istanza_utility_id IS NULL
                          AND i.tipo_indirizzo_id = (v_el ->> 'tipo_indirizzo_id')::integer
                          AND anagrafiche.fn_indirizzo_elemento_da_riga(
                                  i.indirizzo_dettaglio_id, i.indirizzo_libero, i.stato_id,
                                  i.comune_id, i.codice_postale_id, i.administrative_area,
                                  i.locality, i.sublocality, i.postal_code) = v_proposto) THEN
                    PERFORM script.fn_raise_primo_motivo_se_presente(
                        'anagrafiche', 'anagrafiche.fn_crea_cliente',
                        anagrafiche.fn_check_tipo_indirizzo_ruolo_su_contesto(
                            (SELECT sr.tipo_ruolo_id FROM anagrafiche.soggetti_ruoli sr WHERE sr.id = v_sr_id),
                            ARRAY[(v_el ->> 'tipo_indirizzo_id')::integer],
                            (v_el ->> 'tipo_indirizzo_id')::integer,
                            script.fn_data_operativa(), v_sr_id, NULL),
                        'tipo_indirizzo_codice_interno',
                        NULL::uuid,
                        jsonb_build_object('istanza_utility_id', v_dest));
                END IF;

                IF v_sua AND v_tutte THEN
                    UPDATE anagrafiche.indirizzi i
                       SET indirizzo_dettaglio_id = (v_proposto ->> 'indirizzo_dettaglio_id')::bigint,
                           indirizzo_libero       = v_proposto ->> 'indirizzo_libero',
                           stato_id               = (v_proposto ->> 'stato_id')::integer,
                           comune_id              = (v_proposto ->> 'comune_id')::integer,
                           codice_postale_id      = (v_proposto ->> 'codice_postale_id')::integer,
                           administrative_area    = v_proposto ->> 'administrative_area',
                           locality               = v_proposto ->> 'locality',
                           sublocality            = v_proposto ->> 'sublocality',
                           postal_code            = v_proposto ->> 'postal_code',
                           geoloc                 = NULL
                     WHERE i.id = v_riga_id;
                ELSE
                    PERFORM anagrafiche.fn_crea_indirizzo_ruolo(
                        v_sr_id, v_el || jsonb_build_object('istanza_utility_id', v_dest));
                END IF;
            END LOOP;
        END LOOP;
    END IF;

    PERFORM anagrafiche.fn_crea_indirizzi_ruolo(v_sr_id, v_del_ruolo);

    RETURN QUERY SELECT v_cliente_id, v_ba_id, v_ist_id, v_sr_id;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_crea_cliente(p_soggetto_id uuid, p_utility_id integer, p_campi jsonb, p_billing_account jsonb, p_contatto jsonb, p_indirizzi jsonb, p_billing_account_id bigint, p_istanza_utility_id bigint, p_istanza jsonb, p_emittente_soggetto_ruolo_id bigint)
IS 'Fa di un soggetto un cliente in una sola istruzione: il ruolo CL (script.fn_get_or_create_soggetto_ruolo), il billing account (nuovo per p_utility_id da anagrafiche.fn_crea_billing_account, coi campi p_billing_account, l''istanza p_istanza_utility_id o una fittizia coi campi p_istanza, il collegamento a p_emittente_soggetto_ruolo_id; oppure quello esistente p_billing_account_id, con l''istanza letta dal billing account se non indicata), la riga di anagrafiche.clienti, il contatto del ruolo (anagrafiche.fn_crea_contatto, se p_contatto non e'' NULL) e gli indirizzi. Se il ruolo non ha altri conti, un indirizzo di un tipo che non ha ancora si scrive sul ruolo (anagrafiche.fn_crea_indirizzi_ruolo, con la copia degli obbligatori). Se il soggetto è già cliente gli indirizzi del ruolo, comuni a tutte le aziende, non si toccano: l''indirizzo si scrive sulla fornitura del cliente che nasce (anagrafiche.fn_crea_indirizzo_ruolo con istanza_utility_id); con la chiave tutte_le_forniture a true nell''elemento, su ogni fornitura del soggetto con la stessa azienda che non sia in uno stato chiuso (anagrafiche.fn_stati_cliente_chiusi), sostituendo quello che la fornitura avesse di suo. Uguale a quello che la fornitura userebbe non si scrive, salvo che sia del ruolo e il ruolo abbia conti con un''altra azienda. Senza tutte_le_forniture, su un''istanza esistente che ha già un altro indirizzo di quel tipo, o su cui vive un altro cliente non chiuso che cambierebbe indirizzo (quello dell''istanza vale per ogni sua utility): E_INDIRIZZO_RUOLO_TIPO_GIA_PRESENTE. p_campi: termine_pagamento_id, modalita_pagamento_id, servizio_da_fatturare, garanzia_tipo, garanzia_importo, stato_cliente_id, data_attivazione, data_sospensione, data_chiusura; le assenti e le null al DEFAULT; una chiave estranea: E_CAMPO_NON_AMMESSO. Senza stato il cliente nasce AT, con la data operativa come attivazione; con uno stato indicato le date sono di chi chiama e le pretende anagrafiche.trgfn_clienti_guard_stato_date. La riga si rilegge a istruzione finita per billing_account_id (sotto la RLS). Un billing account esistente insieme ai campi di un billing account o di un''istanza nuovi o a un''azienda, oppure ne'' billing account ne'' utility: E_SCRIPT_CHIAMATA_NON_VALIDA. Il resto lo dicono guard e vincoli (FK composte della fornitura, uq_clienti_billing_account, amministratore globale sul billing account); una utility che richiede il PDP, senza PDP, la rifiuta anagrafiche.trgfn_clienti_sync_utility_from_ba (E_PDP_OBBLIGATORIO). Non controlla il permesso: lo fa il backend. SECURITY INVOKER. Ritorna (cliente_id, billing_account_id, istanza_utility_id, soggetto_ruolo_id).';
```

</div>

---
{% include-markdown "signature-core.md" %}
