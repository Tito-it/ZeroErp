{% include-markdown "it/dbzero/dbops/manual/vw_funzioni_check_codici.md" %}
# 🔍 View `vw_funzioni_check_codici`

> 📝 **Descrizione**
>
> SEDE UNICA della risalita «funzione dal corpo leggibile (plpgsql o sql: dbops.fn_corpo_leggibile) -&gt; sorgenti di motivi nominate nel corpo -&gt; codici che quelle nominano come motivo». UNA SORGENTE DI MOTIVI e' una fn_check_*, riconosciuta dal nome; oppure un building block fn_motivo_*, anche lui dal nome, che costruisce UN motivo e lo restituisce alla check che lo accoda, come script.fn_motivo_fatture_legami_fermano (uno che il motivo lo riceve e lo veste, come script.fn_motivo_delegato, e' una sorgente che non nomina codici: restano di chi glielo passa); oppure una funzione che dichiara in uscita un argomento `motivi` di tipo jsonb (OUT, INOUT o colonna di RETURNS TABLE), riconosciuta dal contratto in pg_proc: e' il caso di una domanda che restituisce i motivi accanto ad altre colonne, come vendite.fn_recupero_fatture_insieme. Un nome uguale in uno schema dove il contratto non c'e' non e' una sorgente. Una riga per (funzione, sorgente, codice), con la sorgente in check_schema e check_funzione; codice NULL se la sorgente non nomina motivi (il legame compare lo stesso). motivo_chiave = 'campo'/'parametro' se il MOTIVO che nomina il codice porta la chiave del canale nel suo dettaglio (che fn_raise_primo_motivo_se_presente fonde nel context): PESSIMISTA, solo se tutti i motivi di quel codice la portano; n_motivi = quante volte la sorgente lo nomina. LA DELEGA: una sorgente che RESTITUISCE i motivi di un'altra (v_motivi || x.fn_check_…, v_m := x.fn_check_… o x.fn_motivo_…, jsonb_agg sugli elementi) ne EREDITA i codici, a qualunque profondita'; una che la CONSUMA (count, EXISTS, IF) no: emette un motivo suo. Se nell'istruzione della delega il codice e' confrontato con dei letterali (-&gt;&gt; 'codice' = 'E_X' o IN (…)) eredita SOLO quelli: script.fn_check_prezzi_in_attesa eredita da fn_check_prezzi_autorizzati il solo E_DOC_PREZZO_PENDENTE. Anche check_emette_valori si propaga. &lt;&gt; e NOT IN non sono riconosciuti come filtro: si eredita tutto, cioe' un legame in piu', mai un ramo cieco. LIMITE: una sorgente che legge un'altra in FROM e ne passa i motivi per un record non e' una delega riconosciuta; chi ne solleva il primo motivo resta senza codici, cioe' si vede. Lettori: dbops.vw_punti_primo_motivo (i soli punti che sollevano il primo motivo a mano) e dbops.vw_punti_canale_campo (tutti i siti). Le sorgenti si cercano nel corpo SENZA commenti (dbops.fn_corpo_funzione, che lascia intatti i letterali); un codice che arriva da piu' strade si aggrega. La finestra di un motivo NON e' «fino al ;»: le check a CTE costruiscono piu' motivi in uno statement, quindi il corpo si spezza sulle occorrenze di 'codice',. Euristica sulla forma scritta, non sul significato. PRESTAZIONI, proprieta' invisibili nei risultati: un prefiltro sulla CTE delle funzioni (prosrc LIKE '%fn\_check\_%' o '%fn\_motivo\_%', oppure il nome di una sorgente dal contratto; piu' le sql BEGIN ATOMIC, che hanno prosrc vuoto e passano tutte al filtro sul corpo) tiene la stima sotto la soglia del JIT; le estrazioni passano da dbops.fn_regexp_occorrenze (ROWS 1), il taglio dei motivi da unnest(regexp_split_to_array), e le deleghe si estraggono una volta in una CTE MATERIALIZED. Un REPLACE che le perde non rompe niente e torna lento: le presidia db/pgtap/dbops/test-vw-funzioni-check-codici-sotto-jit-v1.sql.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW dbops.vw_funzioni_check_codici
WITH (security_invoker=true) AS
WITH RECURSIVE sorgenti_contratto AS MATERIALIZED (
         SELECT p.oid,
            (n.nspname)::text AS sch,
            (p.proname)::text AS fn
           FROM (pg_proc p
             JOIN pg_namespace n ON ((n.oid = p.pronamespace)))
          WHERE ((n.nspname <> ALL (ARRAY['pg_catalog'::name, 'information_schema'::name])) AND ((p.proname)::text !~ '^fn_(check|motivo)_'::text) AND ((p.proname)::text ~ '^\w+$'::text) AND (EXISTS ( SELECT 1
                   FROM UNNEST(p.proargnames, p.proargmodes, p.proallargtypes) a(nome, modo, tipo)
                  WHERE ((a.nome = 'motivi'::text) AND (a.modo = ANY (ARRAY['o'::"char", 'b'::"char", 't'::"char"])) AND (a.tipo = ('jsonb'::regtype)::oid)))))
        ), forma AS MATERIALIZED (
         SELECT (('(\w+)\.('::text || x.nomi) || ')\s*\('::text) AS p_chiamata,
            (('(?:\|\||:=)\s*(\w+)\.('::text || x.nomi) || ')\s*\(([^;]*)'::text) AS p_delega,
            (('jsonb_agg\s*\([^;]*?jsonb_array_elements\s*\(\s*(\w+)\.('::text || x.nomi) || ')\s*\(([^;]*)'::text) AS p_delega_filtrata,
            (('\m('::text || x.solo_contratto) || ')\M'::text) AS p_prefiltro
           FROM ( SELECT ('fn_check_\w+|fn_motivo_\w+'::text || COALESCE(('|'::text || string_agg(DISTINCT s.fn, '|'::text)), ''::text)) AS nomi,
                    string_agg(DISTINCT s.fn, '|'::text) AS solo_contratto
                   FROM sorgenti_contratto s) x
        ), funzioni AS MATERIALIZED (
         SELECT p.oid,
            (n.nspname)::text AS sch,
            (p.proname)::text AS fn,
            (((n.nspname)::text || '.'::text) || (p.proname)::text) AS funzione,
            (dbops.fn_corpo_funzione(p.oid) COLLATE "C") AS sorgente
           FROM (pg_proc p
             JOIN pg_namespace n ON ((n.oid = p.pronamespace)))
          WHERE ((n.nspname <> ALL (ARRAY['pg_catalog'::name, 'information_schema'::name])) AND dbops.fn_corpo_leggibile(p.prolang) AND ((p.prosrc ~~ '%fn\_check\_%'::text) OR (p.prosrc ~~ '%fn\_motivo\_%'::text) OR (p.prosqlbody IS NOT NULL) OR (p.prosrc ~ ( SELECT fo.p_prefiltro
                   FROM forma fo))))
        ), legami AS (
         SELECT DISTINCT f.oid,
            f.sch,
            f.fn,
            f.funzione,
            m_1.m[1] AS csch,
            m_1.m[2] AS cfn
           FROM (funzioni f
             CROSS JOIN LATERAL dbops.fn_regexp_occorrenze(f.sorgente, ( SELECT fo.p_chiamata
                   FROM forma fo)) m_1(m))
        ), check_nomi(csch, cfn) AS (
         SELECT l_1.csch,
            l_1.cfn
           FROM legami l_1
        UNION
         SELECT d.m[1] AS m,
            d.m[2] AS m
           FROM (((check_nomi cn
             JOIN pg_namespace ns ON ((ns.nspname = cn.csch)))
             JOIN pg_proc p ON (((p.proname = cn.cfn) AND (p.pronamespace = ns.oid))))
             CROSS JOIN LATERAL dbops.fn_regexp_occorrenze((dbops.fn_corpo_funzione(p.oid) COLLATE "C"), ( SELECT fo.p_chiamata
                   FROM forma fo)) d(m))
          WHERE ((cn.cfn ~ '^fn_(check|motivo)_'::text) OR (p.oid IN ( SELECT s.oid
                   FROM sorgenti_contratto s)))
        ), checks AS MATERIALIZED (
         SELECT DISTINCT c_1.oid AS check_oid,
            cn.csch,
            cn.cfn,
            ((dbops.fn_corpo_funzione(c_1.oid) COLLATE "C") ~ '''valori'''::text) AS emette_valori,
            (dbops.fn_corpo_funzione(c_1.oid) COLLATE "C") AS csrc
           FROM ((check_nomi cn
             JOIN pg_namespace ns ON ((ns.nspname = cn.csch)))
             JOIN pg_proc c_1 ON (((c_1.proname = cn.cfn) AND (c_1.pronamespace = ns.oid))))
          WHERE ((cn.cfn ~ '^fn_(check|motivo)_'::text) OR (c_1.oid IN ( SELECT s.oid
                   FROM sorgenti_contratto s)))
        ), deleghe_grezze AS MATERIALIZED (
         SELECT c_1.check_oid,
            x.dsch,
            x.dfn,
            x.resto
           FROM (checks c_1
             CROSS JOIN LATERAL ( SELECT m_1.m[1] AS dsch,
                    m_1.m[2] AS dfn,
                    m_1.m[3] AS resto
                   FROM dbops.fn_regexp_occorrenze(c_1.csrc, ( SELECT fo.p_delega
                           FROM forma fo)) m_1(m)
                UNION ALL
                 SELECT m_1.m[1] AS m,
                    m_1.m[2] AS m,
                    m_1.m[3] AS m
                   FROM dbops.fn_regexp_occorrenze(c_1.csrc, ( SELECT fo.p_delega_filtrata
                           FROM forma fo)) m_1(m)) x)
        ), deleghe AS (
         SELECT DISTINCT g.check_oid,
            d.check_oid AS delegata_oid,
            g.resto
           FROM (deleghe_grezze g
             JOIN checks d ON (((d.csch = g.dsch) AND (d.cfn = g.dfn))))
          WHERE (d.check_oid <> g.check_oid)
        ), filtri AS (
         SELECT DISTINCT dl.check_oid,
            dl.delegata_oid,
            l_1.m[1] AS codice
           FROM ((deleghe dl
             CROSS JOIN LATERAL dbops.fn_regexp_occorrenze(dl.resto, '->>\s*''codice''\s*(?:=\s*''E_[A-Z0-9_]+''|IN\s*\([^)]*\))'::text) f(m))
             CROSS JOIN LATERAL dbops.fn_regexp_occorrenze(f.m[1], '''(E_[A-Z0-9_]+)'''::text) l_1(m))
        ), motivi AS (
         SELECT c_1.check_oid,
            (regexp_match(s.pz, '^''(E_[A-Z0-9_]+)'''::text))[1] AS codice,
            split_part(s.pz, ';'::text, 1) AS finestra
           FROM (checks c_1
             CROSS JOIN LATERAL unnest(regexp_split_to_array(c_1.csrc, '''codice''\s*,\s*'::text)) WITH ORDINALITY s(pz, k))
          WHERE (s.k > 1)
        ), motivi_propri AS (
         SELECT m_1.check_oid,
            m_1.codice,
            (count(*))::integer AS n_motivi,
                CASE
                    WHEN bool_and((m_1.finestra ~ '''campo''\s*,'::text)) THEN 'campo'::text
                    WHEN bool_and((m_1.finestra ~ '''(campo|parametro)''\s*,'::text)) THEN 'parametro'::text
                    ELSE NULL::text
                END AS motivo_chiave
           FROM motivi m_1
          WHERE (m_1.codice IS NOT NULL)
          GROUP BY m_1.check_oid, m_1.codice
        ), codici_rec(check_oid, codice, n_motivi, motivo_chiave) AS (
         SELECT mp.check_oid,
            mp.codice,
            mp.n_motivi,
            mp.motivo_chiave
           FROM motivi_propri mp
        UNION
         SELECT dl.check_oid,
            cr.codice,
            cr.n_motivi,
            cr.motivo_chiave
           FROM (deleghe dl
             JOIN codici_rec cr ON ((cr.check_oid = dl.delegata_oid)))
          WHERE ((NOT (EXISTS ( SELECT 1
                   FROM filtri f
                  WHERE ((f.check_oid = dl.check_oid) AND (f.delegata_oid = dl.delegata_oid))))) OR (EXISTS ( SELECT 1
                   FROM filtri f
                  WHERE ((f.check_oid = dl.check_oid) AND (f.delegata_oid = dl.delegata_oid) AND (f.codice = cr.codice)))))
        ), motivi_per_codice AS (
         SELECT cr.check_oid,
            cr.codice,
            (sum(cr.n_motivi))::integer AS n_motivi,
                CASE
                    WHEN bool_and((NOT (cr.motivo_chiave IS DISTINCT FROM 'campo'::text))) THEN 'campo'::text
                    WHEN bool_and((cr.motivo_chiave = ANY (ARRAY['campo'::text, 'parametro'::text]))) THEN 'parametro'::text
                    ELSE NULL::text
                END AS motivo_chiave
           FROM codici_rec cr
          GROUP BY cr.check_oid, cr.codice
        ), valori_rec(check_oid) AS (
         SELECT c_1.check_oid
           FROM checks c_1
          WHERE c_1.emette_valori
        UNION
         SELECT dl.check_oid
           FROM (deleghe dl
             JOIN valori_rec v ON ((v.check_oid = dl.delegata_oid)))
        )
 SELECT l.sch,
    l.fn,
    l.funzione,
    l.csch AS check_schema,
    l.cfn AS check_funzione,
    (EXISTS ( SELECT 1
           FROM valori_rec v
          WHERE (v.check_oid = c.check_oid))) AS check_emette_valori,
    m.codice,
    m.n_motivi,
    m.motivo_chiave
   FROM ((legami l
     JOIN checks c ON (((c.csch = l.csch) AND (c.cfn = l.cfn))))
     LEFT JOIN motivi_per_codice m ON ((m.check_oid = c.check_oid)));
```

</div>


---
{% include-markdown "signature-core.md" %}
