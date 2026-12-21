{% include-markdown "it/dbzero/script/manual/fn_processo_ammette_utente_tecnico.md" %}
# ⚙️ Funzione `fn_processo_ammette_utente_tecnico`

```sql
CREATE FUNCTION fn_processo_ammette_utente_tecnico(p_classe text, p_canale text, p_obsoleto_dal date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_processo_ammette_utente_tecnico(p_classe text, p_canale text, p_obsoleto_dal date)
 RETURNS boolean
 LANGUAGE sql
 STABLE PARALLEL SAFE
BEGIN ATOMIC
 SELECT COALESCE(((p_classe = 'DOMINIO'::text) AND (p_canale = ANY (ARRAY['PGAGENT'::text, 'COMMAND'::text, 'CODA_AUTOMATICA'::text])) AND (NOT script.fn_e_obsoleto(p_obsoleto_dal))), false) AS "coalesce";
END

COMMENT ON FUNCTION script.fn_processo_ammette_utente_tecnico(p_classe text, p_canale text, p_obsoleto_dal date)
IS 'Un processo di dbops.processi puo'' avere un utente tecnico? true se e'' vivo (script.fn_e_obsoleto), di classe DOMINIO e su un canale che nessuna persona accoda: PGAGENT, COMMAND, CODA_AUTOMATICA. Il canale CODA no: li'' l''identita'' la porta l''operatore che accoda, e una tecnica cancellerebbe il suo nome. Riceve i valori della riga; un valore assente che serve a decidere vale no. Sede unica della regola: la leggono script.fn_applica_crea_utente_tecnico, script.fn_riattiva_utente_tecnico, dbops.vw_emittenti_non_serviti e dbops.vw_processi_dominio_senza_identita.';
```

</div>

---
{% include-markdown "signature-core.md" %}
