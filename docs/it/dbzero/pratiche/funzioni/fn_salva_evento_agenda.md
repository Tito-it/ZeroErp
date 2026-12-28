{% include-markdown "it/dbzero/pratiche/manual/fn_salva_evento_agenda.md" %}
# ⚙️ Funzione `fn_salva_evento_agenda`

```sql
CREATE FUNCTION fn_salva_evento_agenda(p_titolo text, p_visibilita text, p_inizio timestamp with time zone, p_fine timestamp with time zone, p_giorno_dal date, p_giorno_al date, p_note text, p_ripeti_unita text, p_ripeti_ogni integer, p_ripeti_giorni integer[], p_ripeti_fino_al date, p_billing_account_id bigint, p_pratica_id bigint, p_evento_uid uuid)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_salva_evento_agenda(p_titolo text, p_visibilita text, p_inizio timestamp with time zone DEFAULT NULL::timestamp with time zone, p_fine timestamp with time zone DEFAULT NULL::timestamp with time zone, p_giorno_dal date DEFAULT NULL::date, p_giorno_al date DEFAULT NULL::date, p_note text DEFAULT NULL::text, p_ripeti_unita text DEFAULT NULL::text, p_ripeti_ogni integer DEFAULT NULL::integer, p_ripeti_giorni integer[] DEFAULT NULL::integer[], p_ripeti_fino_al date DEFAULT NULL::date, p_billing_account_id bigint DEFAULT NULL::bigint, p_pratica_id bigint DEFAULT NULL::bigint, p_evento_uid uuid DEFAULT NULL::uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi CONSTANT text := 'pratiche.fn_salva_evento_agenda';
    v_utente       pratiche.eventi_agenda.proprietario_auth_user_id%TYPE;
    v_ev           pratiche.eventi_agenda%ROWTYPE;
    v_emittente_sr_id pratiche.eventi_agenda.emittente_soggetto_ruolo_id%TYPE;
    v_uo_id        pratiche.eventi_agenda.unita_organizzativa_id%TYPE;
    v_fuso         pratiche.eventi_agenda.fuso%TYPE;
    v_primo        pratiche.eventi_agenda.giorno_dal%TYPE;
    v_ogni         pratiche.eventi_agenda.ripeti_ogni%TYPE;
    v_giorni       pratiche.eventi_agenda.ripeti_giorni%TYPE;
    v_saltate      pratiche.eventi_agenda.date_saltate%TYPE := '{}'::date[];
    v_uid          pratiche.eventi_agenda.uid%TYPE;
    v_azienda_del_collegato pratiche.eventi_agenda.emittente_soggetto_ruolo_id%TYPE;
    -- Il parametro sbagliato, per il campo e per la frase: nessuna colonna.
    v_parametro    text;
    v_frase        text;
BEGIN
    -- 1. Chi agisce: una sessione di operatore.
    v_utente := script.fn_utente_di_sessione(v_chi);
    IF v_utente IS NULL
       OR script.fn_sessione_di_altra_veste('OPERATORE'::config.ruolo_applicativo, v_chi) THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_PERMESSO_NEGATO',
            jsonb_build_object('richiesto', 'OPERATORE', 'auth_user_id', v_utente),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- 2. L'evento, se c'e' gia': solo il suo, fermo fino alla fine.
    IF p_evento_uid IS NOT NULL THEN
        SELECT e.* INTO v_ev
          FROM pratiche.eventi_agenda e
         WHERE e.uid = p_evento_uid
           AND e.proprietario_auth_user_id = v_utente
           FOR UPDATE;
        IF NOT FOUND THEN
            PERFORM script.fn_log_and_raise_error(
                'pratiche', v_chi, 'E_EVENTO_AGENDA_NOT_FOUND',
                jsonb_build_object('evento_uid', p_evento_uid, 'auth_user_id', v_utente),
                NULL::uuid,
                VARIADIC ARRAY[]::text[]);
        END IF;
    END IF;

    -- 3. Che cosa, e quando.
    IF p_giorno_dal IS NULL AND p_inizio IS NOT NULL THEN
        v_fuso  := coalesce(v_ev.fuso, script.fn_fuso_operativo());
        v_primo := (p_inizio AT TIME ZONE v_fuso)::date;
    ELSE
        v_primo := p_giorno_dal;
    END IF;
    IF p_ripeti_unita IS NOT NULL THEN
        v_ogni := coalesce(p_ripeti_ogni, 1);
    END IF;
    IF p_ripeti_unita = 'SETTIMANA' THEN
        v_giorni := coalesce(
            (SELECT array_agg(DISTINCT d ORDER BY d) FROM unnest(p_ripeti_giorni) d),
            ARRAY[extract(isodow FROM v_primo)::integer]);
    END IF;

    IF nullif(btrim(p_titolo), '') IS NULL THEN
        v_parametro := 'titolo';         v_frase := 'il titolo dell''evento manca';
    ELSIF length(btrim(p_titolo)) > 200 THEN
        v_parametro := 'titolo';         v_frase := 'il titolo dell''evento supera i 200 caratteri';
    ELSIF (p_visibilita IN ('PERSONALE', 'REPARTO')) IS NOT TRUE THEN
        v_parametro := 'visibilita';     v_frase := 'chi vede l''evento: solo io, o il mio reparto';
    ELSIF num_nonnulls(p_inizio, p_fine) > 0 AND num_nonnulls(p_giorno_dal, p_giorno_al) > 0 THEN
        v_parametro := 'inizio';         v_frase := 'l''evento ha un orario oppure dura giornate intere, non tutte e due le cose';
    ELSIF num_nulls(p_inizio, p_fine) > 0 AND num_nulls(p_giorno_dal, p_giorno_al) > 0 THEN
        v_parametro := CASE WHEN p_inizio IS NOT NULL THEN 'fine'
                            WHEN p_giorno_dal IS NOT NULL THEN 'giorno_al'
                            WHEN p_giorno_al IS NOT NULL THEN 'giorno_dal'
                            ELSE 'inizio' END;
        v_frase := 'l''evento vuole un inizio e una fine';
    ELSIF p_fine <= p_inizio THEN
        v_parametro := 'fine';           v_frase := 'l''evento finisce prima di cominciare';
    ELSIF p_giorno_al < p_giorno_dal THEN
        v_parametro := 'giorno_al';      v_frase := 'l''evento finisce prima di cominciare';
    ELSIF p_inizio < '0002-01-01 00:00:00+00' OR p_fine >= '9999-12-31 00:00:00+00' THEN
        v_parametro := 'inizio';         v_frase := 'la data dell''evento';
    ELSIF p_giorno_dal < DATE '0002-01-01' OR p_giorno_al >= DATE '9999-12-31' THEN
        v_parametro := 'giorno_dal';     v_frase := 'la data dell''evento';
    ELSIF p_ripeti_unita IS NULL AND num_nonnulls(p_ripeti_ogni, p_ripeti_giorni, p_ripeti_fino_al) > 0 THEN
        v_parametro := 'ripeti_unita';   v_frase := 'ogni quanto si ripete l''evento';
    ELSIF p_ripeti_unita NOT IN ('GIORNO', 'SETTIMANA', 'MESE', 'ANNO') THEN
        v_parametro := 'ripeti_unita';   v_frase := 'ogni quanto si ripete l''evento';
    ELSIF v_ogni NOT BETWEEN 1 AND 999 THEN
        v_parametro := 'ripeti_ogni';    v_frase := 'l''intervallo della ripetizione va da 1 a 999';
    -- La stessa regola di chk_eventi_agenda_ricorrenza_durata.
    ELSIF coalesce((p_fine AT TIME ZONE v_fuso) - (p_inizio AT TIME ZONE v_fuso)::time, p_giorno_al)
          >= (CASE p_ripeti_unita
               WHEN 'GIORNO'    THEN v_primo + v_ogni
               WHEN 'SETTIMANA' THEN v_primo + 7 * v_ogni
               WHEN 'MESE'      THEN script.fn_mesi_dopo(v_primo, v_ogni)
               WHEN 'ANNO'      THEN script.fn_mesi_dopo(v_primo, 12 * v_ogni)
             END) THEN
        v_parametro := CASE WHEN p_inizio IS NULL THEN 'giorno_al' ELSE 'fine' END;
        v_frase := 'un evento che si ripete dura meno dell''intervallo con cui si ripete';
    ELSIF p_ripeti_unita <> 'SETTIMANA' AND p_ripeti_giorni IS NOT NULL THEN
        v_parametro := 'ripeti_giorni';  v_frase := 'i giorni si scelgono solo se l''evento si ripete a settimane';
    ELSIF v_giorni IS NOT NULL AND (v_giorni <@ ARRAY[1, 2, 3, 4, 5, 6, 7]
                                    AND array_position(v_giorni, NULL) IS NULL) IS NOT TRUE THEN
        v_parametro := 'ripeti_giorni';  v_frase := 'i giorni della settimana';
    ELSIF v_giorni IS NOT NULL AND extract(isodow FROM v_primo)::integer <> ALL (v_giorni) THEN
        v_parametro := 'ripeti_giorni';  v_frase := 'il giorno in cui l''evento comincia non è fra quelli scelti';
    ELSIF p_ripeti_fino_al < v_primo THEN
        v_parametro := 'ripeti_fino_al'; v_frase := 'la ripetizione finisce prima di cominciare';
    ELSIF p_ripeti_fino_al >= DATE '9999-12-31' THEN
        v_parametro := 'ripeti_fino_al'; v_frase := 'la data in cui finisce la ripetizione';
    ELSIF num_nonnulls(p_billing_account_id, p_pratica_id) > 1 THEN
        v_parametro := 'pratica_id';     v_frase := 'l''evento si collega a un cliente oppure a una pratica, non a tutti e due';
    END IF;

    -- Le date gia' saltate restano solo se la regola nuova ci cade ancora.
    IF v_parametro IS NULL AND p_ripeti_unita IS NOT NULL AND cardinality(v_ev.date_saltate) > 0 THEN
        v_saltate := ARRAY(
            SELECT s FROM unnest(v_ev.date_saltate) s
             WHERE EXISTS (SELECT 1 FROM pratiche.fn_evento_occorrenze(
                                      v_primo, p_ripeti_unita, v_ogni, v_giorni, p_ripeti_fino_al, s, s))
             ORDER BY s);
        IF p_ripeti_fino_al IS NOT NULL
           AND (SELECT count(*) FROM pratiche.fn_evento_occorrenze(
                    v_primo, p_ripeti_unita, v_ogni, v_giorni, p_ripeti_fino_al,
                    v_primo, p_ripeti_fino_al)) <= cardinality(v_saltate) THEN
            v_parametro := 'ripeti_fino_al'; v_frase := 'tutte le date della serie sono già state saltate';
        END IF;
    END IF;

    IF v_parametro IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('campo', v_parametro, 'evento_uid', p_evento_uid),
            NULL::uuid,
            v_frase);
    END IF;

    -- 4. L'azienda: quella in cui l'evento e' nato, altrimenti quella di lavoro di chi agisce.
    --    Un evento condiviso o collegato la vuole.
    IF v_ev.emittente_soggetto_ruolo_id IS NOT NULL THEN
        v_emittente_sr_id := v_ev.emittente_soggetto_ruolo_id;
    ELSIF p_visibilita = 'REPARTO' OR num_nonnulls(p_billing_account_id, p_pratica_id) > 0 THEN
        v_emittente_sr_id := script.fn_guard_azienda_di_lavoro(v_chi, 'pratiche.eventi_agenda');
    ELSE
        SELECT ef.soggetto_ruolo_id
          INTO v_emittente_sr_id
          FROM anagrafiche.emittenti_fiscali ef
         WHERE ef.id = script.fn_resolve_emittente_for_user(v_utente);
    END IF;

    -- 5. Il reparto: quello con cui era gia' condiviso, altrimenti quello di oggi.
    IF p_visibilita = 'REPARTO' THEN
        v_uo_id := coalesce(v_ev.unita_organizzativa_id, script.fn_get_uo_id_for_user(v_utente));
        IF v_uo_id IS NULL THEN
            PERFORM script.fn_log_and_raise_error(
                'pratiche', v_chi, 'E_EVENTO_AGENDA_SENZA_REPARTO',
                jsonb_build_object('campo', 'visibilita', 'auth_user_id', v_utente),
                NULL::uuid,
                VARIADIC ARRAY[]::text[]);
        END IF;
    END IF;

    -- 6. Il collegamento, solo se cambia: chi agisce lo puo' leggere, ed e' della stessa azienda.
    IF p_billing_account_id IS DISTINCT FROM v_ev.billing_account_id AND p_billing_account_id IS NOT NULL THEN
        PERFORM script.fn_guard_livello(v_utente, 'anagrafiche', 'cliente', 'LETTURA');
        SELECT efba.emittente_soggetto_ruolo_id
          INTO v_azienda_del_collegato
          FROM anagrafiche.emittenti_fiscali_billing_account efba
         WHERE efba.billing_account_id = p_billing_account_id;
        IF NOT FOUND OR NOT script.fn_scope_ef_via(v_utente, 'soggetto_ruolo', v_azienda_del_collegato) THEN
            PERFORM script.fn_log_and_raise_error(
                'pratiche', v_chi, 'E_BILLING_ACCOUNT_NOT_FOUND',
                jsonb_build_object('campo', 'billing_account_id', 'billing_account_id', p_billing_account_id),
                NULL::uuid,
                p_billing_account_id::text);
        END IF;
    ELSIF p_pratica_id IS DISTINCT FROM v_ev.pratica_id AND p_pratica_id IS NOT NULL THEN
        PERFORM script.fn_guard_livello(v_utente, 'pratiche', 'pratica', 'LETTURA');
        -- Il lucchetto e' quello della chiave esterna, preso prima di leggere l'azienda.
        SELECT ef.soggetto_ruolo_id
          INTO v_azienda_del_collegato
          FROM pratiche.pratiche p
          JOIN anagrafiche.emittenti_fiscali ef ON ef.id = p.emittente_fiscale_id
         WHERE p.id = p_pratica_id
           AND script.fn_check_user_emittente_scope(v_utente, p.emittente_fiscale_id)
           AND script.fn_scope_pratica_riservata(
                   p.riservata, p.richiedente_auth_user_id, v_utente, script.fn_is_super_admin(v_utente))
           FOR KEY SHARE OF p;
        IF NOT FOUND THEN
            PERFORM script.fn_log_and_raise_error(
                'pratiche', v_chi, 'E_PRATICA_NOT_FOUND',
                jsonb_build_object('campo', 'pratica_id', 'pratica_id', p_pratica_id),
                NULL::uuid,
                VARIADIC ARRAY[]::text[]);
        END IF;
    END IF;
    IF v_azienda_del_collegato <> v_emittente_sr_id THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_PARAMETRO_INVALIDO',
            jsonb_build_object(
                'campo', CASE WHEN p_pratica_id IS NULL THEN 'billing_account_id' ELSE 'pratica_id' END,
                'emittente_evento_sr_id', v_emittente_sr_id, 'emittente_collegato_sr_id', v_azienda_del_collegato),
            NULL::uuid,
            'il cliente o la pratica collegata è di un''azienda diversa da quella dell''evento');
    END IF;

    -- 7. La scrittura.
    IF p_evento_uid IS NULL THEN
        INSERT INTO pratiche.eventi_agenda AS e
               (proprietario_auth_user_id, titolo, note, visibilita, emittente_soggetto_ruolo_id, unita_organizzativa_id,
                inizio, fine, fuso, giorno_dal, giorno_al,
                ripeti_unita, ripeti_ogni, ripeti_giorni, ripeti_fino_al, billing_account_id, pratica_id)
        VALUES (v_utente, btrim(p_titolo), nullif(btrim(p_note), ''), p_visibilita, v_emittente_sr_id, v_uo_id,
                p_inizio, p_fine, v_fuso, p_giorno_dal, p_giorno_al,
                p_ripeti_unita, v_ogni, v_giorni, p_ripeti_fino_al, p_billing_account_id, p_pratica_id)
        RETURNING e.uid INTO v_uid;
    ELSE
        UPDATE pratiche.eventi_agenda e
           SET titolo = btrim(p_titolo), note = nullif(btrim(p_note), ''), visibilita = p_visibilita,
               emittente_soggetto_ruolo_id = v_emittente_sr_id, unita_organizzativa_id = v_uo_id,
               inizio = p_inizio, fine = p_fine, fuso = v_fuso, giorno_dal = p_giorno_dal, giorno_al = p_giorno_al,
               ripeti_unita = p_ripeti_unita, ripeti_ogni = v_ogni, ripeti_giorni = v_giorni,
               ripeti_fino_al = p_ripeti_fino_al, date_saltate = v_saltate,
               billing_account_id = p_billing_account_id, pratica_id = p_pratica_id
         WHERE e.id = v_ev.id
        RETURNING e.uid INTO v_uid;
    END IF;
    RETURN v_uid;
END;
$function$

COMMENT ON FUNCTION pratiche.fn_salva_evento_agenda(p_titolo text, p_visibilita text, p_inizio timestamp with time zone, p_fine timestamp with time zone, p_giorno_dal date, p_giorno_al date, p_note text, p_ripeti_unita text, p_ripeti_ogni integer, p_ripeti_giorni integer[], p_ripeti_fino_al date, p_billing_account_id bigint, p_pratica_id bigint, p_evento_uid uuid)
IS 'VERBO: crea un evento dell''agenda di chi agisce, o riscrive per intero il suo (p_evento_uid); rende il suo uid. ⚠️ In modifica vale cio'' che si passa: un parametro omesso svuota il campo. Durata: p_inizio e p_fine, oppure p_giorno_dal e p_giorno_al per le giornate intere. Fuso: quello dell''azienda (script.fn_fuso_operativo). Ripetizione: p_ripeti_unita (GIORNO, SETTIMANA, MESE, ANNO), p_ripeti_ogni (1 se manca), p_ripeti_giorni solo con SETTIMANA (il giorno d''inizio se mancano; se ci sono lo devono comprendere), p_ripeti_fino_al. Chi si ripete dura meno dell''intervallo con cui si ripete, contato sul calendario dalla prima occorrenza. In modifica cambia tutta la serie, e una data saltata resta tale se la regola nuova ci cade ancora. Azienda: quella in cui l''evento e'' nato, altrimenti quella di lavoro di chi agisce; un evento PERSONALE senza collegamento puo'' non averla. Reparto, se REPARTO: quello con cui era gia'' condiviso, altrimenti quello di chi agisce. Collegamento a un conto cliente o a una pratica, non a tutti e due: quando cambia, chi agisce deve poterlo leggere, e dev''essere dell''azienda dell''evento. Rifiuti: E_PERMESSO_NEGATO senza una sessione di operatore o senza la lettura di cio'' che collega; E_EVENTO_AGENDA_NOT_FOUND se l''evento non c''e'' o e'' di un altro; E_PARAMETRO_INVALIDO, col campo; E_EMITTENTE_NON_RISOLTO se condivide o collega senza un''azienda scelta; E_EVENTO_AGENDA_SENZA_REPARTO; E_BILLING_ACCOUNT_NOT_FOUND e E_PRATICA_NOT_FOUND. Non chiede l''area pratiche. SECURITY DEFINER: l''applicazione legge soltanto la tabella.';
```

</div>

---
{% include-markdown "signature-core.md" %}
