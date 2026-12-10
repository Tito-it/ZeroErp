{% include-markdown "it/dbzero/script/manual/fn_check_disponibilita_uscita.md" %}
# ⚙️ Funzione `fn_check_disponibilita_uscita`

```sql
CREATE FUNCTION fn_check_disponibilita_uscita(p_magazzino_id bigint, p_articolo_id uuid, p_qta_uscita numeric, p_sorgente_tipo_id bigint, p_sorgente_riga bigint, p_sorgente_uid uuid, p_lotto_id bigint, p_asset_id bigint, p_ignora_blocchi boolean, p_sorgente_id bigint, p_sorgente_dettaglio bigint, p_ubicazione_id bigint, p_beneficiario_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_disponibilita_uscita(p_magazzino_id bigint, p_articolo_id uuid, p_qta_uscita numeric, p_sorgente_tipo_id bigint DEFAULT NULL::bigint, p_sorgente_riga bigint DEFAULT NULL::bigint, p_sorgente_uid uuid DEFAULT NULL::uuid, p_lotto_id bigint DEFAULT NULL::bigint, p_asset_id bigint DEFAULT NULL::bigint, p_ignora_blocchi boolean DEFAULT false, p_sorgente_id bigint DEFAULT NULL::bigint, p_sorgente_dettaglio bigint DEFAULT NULL::bigint, p_ubicazione_id bigint DEFAULT NULL::bigint, p_beneficiario_soggetto_ruolo_id bigint DEFAULT NULL::bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: elencare i motivi che impediscono un'USCITA di p_qta_uscita
--   (positiva, in UoM base) dell'articolo dal magazzino. Funzione PURA
--   (fn_check_*): non scrive, non solleva (tranne il guard di parametro).
--   Consumatori: magazzino.fn_scrivi_movimento (dentro il lock, solleva il
--   primo motivo con fn_raise_primo_motivo_se_presente) e la UI come
--   operatore (spegne il pulsante col motivo). Una sede sola: il numero che
--   l'operatore vede e' quello con cui la primitiva rifiuta.
-- Ritorna: [] se ammessa; altrimenti array ORDINATO di
--   {codice, reason, reason_key, dettaglio, valori}.
-- Regole (D-L2-d):
--   1) FISICO nella posizione dichiarata: la somma del registro su TUTTE le
--      dimensioni passate insieme (seriale, lotto, ubicazione); nessuna
--      dimensione -> vw_giacenza; deve valere >= richiesta, o
--      E_MAG_GIACENZA_INSUFFICIENTE;
--   2) BLOCCHI alla grana dell'articolo: giacenza(articolo, magazzino) +
--      somma FIRMATA degli attesi APERTA in USCITA (qta < 0) ALTRUI
--      deve valere >= richiesta, o E_MAG_MERCE_BLOCCATA — salvo
--      p_ignora_blocchi (is_rettifica: il fatto vince sulla promessa).
--   «Propria»: stesso tipo e stesso documento, e ogni livello che l'attesa
--   valorizza (riga, dettaglio) uguale a quello di chi chiede: confronto per
--   PREFISSO (un'attesa del documento intero e' propria di ogni sua riga).
--   Un blocco MANUALE (senza sorgente) e' proprio se il suo beneficiario e'
--   quello di chi chiede; uno con la sola nota non e' di nessuno e ferma
--   tutti. Un atteso in entrata (in arrivo) non e' un blocco.
-- Perimetro: INVOKER sotto RLS — chi non vede il magazzino legge zero.
-- I numeri nei `valori` passano da trim_scale(): «11», non «11.000000» — la
-- frase la legge una persona; nel `dettaglio` restano numeric pieni.
DECLARE
    v_motivi         jsonb := '[]'::jsonb;
    v_articolo       catalogo.articoli.codice%TYPE;
    v_magazzino      magazzino.magazzini.codice%TYPE;
    v_posizione      text;
    v_grana          text;
    v_fisico         magazzino.movimenti.qta%TYPE;
    v_giacenza       magazzino.movimenti.qta%TYPE;
    v_bloccata       magazzino.movimenti_attesi.qta%TYPE;
    v_disponibile    magazzino.movimenti.qta%TYPE;
    v_n_blocchi      bigint;
BEGIN
    -- Guard di parametro: solo forme che nessuna interfaccia produce.
    IF p_magazzino_id IS NULL OR p_magazzino_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_check_disponibilita_uscita',
            'E_MAG_CHIAMATA_NON_VALIDA',
            jsonb_build_object('detail', 'magazzino obbligatorio e maggiore di zero',
                               'p_magazzino_id', p_magazzino_id),
            NULL::uuid,
            'script.fn_check_disponibilita_uscita',
            'p_magazzino_id (obbligatorio, maggiore di zero)');
    END IF;
    IF p_articolo_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_check_disponibilita_uscita',
            'E_MAG_CHIAMATA_NON_VALIDA',
            jsonb_build_object('detail', 'articolo obbligatorio'),
            NULL::uuid,
            'script.fn_check_disponibilita_uscita',
            'p_articolo_id (obbligatorio)');
    END IF;
    IF p_qta_uscita IS NULL OR p_qta_uscita <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_check_disponibilita_uscita',
            'E_MAG_CHIAMATA_NON_VALIDA',
            jsonb_build_object('detail', 'la quantita'' in uscita e'' positiva',
                               'p_qta_uscita', p_qta_uscita),
            NULL::uuid,
            'script.fn_check_disponibilita_uscita',
            'p_qta_uscita (obbligatoria, maggiore di zero: il «quanto» che vorrebbe uscire)');
    END IF;
    IF (p_lotto_id IS NOT NULL AND p_lotto_id <= 0)
       OR (p_asset_id IS NOT NULL AND p_asset_id <= 0)
       OR (p_ubicazione_id IS NOT NULL AND p_ubicazione_id <= 0)
       OR (p_beneficiario_soggetto_ruolo_id IS NOT NULL AND p_beneficiario_soggetto_ruolo_id <= 0)
       OR (p_sorgente_tipo_id IS NOT NULL AND p_sorgente_tipo_id <= 0)
       OR (p_sorgente_id IS NOT NULL AND p_sorgente_id <= 0)
       OR (p_sorgente_riga IS NOT NULL AND p_sorgente_riga <= 0)
       OR (p_sorgente_dettaglio IS NOT NULL AND p_sorgente_dettaglio <= 0) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_check_disponibilita_uscita',
            'E_MAG_CHIAMATA_NON_VALIDA',
            jsonb_build_object('detail', 'un identificativo passato vale zero o meno',
                               'p_lotto_id', p_lotto_id, 'p_asset_id', p_asset_id,
                               'p_ubicazione_id', p_ubicazione_id,
                               'p_beneficiario_soggetto_ruolo_id', p_beneficiario_soggetto_ruolo_id,
                               'p_sorgente_tipo_id', p_sorgente_tipo_id,
                               'p_sorgente_id', p_sorgente_id,
                               'p_sorgente_riga', p_sorgente_riga,
                               'p_sorgente_dettaglio', p_sorgente_dettaglio),
            NULL::uuid,
            'script.fn_check_disponibilita_uscita',
            'p_lotto_id / p_asset_id / p_ubicazione_id / p_beneficiario_soggetto_ruolo_id / p_sorgente_tipo_id / p_sorgente_id / p_sorgente_riga / p_sorgente_dettaglio (se passati, maggiori di zero)');
    END IF;
    IF (p_sorgente_tipo_id IS NULL
        AND num_nonnulls(p_sorgente_id, p_sorgente_uid, p_sorgente_riga, p_sorgente_dettaglio) > 0)
       OR (p_sorgente_tipo_id IS NOT NULL AND num_nonnulls(p_sorgente_id, p_sorgente_uid) <> 1)
       OR (p_sorgente_dettaglio IS NOT NULL AND p_sorgente_riga IS NULL) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_check_disponibilita_uscita',
            'E_MAG_CHIAMATA_NON_VALIDA',
            jsonb_build_object('detail', 'sorgente: con il tipo una sola chiave di documento, senza il tipo niente; il dettaglio con la sua riga',
                               'p_sorgente_tipo_id', p_sorgente_tipo_id,
                               'p_sorgente_id', p_sorgente_id,
                               'p_sorgente_uid', p_sorgente_uid,
                               'p_sorgente_riga', p_sorgente_riga,
                               'p_sorgente_dettaglio', p_sorgente_dettaglio),
            NULL::uuid,
            'script.fn_check_disponibilita_uscita',
            'p_sorgente_id / p_sorgente_uid (una sola con p_sorgente_tipo_id, nessuna senza; p_sorgente_dettaglio solo con p_sorgente_riga)');
    END IF;

    -- I codici per la frase (non per decidere): sotto RLS un magazzino fuori
    -- perimetro non si vede, e la frase porta l'id al suo posto.
    SELECT a.codice INTO v_articolo FROM catalogo.articoli a WHERE a.id = p_articolo_id;
    SELECT m.codice INTO v_magazzino FROM magazzino.magazzini m WHERE m.id = p_magazzino_id;
    v_articolo  := COALESCE(v_articolo,  p_articolo_id::text);
    v_magazzino := COALESCE(v_magazzino, p_magazzino_id::text);

    -- ============================================================
    -- MOTIVO 1 — il FISICO nella posizione dichiarata.
    -- ============================================================
    IF num_nonnulls(p_asset_id, p_lotto_id, p_ubicazione_id) > 0 THEN
        v_grana := CASE WHEN p_asset_id IS NOT NULL THEN 'ASSET'
                        WHEN p_lotto_id IS NOT NULL THEN 'LOTTO'
                        ELSE 'UBICAZIONE' END;
        SELECT COALESCE(sum(m.qta), 0) INTO v_fisico
          FROM magazzino.movimenti m
         WHERE m.magazzino_id = p_magazzino_id
           AND m.articolo_id  = p_articolo_id
           AND (p_asset_id      IS NULL OR m.asset_id      = p_asset_id)
           AND (p_lotto_id      IS NULL OR m.lotto_id      = p_lotto_id)
           AND (p_ubicazione_id IS NULL OR m.ubicazione_id = p_ubicazione_id);
    ELSE
        v_grana := 'ARTICOLO';
        SELECT COALESCE(g.qta, 0) INTO v_fisico
          FROM magazzino.vw_giacenza g
         WHERE g.magazzino_id = p_magazzino_id
           AND g.articolo_id  = p_articolo_id;
        v_fisico := COALESCE(v_fisico, 0);   -- SELECT INTO a zero righe azzera
    END IF;

    IF v_fisico < p_qta_uscita THEN
        -- La frase dice DOVE manca: «MAG (ubicazione X, lotto Y)». L'articolo
        -- puo' esserci, altrove nello stesso magazzino.
        v_posizione := concat_ws(', ',
            'ubicazione ' || COALESCE((SELECT u.codice FROM magazzino.ubicazioni u WHERE u.id = p_ubicazione_id),
                                      p_ubicazione_id::text),
            'lotto '      || COALESCE((SELECT l.codice FROM magazzino.lotti l WHERE l.id = p_lotto_id),
                                      p_lotto_id::text),
            'seriale '    || COALESCE((SELECT s.seriale FROM magazzino.assets s WHERE s.id = p_asset_id),
                                      p_asset_id::text));
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_MAG_GIACENZA_INSUFFICIENTE',
            'reason',     'GIACENZA_INSUFFICIENTE',
            'reason_key', 'magazzino.disponibilita.blocco.giacenza_insufficiente',
            'dettaglio',  jsonb_build_object('grana', v_grana,
                                             'fisico', v_fisico,
                                             'richiesta', p_qta_uscita,
                                             'lotto_id', p_lotto_id,
                                             'asset_id', p_asset_id,
                                             'ubicazione_id', p_ubicazione_id),
            -- «Giacenza insufficiente per l'articolo %s nel magazzino %s:
            --  disponibili %s, richiesti %s.»
            'valori',     jsonb_build_array(v_articolo,
                                            v_magazzino || COALESCE(' (' || NULLIF(v_posizione, '') || ')', ''),
                                            trim_scale(v_fisico)::text,
                                            trim_scale(p_qta_uscita)::text));
    END IF;

    -- ============================================================
    -- MOTIVO 2 — i BLOCCHI alla grana dell'articolo.
    -- ============================================================
    IF NOT COALESCE(p_ignora_blocchi, false) THEN
        SELECT COALESCE(g.qta, 0) INTO v_giacenza
          FROM magazzino.vw_giacenza g
         WHERE g.magazzino_id = p_magazzino_id
           AND g.articolo_id  = p_articolo_id;
        v_giacenza := COALESCE(v_giacenza, 0);

        -- Gli attesi APERTA in USCITA (qta < 0), firmati, altrui. Propria =
        -- stesso tipo e documento, e i livelli dell'attesa per prefisso; un
        -- blocco manuale e' proprio se e' del beneficiario di chi chiede.
        SELECT COALESCE(sum(a.qta), 0), count(*)
          INTO v_bloccata, v_n_blocchi
          FROM magazzino.movimenti_attesi a
         WHERE a.magazzino_id = p_magazzino_id
           AND a.articolo_id  = p_articolo_id
           AND a.stato        = 'APERTA'
           AND a.qta          < 0
           AND NOT (    p_sorgente_tipo_id IS NOT NULL
                    AND a.sorgente_tipo_id = p_sorgente_tipo_id
                    AND a.sorgente_id  IS NOT DISTINCT FROM p_sorgente_id
                    AND a.sorgente_uid IS NOT DISTINCT FROM p_sorgente_uid
                    AND (a.sorgente_riga      IS NULL OR a.sorgente_riga      IS NOT DISTINCT FROM p_sorgente_riga)
                    AND (a.sorgente_dettaglio IS NULL OR a.sorgente_dettaglio IS NOT DISTINCT FROM p_sorgente_dettaglio))
           -- ⚠️ Riga, dettaglio o beneficiario che mancano da una parte lasciano l'attesa
           -- ALTRUI: un confronto «=» nudo darebbe NULL, e l'attesa sparirebbe dalla somma.
           AND NOT (    p_beneficiario_soggetto_ruolo_id IS NOT NULL
                    AND a.sorgente_tipo_id IS NULL
                    AND a.soggetto_ruolo_id IS NOT DISTINCT FROM p_beneficiario_soggetto_ruolo_id);

        v_disponibile := v_giacenza + v_bloccata;   -- in COLONNE: la somma, mai «meno»

        IF v_disponibile < p_qta_uscita THEN
            v_motivi := v_motivi || jsonb_build_object(
                'codice',     'E_MAG_MERCE_BLOCCATA',
                'reason',     'MERCE_BLOCCATA_PER_ALTRI',
                'reason_key', 'magazzino.disponibilita.blocco.merce_bloccata',
                'dettaglio',  jsonb_build_object('giacenza', v_giacenza,
                                                 'bloccata', v_bloccata,
                                                 'disponibile', v_disponibile,
                                                 'n_blocchi', v_n_blocchi,
                                                 'richiesta', p_qta_uscita),
                -- «L'articolo %s nel magazzino %s ha %s pezzi disponibili
                --  (%s bloccati per altri): richiesti %s.»
                'valori',     jsonb_build_array(v_articolo, v_magazzino,
                                                trim_scale(v_disponibile)::text,
                                                trim_scale(-v_bloccata)::text,
                                                trim_scale(p_qta_uscita)::text));
        END IF;
    END IF;

    RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_disponibilita_uscita(p_magazzino_id bigint, p_articolo_id uuid, p_qta_uscita numeric, p_sorgente_tipo_id bigint, p_sorgente_riga bigint, p_sorgente_uid uuid, p_lotto_id bigint, p_asset_id bigint, p_ignora_blocchi boolean, p_sorgente_id bigint, p_sorgente_dettaglio bigint, p_ubicazione_id bigint, p_beneficiario_soggetto_ruolo_id bigint)
IS 'I motivi che impediscono un''USCITA di p_qta_uscita (positiva, in unita'' di misura base) dell''articolo dal magazzino: il controllo che l''interfaccia e la primitiva del registro CONDIVIDONO. PURA, STABLE, INVOKER. Ritorna [] se l''uscita e'' ammessa, altrimenti un array ORDINATO di {codice, reason, reason_key, dettaglio, valori}. 1) E_MAG_GIACENZA_INSUFFICIENTE: il fisico nella posizione dichiarata e'' minore della richiesta. La posizione e'' fatta di tutte le dimensioni passate INSIEME (seriale, lotto, ubicazione); senza nessuna, e'' la giacenza dell''articolo. La frase nomina la posizione, e dettaglio.grana dice la piu'' fine: ASSET, LOTTO, UBICAZIONE o ARTICOLO. 2) E_MAG_MERCE_BLOCCATA: la giacenza dell''articolo nel magazzino, tolti i blocchi aperti ALTRUI, e'' minore della richiesta; p_ignora_blocchi salta questo motivo e mai il primo. Un blocco manuale (senza documento) e'' PROPRIO quando il suo beneficiario e'' p_beneficiario_soggetto_ruolo_id; con la sola nota non e'' di nessuno e ferma tutti. Un''attesa con documento e'' propria se tipo e documento coincidono e ogni livello che l''attesa valorizza (riga, dettaglio) coincide. Un atteso in entrata non e'' un blocco. Chi ammette la giacenza negativa non la chiama. Da un chiamante sotto RLS legge il magazzino se lo vede, altrimenti zero. Parametri fuori forma: E_MAG_CHIAMATA_NON_VALIDA.';
```

</div>

---
{% include-markdown "signature-core.md" %}
