{% include-markdown "it/dbzero/dbops/manual/fn_storico_arma_scope.md" %}
# ⚙️ Funzione `fn_storico_arma_scope`

```sql
CREATE FUNCTION fn_storico_arma_scope(p_schema_base text, p_table_base text, p_dry_run boolean)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_storico_arma_scope(p_schema_base text, p_table_base text, p_dry_run boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
-- Scopo: portare la shadow di UNA madre alla forma decisa (colonne di
--   scope, origine e autore, sola lettura per l'applicazione, RLS e policy
--   di lettura se la madre è protetta). Idempotente, solo se il migratore
--   possiede la shadow.
DECLARE
    v_sto_oid   oid  := pg_catalog.to_regclass(format('storico.%I', p_table_base));
    v_full_sto  text := format('storico.%I', p_table_base);
    v_madre     text := p_schema_base || '.' || p_table_base;
    v_owner     text;
    v_rls       boolean;
    v_modo      dbops.storico_scope_policy.modo%TYPE;
    v_arma      boolean := false;
    v_azioni    text[]  := '{}';
    -- Nomi entro i 63 caratteri: il nome di tabella più lungo dello
    -- schema storico è 38, il suffisso più lungo 13 -> 59.
    v_pol_sel   text := left(format('rls_sto_%s_ef_whitelist', p_table_base), 63);
    -- Le due policy di scrittura che la shadow aveva quando la scriveva
    -- l'applicazione: si tolgono dove ci sono (passo 3b).
    v_pol_ins   text := left(format('rls_sto_%s_trg_ins',      p_table_base), 63);
    v_pol_upd   text := left(format('rls_sto_%s_trg_upd',      p_table_base), 63);
    v_attnum_ui pg_catalog.pg_attribute.attnum%TYPE;
    v_ix        text := left(format('ix_%s_scope_ef',           p_table_base), 63);
    v_sql       text;
    v_vuota     boolean;
    -- I COMMENT delle due colonne: sede unica del testo. Il passo 2c li
    -- riporta a questo testo su ogni shadow, nuova o gia' armata.
    v_cmt_origine text := 'Lo schema della madre da cui viene questa versione (TG_TABLE_SCHEMA nel trigger). Serve perche'' il nome della shadow e'' il nome NUDO della madre e una shadow puo'' essere condivisa fra due schemi: senza, due documenti con lo stesso id si chiuderebbero a vicenda. Le versioni scritte prima che la colonna esistesse la ricevono dal backfill (dbops.fn_storico_backfill_scope); dove il backfill non sa attribuirle resta NULL.';
    v_cmt_scope   text := 'L''emittente fiscale (anagrafiche.emittenti_fiscali.id) a cui apparteneva la riga QUANDO e'' stata fotografata: il trigger lo risolve con dbops.fn_storico_risolvi_scope seguendo la mappa dbops.storico_scope_policy e lo congela. Non si ricalcola mai: un archivio che cambia col presente non e'' un archivio. NULL = madre non protetta, o versione precedente al backfill non attribuibile: con la RLS della shadow accesa quella versione non si vede (fail-closed). La policy rls_sto_<tab>_ef_whitelist legge questa colonna.';
    v_cmt_user_insert text := 'Chi ha prodotto questa versione, per nome: lo stesso operatore che la madre scrive in user_update (script.fn_nome_utente_di_sessione: la GUC app.jwt_user del backend, altrimenti l''utente di connessione). Lo dichiara il backend: dice chi ha agito secondo l''applicazione, non lo prova. La porta del database da cui è passata la scrittura è in ruolo_sessione.';
    v_cmt_ruolo       text := 'L''utente di connessione (session_user) della sessione che ha prodotto questa versione: la porta del database, cioè zeroerp_app per l''applicazione, il migratore, un utente PostgreSQL. Non cambia dentro una SECURITY DEFINER né con SET ROLE. NULL sulle versioni scritte prima che la colonna esistesse: lì non si sa, e non si ricostruisce.';
BEGIN
    -- 0) Senza shadow non c'è niente da armare: la madre non è ancora
    --    storicizzata (o non lo sarà). Non è un errore.
    IF v_sto_oid IS NULL THEN
        RETURN jsonb_build_object('madre', v_madre, 'shadow', v_full_sto,
                                  'esito', 'NO_SHADOW');
    END IF;

    -- 1) Solo il proprietario può fare DDL sulla shadow. Dove non lo
    --    siamo si registra e si prosegue: a farlo sarà il provisioning.
    SELECT pg_get_userbyid(c.relowner), c.relrowsecurity
      INTO v_owner, v_rls
      FROM pg_catalog.pg_class c WHERE c.oid = v_sto_oid;
    -- Proprietario = chi ne ha i privilegi senza SET ROLE (membership con
    -- INHERIT, o superuser): un membro di zeroerp_owner arma la shadow come
    -- l'owner stesso. Il nome non conta.
    IF NOT pg_has_role(current_user, v_owner, 'USAGE') THEN
        IF NOT p_dry_run THEN
            PERFORM dbops.fn_audit_log_once(
                p_function_name => 'fn_storico_arma_scope',
                p_status        => 'WARN',
                p_rule_type     => 'STORICO_SCOPE',
                p_params        => jsonb_build_object('madre', v_madre, 'shadow', v_full_sto,
                                                      'owner', v_owner, 'current_user', current_user),
                p_message       => 'Shadow di un altro proprietario: colonne e policy le allinea il provisioning da superuser');
        END IF;
        RETURN jsonb_build_object('madre', v_madre, 'shadow', v_full_sto,
                                  'esito', 'SKIP_OWNER', 'owner', v_owner);
    END IF;

    -- 2) Le due colonne e l'indice, solo se mancano.
    IF NOT EXISTS (SELECT 1 FROM pg_catalog.pg_attribute a
                    WHERE a.attrelid = v_sto_oid AND a.attname = 'origine_schema'
                      AND NOT a.attisdropped) THEN
        v_azioni := array_append(v_azioni, 'ADD_COLUMN origine_schema');
        IF NOT p_dry_run THEN
            EXECUTE format('ALTER TABLE %s ADD COLUMN origine_schema text', v_full_sto);
            -- Il trigger la scrive SEMPRE: su una shadow vuota (appena nata)
            -- il NOT NULL è vero da subito. Su una shadow con righe legacy
            -- resta nullable finché il backfill non le attribuisce (passo 5).
            EXECUTE format('SELECT NOT EXISTS (SELECT 1 FROM %s)', v_full_sto) INTO v_vuota;
            IF v_vuota THEN
                v_azioni := array_append(v_azioni, 'SET_NOT_NULL origine_schema');
                EXECUTE format('ALTER TABLE %s ALTER COLUMN origine_schema SET NOT NULL', v_full_sto);
            END IF;
        END IF;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_catalog.pg_attribute a
                    WHERE a.attrelid = v_sto_oid AND a.attname = 'scope_emittente_fiscale_id'
                      AND NOT a.attisdropped) THEN
        v_azioni := array_append(v_azioni, 'ADD_COLUMN scope_emittente_fiscale_id');
        IF NOT p_dry_run THEN
            EXECUTE format('ALTER TABLE %s ADD COLUMN scope_emittente_fiscale_id bigint', v_full_sto);
        END IF;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_catalog.pg_class i
                    JOIN pg_catalog.pg_index x ON x.indexrelid = i.oid
                   WHERE x.indrelid = v_sto_oid AND i.relname = v_ix) THEN
        v_azioni := array_append(v_azioni, 'CREATE_INDEX ' || v_ix);
        IF NOT p_dry_run THEN
            EXECUTE format('CREATE INDEX %I ON %s (scope_emittente_fiscale_id)', v_ix, v_full_sto);
        END IF;
    END IF;

    -- 2c) I COMMENT delle due colonne: si riportano al testo di sopra se
    --     mancano o sono diversi, anche su una shadow gia' armata. Cosi' un
    --     testo corretto arriva a tutte le shadow alla prossima convergenza.
    --     In dry run la colonna appena «aggiunta» non c'e': si salta.
    IF EXISTS (SELECT 1 FROM pg_catalog.pg_attribute a
                WHERE a.attrelid = v_sto_oid AND a.attname = 'origine_schema'
                  AND NOT a.attisdropped
                  AND pg_catalog.col_description(v_sto_oid, a.attnum) IS DISTINCT FROM v_cmt_origine) THEN
        v_azioni := array_append(v_azioni, 'COMMENT origine_schema');
        IF NOT p_dry_run THEN
            EXECUTE format('COMMENT ON COLUMN %s.origine_schema IS %L', v_full_sto, v_cmt_origine);
        END IF;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_catalog.pg_attribute a
                WHERE a.attrelid = v_sto_oid AND a.attname = 'scope_emittente_fiscale_id'
                  AND NOT a.attisdropped
                  AND pg_catalog.col_description(v_sto_oid, a.attnum) IS DISTINCT FROM v_cmt_scope) THEN
        v_azioni := array_append(v_azioni, 'COMMENT scope_emittente_fiscale_id');
        IF NOT p_dry_run THEN
            EXECUTE format('COMMENT ON COLUMN %s.scope_emittente_fiscale_id IS %L', v_full_sto, v_cmt_scope);
        END IF;
    END IF;

    -- 2b) La shadow la scrive solo il trigger, che gira come il proprietario:
    --     all'applicazione il SELECT e basta. I DEFAULT PRIVILEGES del loop
    --     dei grant e del provisioning darebbero il DML a ogni shadow nuova:
    --     qui, dove la shadow converge, si toglie.
    IF EXISTS (SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = 'zeroerp_app')
       AND pg_catalog.has_table_privilege('zeroerp_app', v_sto_oid, 'INSERT, UPDATE, DELETE') THEN
        v_azioni := array_append(v_azioni, 'REVOKE_DML zeroerp_app');
        IF NOT p_dry_run THEN
            EXECUTE format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM zeroerp_app', v_full_sto);
        END IF;
    END IF;

    -- 2d) L'autore della versione: user_insert (l'operatore, col default
    --     del BB) e ruolo_sessione (la porta del database). ruolo_sessione
    --     nasce SENZA default e lo riceve dopo: un ADD COLUMN ... DEFAULT
    --     scriverebbe il nome del migratore sulle versioni che ci sono già.
    IF NOT EXISTS (SELECT 1 FROM pg_catalog.pg_attribute a
                    WHERE a.attrelid = v_sto_oid AND a.attname = 'ruolo_sessione'
                      AND NOT a.attisdropped) THEN
        v_azioni := array_append(v_azioni, 'ADD_COLUMN ruolo_sessione');
        IF NOT p_dry_run THEN
            EXECUTE format('ALTER TABLE %s ADD COLUMN ruolo_sessione text', v_full_sto);
            EXECUTE format('ALTER TABLE %s ALTER COLUMN ruolo_sessione SET DEFAULT session_user', v_full_sto);
        END IF;
    END IF;

    SELECT a.attnum INTO v_attnum_ui
      FROM pg_catalog.pg_attribute a
     WHERE a.attrelid = v_sto_oid AND a.attname = 'user_insert' AND NOT a.attisdropped;
    -- Il default si riconosce dalla dipendenza dal BB, non dal testo: il
    -- testo di pg_get_expr dipende dal search_path di chi lo legge.
    IF v_attnum_ui IS NOT NULL AND NOT EXISTS (
           SELECT 1 FROM pg_catalog.pg_attrdef d
             JOIN pg_catalog.pg_depend dep ON dep.classid = 'pg_catalog.pg_attrdef'::regclass
                                          AND dep.objid = d.oid
                                          AND dep.refclassid = 'pg_catalog.pg_proc'::regclass
                                          AND dep.refobjid = 'script.fn_nome_utente_di_sessione()'::regprocedure
            WHERE d.adrelid = v_sto_oid AND d.adnum = v_attnum_ui) THEN
        v_azioni := array_append(v_azioni, 'SET_DEFAULT user_insert');
        IF NOT p_dry_run THEN
            EXECUTE format('ALTER TABLE %s ALTER COLUMN user_insert SET DEFAULT script.fn_nome_utente_di_sessione()', v_full_sto);
        END IF;
    END IF;

    IF v_attnum_ui IS NOT NULL
       AND pg_catalog.col_description(v_sto_oid, v_attnum_ui) IS DISTINCT FROM v_cmt_user_insert THEN
        v_azioni := array_append(v_azioni, 'COMMENT user_insert');
        IF NOT p_dry_run THEN
            EXECUTE format('COMMENT ON COLUMN %s.user_insert IS %L', v_full_sto, v_cmt_user_insert);
        END IF;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_catalog.pg_attribute a
                WHERE a.attrelid = v_sto_oid AND a.attname = 'ruolo_sessione'
                  AND NOT a.attisdropped
                  AND pg_catalog.col_description(v_sto_oid, a.attnum) IS DISTINCT FROM v_cmt_ruolo) THEN
        v_azioni := array_append(v_azioni, 'COMMENT ruolo_sessione');
        IF NOT p_dry_run THEN
            EXECUTE format('COMMENT ON COLUMN %s.ruolo_sessione IS %L', v_full_sto, v_cmt_ruolo);
        END IF;
    END IF;

    -- 3b) Le policy di scrittura non servono più: il proprietario non passa
    --     dalla RLS (la shadow non ha FORCE), e l'applicazione non scrive.
    --     Si tolgono dove ci sono, armata o no la shadow.
    IF EXISTS (SELECT 1 FROM pg_catalog.pg_policy p
                WHERE p.polrelid = v_sto_oid AND p.polname = v_pol_ins) THEN
        v_azioni := array_append(v_azioni, 'DROP_POLICY ' || v_pol_ins);
        IF NOT p_dry_run THEN
            EXECUTE format('DROP POLICY %I ON %s', v_pol_ins, v_full_sto);
        END IF;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_catalog.pg_policy p
                WHERE p.polrelid = v_sto_oid AND p.polname = v_pol_upd) THEN
        v_azioni := array_append(v_azioni, 'DROP_POLICY ' || v_pol_upd);
        IF NOT p_dry_run THEN
            EXECUTE format('DROP POLICY %I ON %s', v_pol_upd, v_full_sto);
        END IF;
    END IF;

    -- 3) La mappa decide se la shadow si ARMA. Nessuna riga o NESSUNO:
    --    solo le colonne. La RLS e la policy di lettura non si tolgono mai.
    SELECT m.modo INTO v_modo
      FROM dbops.storico_scope_policy m
     WHERE m.schema_tabella = p_schema_base AND m.nome_tabella = p_table_base;
    v_arma := (v_modo IS NOT NULL AND v_modo <> 'NESSUNO');

    IF v_arma THEN
        IF NOT v_rls THEN
            v_azioni := array_append(v_azioni, 'ENABLE_RLS');
            IF NOT p_dry_run THEN
                EXECUTE format('ALTER TABLE %s ENABLE ROW LEVEL SECURITY', v_full_sto);
            END IF;
        END IF;

        -- Lettura: veste OPERATORE, stesso adapter delle madri con colonna EF.
        IF NOT EXISTS (SELECT 1 FROM pg_catalog.pg_policy p
                        WHERE p.polrelid = v_sto_oid AND p.polname = v_pol_sel) THEN
            v_azioni := array_append(v_azioni, 'CREATE_POLICY ' || v_pol_sel);
            IF NOT p_dry_run THEN
                v_sql := format($p$CREATE POLICY %I ON %s FOR SELECT
                    -- La veste dalla sua sede, in una sottoquery come il perimetro: un
                    -- valore che il pianificatore calcola una volta e non stima come
                    -- un filtro per riga (linee-guida-sql §10.3).
                    USING ((SELECT script.fn_ruolo_applicativo_di_sessione(%L) = 'OPERATORE')
                           -- Il perimetro dell'operatore in UNA sottoquery non correlata,
                           -- valutata una volta per istruzione; per riga resta
                           -- fn_scope_ef_perimetro(perimetro, scope).
                           AND script.fn_scope_ef_perimetro(
                                   (SELECT script.fn_get_emittenti_scope_pk_ids(
                                       script.fn_utente_di_sessione(%L))),
                                   scope_emittente_fiscale_id))$p$,
                    -- p_chi dei due BB: tabella e policy, come nelle policy delle madri.
                    v_pol_sel, v_full_sto,
                    v_full_sto || '.' || v_pol_sel, v_full_sto || '.' || v_pol_sel);
                EXECUTE v_sql;
            END IF;
        END IF;
    END IF;

    -- 4) Audit solo se ha fatto (o farebbe) qualcosa: la passata normale su
    --    una shadow allineata non scrive e non registra nulla.
    IF cardinality(v_azioni) > 0 THEN
        PERFORM dbops.fn_audit_log_once(
            p_function_name => 'fn_storico_arma_scope',
            p_status        => CASE WHEN p_dry_run THEN 'DRYRUN' ELSE 'OK' END,
            p_rule_type     => 'STORICO_SCOPE',
            p_dry_run       => p_dry_run,
            p_params        => jsonb_build_object('madre', v_madre, 'shadow', v_full_sto,
                                                  'modo', v_modo, 'armata', v_arma,
                                                  'azioni', to_jsonb(v_azioni)),
            p_message       => CASE WHEN p_dry_run THEN 'Shadow: azioni che verrebbero fatte'
                                    ELSE 'Shadow allineata alla forma dello scope' END);
    END IF;

    RETURN jsonb_build_object('madre', v_madre, 'shadow', v_full_sto,
                              'esito', CASE WHEN cardinality(v_azioni) > 0 THEN 'ALLINEATA' ELSE 'GIA_ALLINEATA' END,
                              'modo', v_modo, 'armata', v_arma,
                              'azioni', to_jsonb(v_azioni), 'dry_run', p_dry_run);
END;
$function$

COMMENT ON FUNCTION dbops.fn_storico_arma_scope(p_schema_base text, p_table_base text, p_dry_run boolean)
IS 'Porta la shadow storico.<tabella> di una madre alla forma decisa. Colonne origine_schema e scope_emittente_fiscale_id (con indice); user_insert col default script.fn_nome_utente_di_sessione e ruolo_sessione col default session_user (aggiunta senza default, perché le versioni che ci sono già restino NULL); i COMMENT delle quattro colonne, riportati al testo che la funzione porta ogni volta che sono diversi. All''applicazione (zeroerp_app) il solo SELECT: la shadow la scrive il trigger script.trgfn_storico_generic, che gira come il proprietario, e la funzione revoca INSERT, UPDATE e DELETE che i privilegi di default le darebbero. Toglie le policy rls_sto_<tab>_trg_ins e rls_sto_<tab>_trg_upd dove ci sono. Se dbops.storico_scope_policy dice che la madre è protetta (modo diverso da NESSUNO), RLS accesa con la policy rls_sto_<tab>_ef_whitelist FOR SELECT sull''emittente congelato (veste OPERATORE; il perimetro da script.fn_scope_ef_perimetro, calcolato una volta per istruzione); RLS e policy di lettura non si tolgono mai. Idempotente: su una shadow allineata non fa niente e non registra niente. Lavora solo chi ha i privilegi del proprietario della shadow (pg_has_role USAGE: il proprietario, un suo membro con INHERIT, un superuser), non chi ne porta il nome; altrimenti WARN nell''audit ed esito SKIP_OWNER (le allinea il provisioning da superuser). Torna un jsonb con esito e azioni. La chiamano il generatore fn_ensure_storico_table sulla shadow appena creata e fn_storico_arma_scope_tutte, che la convergenza del migrate rilancia a ogni passata.';
```

</div>

---
{% include-markdown "signature-core.md" %}
