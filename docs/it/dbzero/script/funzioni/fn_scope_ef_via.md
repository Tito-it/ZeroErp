{% include-markdown "it/dbzero/script/manual/fn_scope_ef_via.md" %}
# ⚙️ Funzione `fn_scope_ef_via`

```sql
CREATE FUNCTION fn_scope_ef_via(p_auth_user_id integer, p_modo text, p_valore bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_ef_via(p_auth_user_id integer, p_modo text, p_valore bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE COST 5000
AS $function$
    -- Scopo: l'utente vede l'emittente della chiave p_valore, letta nel modo
    --   p_modo? La domanda su UNA chiave, per chi non sta in una policy
    --   (verbi, guard, funzioni di lettura DEFINER, backend).
    -- La regola e' della canonica script.fn_check_user_emittente_scope,
    --   l'emittente lo trova script.fn_resolve_emittente_fiscale_id: qui c'e'
    --   solo la composizione, scritta una volta.
    -- ⛔ Non risponde mai NULL: utente NULL, valore NULL o chiave che non si
    --   risolve danno una risposta, e chi chiama non la avvolge in COALESCE.
    -- ⚠️ A chi vede tutte le aziende, senza un'azienda attiva di sessione,
    --   una chiave che non si risolve da' true: «non trovato» lo dice chi
    --   chiama, leggendo la riga.
    -- ⛔ Un modo che non e' in dbops.emittente_modi solleva, dal risolutore.
    -- ⛔ Non va in una policy: li' il perimetro si calcola una volta per
    --   istruzione e si confronta con script.fn_scope_ef_perimetro.
    SELECT script.fn_check_user_emittente_scope(
        p_auth_user_id,
        script.fn_resolve_emittente_fiscale_id(p_modo, p_valore))
$function$

COMMENT ON FUNCTION script.fn_scope_ef_via(p_auth_user_id integer, p_modo text, p_valore bigint)
IS 'L''utente vede l''emittente della chiave data? La domanda su una chiave sola, per chi non sta in una policy: verbi, guard, funzioni di lettura SECURITY DEFINER, backend. p_modo e'' un modo di dbops.emittente_modi (fattura, ordine, magazzino, contabile, soggetto_ruolo…), p_valore l''id di cio'' che il modo nomina. Compone script.fn_check_user_emittente_scope, che ha la regola del perimetro, con script.fn_resolve_emittente_fiscale_id, che trova l''emittente della chiave. Non risponde mai NULL: utente NULL da'' false. Una chiave che non si risolve da'' false a chi ha un perimetro o un''azienda attiva di sessione, e true a chi vede tutte le aziende senza averne una attiva: che la riga non esista lo dice chi chiama. Un modo fuori registro solleva E_PARAMETRO_INVALIDO dal risolutore. Nelle policy non si usa: li'' il perimetro si calcola una volta per istruzione e si confronta con script.fn_scope_ef_perimetro.';
```

</div>

---
{% include-markdown "signature-core.md" %}
