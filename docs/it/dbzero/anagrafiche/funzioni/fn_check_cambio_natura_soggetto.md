{% include-markdown "it/dbzero/anagrafiche/manual/fn_check_cambio_natura_soggetto.md" %}
# ⚙️ Funzione `fn_check_cambio_natura_soggetto`

```sql
CREATE FUNCTION fn_check_cambio_natura_soggetto(p_soggetto_id uuid, p_tipo_soggetto_dettaglio_id bigint, p_partita_iva text, p_cliente_pa character, p_split_payment character)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_check_cambio_natura_soggetto(p_soggetto_id uuid, p_tipo_soggetto_dettaglio_id bigint, p_partita_iva text, p_cliente_pa character, p_split_payment character)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_motivi       jsonb := '[]'::jsonb;
    v_vecchia_id   anagrafiche.soggetti.tipo_soggetto_dettaglio_id%TYPE;
    v_vecchia      record;
    v_nuova        record;
    v_nuova_nome   config.tipi_soggetto_dettaglio.descrizione%TYPE;
    v_vecchia_nome config.tipi_soggetto_dettaglio.descrizione%TYPE;
    v_doc          config.sorgenti.codice_interno%TYPE;
    v_doc_nome     config.sorgenti.etichetta%TYPE;
    v_tit_tipo     config.tipi_titolo_iva.descrizione%TYPE;
    v_tit_visibili integer;  -- conteggi: nessuna colonna di cui siano il riflesso
    v_tit_tutti    integer;
    v_ind_n        integer;
    v_ind_tipo     config.tipi_indirizzi.descrizione%TYPE;
    v_indr         record;
    v_motivo       jsonb;                  -- un motivo: nessuna colonna
    v_fuori        jsonb := '[]'::jsonb;   -- i motivi sui dati che chi agisce non vede
    v_dettaglio    jsonb;
    v_ruoli_n      integer;  -- conteggio: nessuna colonna di cui sia il riflesso
    v_ruoli_nome   config.tipi_ruoli.descrizione%TYPE;
    v_ruoli_fuori_n    integer;            -- come sopra, i ruoli che chi agisce non vede
    v_ruoli_fuori_nome config.tipi_ruoli.descrizione%TYPE;
    v_doc_visibile     boolean;            -- l'esito di un confronto: nessuna colonna
BEGIN
    IF p_soggetto_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'anagrafiche.fn_check_cambio_natura_soggetto', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_soggetto_id', 'valore', NULL),
            NULL::uuid,
            'il soggetto e'' obbligatorio');
    END IF;

    SELECT s.tipo_soggetto_dettaglio_id
      INTO v_vecchia_id
      FROM anagrafiche.soggetti s
     WHERE s.id = p_soggetto_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'anagrafiche.fn_check_cambio_natura_soggetto', 'E_SOGGETTO_NOT_FOUND',
            jsonb_build_object('soggetto_id', p_soggetto_id),
            NULL::uuid,
            p_soggetto_id::text);
    END IF;

    -- Nessun cambio, nessun motivo.
    IF v_vecchia_id IS NOT DISTINCT FROM p_tipo_soggetto_dettaglio_id THEN
        RETURN v_motivi;
    END IF;

    v_dettaglio := jsonb_build_object(
        'campo',                      'tipo_soggetto_dettaglio_id',
        'soggetto_id',                p_soggetto_id,
        'tipo_soggetto_dettaglio_id', p_tipo_soggetto_dettaglio_id);

    -- ---- 0. Natura nuova NULL: una natura scritta non si svuota --
    --   D-T5-1 a (Tid, 2026-11-23, brief-db-revisione-anagrafiche §20):
    --   qui la natura vecchia c'e' sempre (il cambio e' DISTINCT), e il
    --   passaggio X -> NULL -> Y saltava la macro-tipologia, i documenti
    --   e la matrice natura <-> ruolo (S38). Vale per tutti, anche per il
    --   SUPER_ADMIN. Torna da solo, come la macro-tipologia: gli altri
    --   motivi parlano di una natura nuova che qui non c'e'. Un soggetto
    --   senza natura la riceve una volta, come prima.
    IF p_tipo_soggetto_dettaglio_id IS NULL THEN
        SELECT COALESCE(tsd.descrizione, tsd.codice_interno)
          INTO v_vecchia_nome
          FROM config.tipi_soggetto_dettaglio tsd
         WHERE tsd.id = v_vecchia_id;
        RETURN v_motivi || jsonb_build_object(
            'codice',     'E_CAMBIO_NATURA_VERSO_NESSUNA',
            'reason',     'VERSO_NESSUNA',
            'reason_key', 'anagrafiche.soggetti.cambio_natura_blocco.verso_nessuna',
            'dettaglio',  v_dettaglio,
            'valori',     jsonb_build_array(v_vecchia_nome));
    END IF;

    SELECT tsd.tipo_soggetto_id, tsd.formato_piva, tsd.dati_societari_policy,
           COALESCE(tsd.descrizione, tsd.codice_interno) AS nome
      INTO v_nuova
      FROM config.tipi_soggetto_dettaglio tsd
     WHERE tsd.id = p_tipo_soggetto_dettaglio_id;

    IF NOT FOUND THEN
        RETURN v_motivi;   -- natura inesistente: parla la FK
    END IF;
    v_nuova_nome := v_nuova.nome;

    IF v_vecchia_id IS NOT NULL THEN
        SELECT tsd.tipo_soggetto_id, tsd.formato_piva,
               COALESCE(tsd.descrizione, tsd.codice_interno) AS nome
          INTO v_vecchia
          FROM config.tipi_soggetto_dettaglio tsd
         WHERE tsd.id = v_vecchia_id;
        v_vecchia_nome := v_vecchia.nome;

        -- ---- 1. un'altra macro-tipologia: torna da solo ----------
        IF v_vecchia.tipo_soggetto_id IS DISTINCT FROM v_nuova.tipo_soggetto_id THEN
            RETURN v_motivi || jsonb_build_object(
                'codice',     'E_CAMBIO_NATURA_ALTRA_MACRO_TIPOLOGIA',
                'reason',     'ALTRA_MACRO_TIPOLOGIA',
                'reason_key', 'anagrafiche.soggetti.cambio_natura_blocco.altra_macro_tipologia',
                'dettaglio',  v_dettaglio,
                'valori',     jsonb_build_array(v_vecchia_nome, v_nuova_nome));
        END IF;

        -- ---- 2. l'identita' fiscale cambia, con documenti ---------
        IF (v_vecchia.formato_piva = 'NON_APPLICABILE')
           IS DISTINCT FROM (v_nuova.formato_piva = 'NON_APPLICABILE') THEN
            -- Il primo documento che chi agisce vede parla qui; se il
            --   soggetto compare solo in documenti che non vede, il
            --   motivo va in coda (11).
            v_doc          := anagrafiche.fn_soggetto_primo_documento_visibile(p_soggetto_id);
            v_doc_visibile := v_doc IS NOT NULL;
            IF NOT v_doc_visibile THEN
                v_doc := anagrafiche.fn_soggetto_primo_documento(p_soggetto_id);
            END IF;
            IF v_doc IS NOT NULL THEN
                SELECT s.etichetta INTO v_doc_nome
                  FROM config.sorgenti s WHERE s.codice_interno = v_doc;
                v_motivo := jsonb_build_object(
                    'codice',     'E_CAMBIO_NATURA_CON_DOCUMENTI',
                    'reason',     'CON_DOCUMENTI',
                    'reason_key', 'anagrafiche.soggetti.cambio_natura_blocco.con_documenti',
                    'dettaglio',  v_dettaglio || jsonb_build_object('sorgente', v_doc),
                    'valori',     jsonb_build_array(v_nuova_nome, COALESCE(v_doc_nome, v_doc)));
                IF v_doc_visibile THEN
                    v_motivi := v_motivi || v_motivo;
                ELSE
                    v_fuori := v_fuori || script.fn_motivo_fuori_perimetro(v_motivo);
                END IF;
            END IF;
        END IF;
    END IF;

    -- ---- 3. P.IVA su una natura che non ne ha -------------------
    IF v_nuova.formato_piva = 'NON_APPLICABILE'
       AND NULLIF(btrim(p_partita_iva), '') IS NOT NULL THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_CAMBIO_NATURA_PIVA_NON_APPLICABILE',
            'reason',     'PIVA_NON_APPLICABILE',
            'reason_key', 'anagrafiche.soggetti.cambio_natura_blocco.piva_non_applicabile',
            'dettaglio',  v_dettaglio || jsonb_build_object('campo', 'partita_iva'),
            'valori',     jsonb_build_array(v_nuova_nome));
    END IF;

    -- ---- 4. i flag del regime PA, uno per volta ---------------
    IF anagrafiche.fn_regime_pa_campo_non_ammesso(
           p_tipo_soggetto_dettaglio_id, p_cliente_pa, 'N') = 'cliente_pa' THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_CLIENTE_PA_NON_AMMESSO',
            'reason',     'CLIENTE_PA',
            'reason_key', 'anagrafiche.soggetti.cambio_natura_blocco.cliente_pa',
            'dettaglio',  v_dettaglio || jsonb_build_object('campo', 'cliente_pa'),
            'valori',     jsonb_build_array(v_nuova_nome));
    END IF;
    IF anagrafiche.fn_regime_pa_campo_non_ammesso(
           p_tipo_soggetto_dettaglio_id, 'N', p_split_payment) = 'split_payment' THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_SPLIT_PAYMENT_NON_AMMESSO',
            'reason',     'SPLIT_PAYMENT',
            'reason_key', 'anagrafiche.soggetti.cambio_natura_blocco.split_payment',
            'dettaglio',  v_dettaglio || jsonb_build_object('campo', 'split_payment'),
            'valori',     jsonb_build_array(v_nuova_nome));
    END IF;

    -- ---- 5. i titoli IVA: quelli visibili qui, gli altri in coda (11)
    SELECT count(*)::integer,
           (array_agg(tt.descrizione ORDER BY t.ordine, t.tipo_titolo_iva_id, t.titolo_iva_id))[1]
      INTO v_tit_visibili, v_tit_tipo
      FROM anagrafiche.fn_titoli_iva_non_ammessi(p_soggetto_id, p_tipo_soggetto_dettaglio_id) t
      JOIN config.tipi_titolo_iva tt ON tt.id = t.tipo_titolo_iva_id;
    v_tit_tutti := anagrafiche.fn_titoli_iva_non_ammessi_conta(
                       p_soggetto_id, p_tipo_soggetto_dettaglio_id);

    IF v_tit_visibili > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_TIPO_SOGGETTO_CON_TITOLI_IVA_NON_AMMESSI',
            'reason',     'TITOLI_IVA',
            'reason_key', 'anagrafiche.soggetti.cambio_natura_blocco.titoli_iva',
            'dettaglio',  v_dettaglio || jsonb_build_object('titoli', v_tit_visibili),
            'valori',     jsonb_build_array(v_nuova_nome, v_tit_tipo));
    END IF;
    IF v_tit_tutti > v_tit_visibili THEN
        v_fuori := v_fuori || script.fn_motivo_fuori_perimetro(jsonb_build_object(
            'codice',     'E_CAMBIO_NATURA_TITOLI_ALTRI_EMITTENTI',
            'reason',     'TITOLI_IVA_ALTRI_EMITTENTI',
            'reason_key', 'anagrafiche.soggetti.cambio_natura_blocco.titoli_iva_altri_emittenti',
            'dettaglio',  v_dettaglio || jsonb_build_object('titoli', v_tit_tutti - v_tit_visibili),
            'valori',     jsonb_build_array(v_nuova_nome, (v_tit_tutti - v_tit_visibili)::text)));
    END IF;

    -- ---- 7. i dati societari su una natura che non ne ha -------
    IF v_nuova.dati_societari_policy = 'NONE'
       AND EXISTS (SELECT 1 FROM anagrafiche.dati_societari d
                    WHERE d.soggetto_id = p_soggetto_id) THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_CAMBIO_NATURA_CON_DATI_SOCIETARI',
            'reason',     'DATI_SOCIETARI',
            'reason_key', 'anagrafiche.soggetti.cambio_natura_blocco.dati_societari',
            'dettaglio',  v_dettaglio,
            'valori',     jsonb_build_array(v_nuova_nome));
    END IF;

    -- ---- 8. gli indirizzi di un tipo che la natura non ammette -
    SELECT count(*)::integer,
           (array_agg(ti.descrizione ORDER BY ti.id, i.id))[1]
      INTO v_ind_n, v_ind_tipo
      FROM anagrafiche.indirizzi_soggetti i
      JOIN config.tipi_indirizzi ti ON ti.id = i.tipo_indirizzo_id
     WHERE i.soggetto_id = p_soggetto_id
       AND NOT anagrafiche.fn_tipo_indirizzo_ammesso_per_natura(
                   p_tipo_soggetto_dettaglio_id, i.tipo_indirizzo_id,
                   script.fn_data_operativa());

    IF v_ind_n > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_CAMBIO_NATURA_INDIRIZZI_NON_AMMESSI',
            'reason',     'INDIRIZZI',
            'reason_key', 'anagrafiche.soggetti.cambio_natura_blocco.indirizzi',
            'dettaglio',  v_dettaglio || jsonb_build_object('indirizzi', v_ind_n),
            'valori',     jsonb_build_array(v_nuova_nome, v_ind_tipo, v_ind_n::text));
    END IF;

    -- ---- 9. gli indirizzi dei ruoli, di un tipo che la natura non ammette
    --   La regola e' quella del guard degli indirizzi del ruolo
    --   (trgfn_indirizzi_guard_tipo_ruolo_tipi_indirizzo): il ruolo
    --   non porta un tipo che la natura del soggetto vieta. Il primo
    --   per tipo e per riga nomina il tipo e il suo ruolo.
    --   Li conta una SECURITY DEFINER, in ogni azienda, divisi fra i ruoli
    --   che chi agisce vede (il motivo sta qui) e gli altri (in coda, 11).
    FOR v_indr IN
        SELECT c.visibile, c.quanti, c.tipo, c.ruolo
          FROM anagrafiche.fn_indirizzi_ruoli_non_ammessi_conta(
                   p_soggetto_id, p_tipo_soggetto_dettaglio_id) c
    LOOP
        v_motivo := jsonb_build_object(
            'codice',     'E_CAMBIO_NATURA_INDIRIZZI_RUOLO_NON_AMMESSI',
            'reason',     'INDIRIZZI_RUOLO',
            'reason_key', 'anagrafiche.soggetti.cambio_natura_blocco.indirizzi_ruolo',
            'dettaglio',  v_dettaglio || jsonb_build_object(
                              'indirizzi', v_indr.quanti, 'ruolo', v_indr.ruolo),
            'valori',     jsonb_build_array(v_nuova_nome, v_indr.tipo,
                                            v_indr.ruolo, v_indr.quanti::text));
        IF v_indr.visibile THEN
            v_motivi := v_motivi || v_motivo;
        ELSE
            v_fuori := v_fuori || script.fn_motivo_fuori_perimetro(v_motivo);
        END IF;
    END LOOP;

    -- ---- 10. i ruoli del soggetto che la natura nuova non ammette
    --   La regola e' quella del guard della nascita del ruolo
    --   (anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa), con la
    --   stessa funzione: la matrice delle macro-tipologie e il privato
    --   (config.tipi_ruoli.privato_ammesso). Un'altra macro-tipologia e'
    --   gia' tornata al motivo 1: qui morde il cambio dentro la stessa
    --   macro-tipologia (la ditta individuale reseller che diventa
    --   privato). Contano tutti i ruoli del soggetto, accesi o spenti:
    --   un ruolo spento e' ancora suo. soggetti_ruoli non ha policy.
    --   Il ruolo cliente di un'azienda che chi agisce non vede va in coda (11).
    SELECT count(*) FILTER (WHERE x.visibile)::integer,
           (array_agg(x.nome ORDER BY x.tipo_id) FILTER (WHERE x.visibile))[1],
           count(*) FILTER (WHERE NOT x.visibile)::integer,
           (array_agg(x.nome ORDER BY x.tipo_id) FILTER (WHERE NOT x.visibile))[1]
      INTO v_ruoli_n, v_ruoli_nome, v_ruoli_fuori_n, v_ruoli_fuori_nome
      FROM (SELECT tr.id AS tipo_id, COALESCE(tr.descrizione, tr.codice_interno) AS nome,
                   script.fn_ruolo_visibile_a_chi_agisce(sr.id) AS visibile
              FROM anagrafiche.soggetti_ruoli sr
              JOIN config.tipi_ruoli tr ON tr.id = sr.tipo_ruolo_id
             WHERE sr.soggetto_id = p_soggetto_id
               AND NOT EXISTS (
                       SELECT 1
                         FROM anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo(
                                  sr.tipo_ruolo_id, script.fn_data_operativa()) n
                        WHERE n.tipo_soggetto_dettaglio_id = p_tipo_soggetto_dettaglio_id
                          AND n.ammessa)) x;

    IF v_ruoli_n > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_CAMBIO_NATURA_RUOLI_NON_AMMESSI',
            'reason',     'RUOLI',
            'reason_key', 'anagrafiche.soggetti.cambio_natura_blocco.ruoli',
            'dettaglio',  v_dettaglio || jsonb_build_object(
                              'ruoli', v_ruoli_n, 'ruolo', v_ruoli_nome),
            'valori',     jsonb_build_array(v_nuova_nome, v_ruoli_nome));
    END IF;
    IF v_ruoli_fuori_n > 0 THEN
        v_fuori := v_fuori || script.fn_motivo_fuori_perimetro(jsonb_build_object(
            'codice',     'E_CAMBIO_NATURA_RUOLI_NON_AMMESSI',
            'reason',     'RUOLI',
            'reason_key', 'anagrafiche.soggetti.cambio_natura_blocco.ruoli',
            'dettaglio',  v_dettaglio || jsonb_build_object(
                              'ruoli', v_ruoli_fuori_n, 'ruolo', v_ruoli_fuori_nome),
            'valori',     jsonb_build_array(v_nuova_nome, v_ruoli_fuori_nome)));
    END IF;

    -- ---- 11. i dati che la natura vieta e che chi agisce non vede
    --   In coda: se c'e' anche un motivo che chi agisce puo' togliere, parla
    --   quello. Ognuno e' gia' passato da script.fn_motivo_fuori_perimetro:
    --   completo o generico secondo chi agisce. Di generici ne resta uno.
    FOR v_motivo IN SELECT f.motivo FROM jsonb_array_elements(v_fuori) WITH ORDINALITY AS f(motivo, n) ORDER BY f.n
    LOOP
        IF NOT v_motivi @> jsonb_build_array(v_motivo) THEN
            v_motivi := v_motivi || v_motivo;
        END IF;
    END LOOP;

    RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_check_cambio_natura_soggetto(p_soggetto_id uuid, p_tipo_soggetto_dettaglio_id bigint, p_partita_iva text, p_cliente_pa character, p_split_payment character)
IS 'I motivi per cui il soggetto non puo'' passare alla natura di dettaglio data: check pura, array ordinato di {codice, reason, reason_key, dettaglio, valori}, [] se il cambio si puo'' fare o se la natura non cambia. Il cambio non pulisce niente: i motivi si tolgono a mano. In ordine: la natura tolta, cioe'' una natura scritta portata a nessuna (E_CAMBIO_NATURA_VERSO_NESSUNA, da solo, per tutti: una natura scritta non si svuota; un soggetto senza natura la riceve una volta); un''altra macro-tipologia (E_CAMBIO_NATURA_ALTRA_MACRO_TIPOLOGIA, da solo); l''identita'' fiscale che cambia (P.IVA che nasce o sparisce) con il soggetto in un documento, in qualunque ruolo (E_CAMBIO_NATURA_CON_DOCUMENTI, col tipo del primo documento che chi agisce vede, anagrafiche.fn_soggetto_primo_documento_visibile); la P.IVA proposta su una natura che non ne ha (E_CAMBIO_NATURA_PIVA_NON_APPLICABILE); cliente_pa e split_payment proposti a S e non ammessi (E_CLIENTE_PA_NON_AMMESSO, E_SPLIT_PAYMENT_NON_AMMESSO, anagrafiche.fn_regime_pa_campo_non_ammesso); titoli IVA vigenti non ammessi visibili a chi agisce (E_TIPO_SOGGETTO_CON_TITOLI_IVA_NON_AMMESSI); la riga di dati societari su una natura senza dati societari (E_CAMBIO_NATURA_CON_DATI_SOCIETARI); indirizzi del soggetto di un tipo non ammesso (E_CAMBIO_NATURA_INDIRIZZI_NON_AMMESSI, anagrafiche.fn_tipo_indirizzo_ammesso_per_natura); indirizzi dei ruoli che chi agisce vede, di un tipo non ammesso, con lo stesso predicato (E_CAMBIO_NATURA_INDIRIZZI_RUOLO_NON_AMMESSI, la regola del guard anagrafiche.trgfn_indirizzi_guard_tipo_ruolo_tipi_indirizzo; valori: natura, tipo e ruolo del primo, quanti); i ruoli del soggetto, accesi o spenti, che la natura nuova non ammette, con la regola del guard della nascita del ruolo, anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo: la ditta individuale reseller non diventa privato (E_CAMBIO_NATURA_RUOLI_NON_AMMESSI; valori: natura e primo ruolo; dettaglio: quanti); in coda, ciò che chi agisce non vede (il documento, i titoli IVA, gli indirizzi dei ruoli e il ruolo cliente di un''altra azienda), passato da script.fn_motivo_fuori_perimetro: il SUPER_ADMIN e un processo leggono il motivo completo, col suo codice (per i titoli E_CAMBIO_NATURA_TITOLI_ALTRI_EMITTENTI), gli altri un solo E_MODIFICA_RISERVATA_AMMINISTRATORE, senza quantità né tipi. P.IVA e flag sono i valori proposti; la natura vecchia e'' quella salvata. Forma giuridica, sesso e indirizzi obbligatori non sono motivi: li giudicano i guard dello stato finale. SECURITY INVOKER: i titoli visibili sono quelli della RLS di chi chiama; i ruoli si leggono tutti, anagrafiche.soggetti_ruoli non ha policy; documenti, titoli e indirizzi dei ruoli si cercano in ogni azienda (anagrafiche.fn_soggetto_primo_documento, anagrafiche.fn_titoli_iva_non_ammessi_conta, anagrafiche.fn_indirizzi_ruoli_non_ammessi_conta). Soggetto NULL: E_PARAMETRO_INVALIDO; inesistente: E_SOGGETTO_NOT_FOUND. La leggono anagrafiche.trgfn_soggetti_guard_cambio_natura e anagrafiche.fn_nature_proponibili_soggetto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
